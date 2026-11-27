import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/game_music.dart';
import '../../data/races_classes.dart';
import '../../engine/combat_engine.dart';
import '../../engine/progression.dart';
import '../../models/defs.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class CombatScreen extends ConsumerStatefulWidget {
  final CombatEngine engine;
  const CombatScreen({super.key, required this.engine});

  @override
  ConsumerState<CombatScreen> createState() => _CombatScreenState();
}

class _CombatScreenState extends ConsumerState<CombatScreen> {
  int _target = 0;
  CombatSummary? _summary;

  CombatEngine get e => widget.engine;

  @override
  void initState() {
    super.initState();
    GameMusic.play(MusicTrack.combattimento);
    _fixTarget();
    // Uno scontro può finire prima ancora di iniziare (es. nemici più veloci).
    if (e.isOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_finish);
      });
    }
  }

  @override
  void dispose() {
    // Dopo una sconfitta si torna in città, altrimenti si resta nella torre.
    GameMusic.play(_summary?.outcome == CombatPhase.defeat ? MusicTrack.citta : MusicTrack.torre);
    super.dispose();
  }

  void _fixTarget() {
    if (_target >= e.enemies.length || !e.enemies[_target].alive) {
      final idx = e.enemies.indexWhere((x) => x.alive);
      _target = idx < 0 ? 0 : idx;
    }
  }

  void _finish() {
    _summary ??= ref.read(gameProvider.notifier).finishCombat(e);
  }

  void _act(void Function() action) {
    if (e.isOver) return;
    setState(() {
      action();
      _fixTarget();
      if (e.isOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_finish);
      });
    }
    });
  }

  void _openAbilities() {
    final abilities = unlockedAbilities(e.player);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: GameColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final a in abilities)
              ListTile(
                enabled: e.canUse(a),
                leading: Icon(
                  a.aoe
                      ? Icons.blur_on
                      : a.dealsDamage
                          ? Icons.flash_on
                          : Icons.auto_awesome,
                  color: e.canUse(a) ? GameColors.gold : GameColors.textDim,
                ),
                title: Text(a.name),
                subtitle: Text(a.description),
                trailing: e.cooldownOf(a) > 0
                    ? Text('${e.cooldownOf(a)} turni',
                        style: const TextStyle(color: GameColors.textDim))
                    : Text('ricarica ${a.cooldown}',
                        style: const TextStyle(fontSize: 12, color: GameColors.textDim)),
                onTap: () {
                  Navigator.pop(ctx);
                  _act(() => e.useAbility(a, a.needsTarget ? _target : null));
                },
              ),
            if (abilities.isEmpty)
              const ListTile(title: Text('Nessuna abilità sbloccata.')),
          ],
        ),
      ),
    );
  }

  void _openItems() {
    final usable = e.player.items
        .where((i) => i.kind.usableInCombat && e.remainingQuantity(i) > 0)
        .toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: GameColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final it in usable)
              ItemTile(
                item: it.copyWith(quantity: e.remainingQuantity(it)),
                onTap: () {
                  Navigator.pop(ctx);
                  _act(() => e.useItem(it, targetIndex: _target));
                },
              ),
            if (usable.isEmpty)
              const ListTile(title: Text('Nessun oggetto utilizzabile.')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cls = classById(e.player.classId);
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(e.isBoss ? 'Scontro col boss' : 'Combattimento · round ${e.round}'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Nemici
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  children: [
                    for (var i = 0; i < e.enemies.length; i++)
                      Expanded(
                        child: _EnemyCard(
                          c: e.enemies[i],
                          selected: i == _target && e.enemies[i].alive,
                          onTap: e.enemies[i].alive
                              ? () => setState(() => _target = i)
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
              // Registro
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(10),
                    itemCount: e.log.length,
                    itemBuilder: (_, i) {
                      final line = e.log[e.log.length - 1 - i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          line.text,
                          style: TextStyle(
                            fontSize: 13,
                            color: _logColor(line.kind),
                            fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Eroe
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Row(
                  children: [
                    GameArt(
                      asset: 'assets/game/classes/${cls.id}.png',
                      fallbackIcon: cls.icon,
                      color: cls.color,
                      size: 48,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatBar(
                            value: e.hero.hp,
                            max: e.hero.maxHp,
                            color: GameColors.hp,
                            label: '${e.hero.name} · Vita ${e.hero.hp} / ${e.hero.maxHp}',
                          ),
                          const SizedBox(height: 4),
                          _StatusRow(e.hero.statuses),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_summary != null)
                _ResultPanel(
                  summary: _summary!,
                  onContinue: () => Navigator.of(context).pop(_summary),
                )
              else
                _ActionBar(
                  canFlee: e.canFlee,
                  onAttack: () => _act(() => e.attack(_target)),
                  onAbility: _openAbilities,
                  onItem: _openItems,
                  onFlee: () => _act(e.flee),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _logColor(LogKind k) => switch (k) {
        LogKind.info => GameColors.text,
        LogKind.playerHit => const Color(0xFFF2C46D),
        LogKind.enemyHit => const Color(0xFFF08A7E),
        LogKind.heal => const Color(0xFF8FD48F),
        LogKind.status => const Color(0xFFB9A6E8),
        LogKind.miss => GameColors.textDim,
        LogKind.reward => GameColors.gold,
      };
}

class _EnemyCard extends StatelessWidget {
  final Combatant c;
  final bool selected;
  final VoidCallback? onTap;

  const _EnemyCard({required this.c, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = c.monster!;
    return Opacity(
      opacity: c.alive ? 1 : 0.3,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: GameColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? GameColors.gold : Colors.white.withValues(alpha: 0.06),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              GameArt(
                asset: 'assets/game/monsters/${m.id}.jpg',
                fallbackIcon: m.icon,
                color: m.color,
                size: m.isBoss ? 140 : 84,
              ),
              const SizedBox(height: 6),
              Text(
                c.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              StatBar(value: c.hp, max: c.maxHp, color: GameColors.hp, height: 6),
              Text('${c.hp}/${c.maxHp}',
                  style: const TextStyle(fontSize: 11, color: GameColors.textDim)),
              _StatusRow(c.statuses),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final List<StatusEffect> statuses;
  const _StatusRow(this.statuses);

  @override
  Widget build(BuildContext context) {
    if (statuses.isEmpty) return const SizedBox(height: 16);
    return Wrap(
      spacing: 4,
      children: [
        for (final s in statuses)
          Tooltip(
            message: '${s.type.label} (${s.turns})',
            child: Icon(
              s.type.icon,
              size: 16,
              color: s.type.isNegative ? const Color(0xFFF08A7E) : const Color(0xFF8FD48F),
            ),
          ),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  final bool canFlee;
  final VoidCallback onAttack;
  final VoidCallback onAbility;
  final VoidCallback onItem;
  final VoidCallback onFlee;

  const _ActionBar({
    required this.canFlee,
    required this.onAttack,
    required this.onAbility,
    required this.onItem,
    required this.onFlee,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(String label, IconData icon, VoidCallback? onTap, {bool primary = false}) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: primary
                ? FilledButton.icon(
                    onPressed: onTap,
                    icon: Icon(icon),
                    label: Text(label),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  )
                : OutlinedButton.icon(
                    onPressed: onTap,
                    icon: Icon(icon),
                    label: Text(label),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Column(
        children: [
          Row(children: [
            btn('Attacco', Icons.gavel, onAttack, primary: true),
            btn('Abilità', Icons.auto_awesome, onAbility, primary: true),
          ]),
          Row(children: [
            btn('Oggetto', Icons.local_drink, onItem),
            btn('Fuga', Icons.directions_run, canFlee ? onFlee : null),
          ]),
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  final CombatSummary summary;
  final VoidCallback onContinue;

  const _ResultPanel({required this.summary, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final title = switch (summary.outcome) {
      CombatPhase.victory => 'Vittoria!',
      CombatPhase.defeat => 'Sconfitta',
      CombatPhase.fled => 'Sei fuggito',
      CombatPhase.playerTurn => '',
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GameColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GameColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: GameColors.gold)),
          if (summary.outcome == CombatPhase.victory) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text('+${summary.xp} XP   '),
                CoinsText(summary.coins),
              ],
            ),
            if (summary.levelsGained > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Sali di livello! (+${summary.levelsGained})',
                  style: const TextStyle(color: GameColors.xp, fontWeight: FontWeight.w700),
                ),
              ),
            const SizedBox(height: 8),
            MaterialsSummary(summary.drops, emptyText: 'Nessun materiale.'),
          ],
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            onPressed: onContinue,
            child: const Text('Continua'),
          ),
        ],
      ),
    );
  }
}
