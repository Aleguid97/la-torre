import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/game_music.dart';
import '../../data/floors.dart';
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
    if (e.isOver) _finishLater();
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

  void _finishLater() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _summary ??= ref.read(gameProvider.notifier).finishCombat(e));
    });
  }

  void _act(void Function() action) {
    if (e.isOver) return;
    setState(() {
      action();
      _fixTarget();
    });
    if (e.isOver) _finishLater();
  }

  void _openAbilities() {
    final abilities = unlockedAbilities(e.player);
    showPixelSheet(
      context,
      title: 'Abilità',
      children: [
        if (abilities.isEmpty) Text('Nessuna abilità sbloccata.', style: Px.body(19)),
        for (final a in abilities)
          Opacity(
            opacity: e.canUse(a) ? 1 : 0.45,
            child: PixelPanel(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(6),
              onTap: e.canUse(a)
                  ? () {
                      Navigator.pop(context);
                      _act(() => e.useAbility(a, a.needsTarget ? _target : null));
                    }
                  : null,
              child: Row(
                children: [
                  PixelIcon(
                    a.healPercent > 0
                        ? 'cuore'
                        : a.aoe
                            ? 'fulmine'
                            : a.dealsDamage
                                ? 'spada'
                                : 'scintilla',
                    scale: 2.5,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name.toUpperCase(), style: Px.title(7, color: Px.white)),
                        const SizedBox(height: 2),
                        Text(a.description, style: Px.body(17, color: Px.silver)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    e.cooldownOf(a) > 0 ? '${e.cooldownOf(a)}T' : 'PRONTA',
                    style: Px.title(6, color: e.cooldownOf(a) > 0 ? Px.salmon : Px.green),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openItems() {
    final usable =
        e.player.items.where((i) => i.kind.usableInCombat && e.remainingQuantity(i) > 0).toList();
    showPixelSheet(
      context,
      title: 'Oggetti',
      children: [
        if (usable.isEmpty) Text('Nessun oggetto utilizzabile.', style: Px.body(19)),
        for (final it in usable)
          ItemTile(
            item: it.copyWith(quantity: e.remainingQuantity(it)),
            onTap: () {
              Navigator.pop(context);
              _act(() => e.useItem(it, targetIndex: _target));
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = e.player;
    final biome = sceneForBiome(floorByNumber(p.run?.floor ?? 1)?.biome ?? 'prateria');
    final single = e.enemies.length == 1;

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(e.isBoss ? 'BOSS' : 'ROUND ${e.round}'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Arena
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: PixelPanel(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: PixelScene(
                    biome: biome,
                    height: single ? 250 : 220,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < e.enemies.length; i++)
                              Expanded(
                                child: _EnemyCard(
                                  c: e.enemies[i],
                                  selected: i == _target && e.enemies[i].alive && !single,
                                  spriteSize: single ? 144 : 96,
                                  onTap: e.enemies[i].alive ? () => setState(() => _target = i) : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Registro
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: PixelPanel(
                    fill: Px.ink,
                    padding: const EdgeInsets.all(4),
                    child: ListView.builder(
                      reverse: true,
                      itemCount: e.log.length,
                      itemBuilder: (_, i) {
                        final line = e.log[e.log.length - 1 - i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text('> ${line.text}',
                              style: Px.body(18, color: i == 0 ? _logColor(line.kind) : Color.lerp(_logColor(line.kind), Px.ink, 0.25)!)),
                        );
                      },
                    ),
                  ),
                ),
              ),
              // Eroe
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: PixelPanel(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      HeroPortrait(classId: p.classId, raceId: p.raceId, size: 50),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PixelBar(
                              value: e.hero.hp,
                              max: e.hero.maxHp,
                              color: Px.red,
                              segments: 14,
                              label: '${e.hero.name.toUpperCase()} · VITA ${e.hero.hp}/${e.hero.maxHp}',
                            ),
                            const SizedBox(height: 3),
                            _StatusRow(e.hero.statuses),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_summary != null)
                _ResultPanel(summary: _summary!, onContinue: () => Navigator.of(context).pop(_summary))
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                  child: Column(
                    children: [
                      if (p.godMode && !e.isOver) ...[
                        PixelButton('Vinci subito',
                            icon: 'stella', style: PixelButtonStyle.gold, height: 40, onPressed: () => _act(e.godWin)),
                        const SizedBox(height: 8),
                      ],
                      Row(children: [
                        Expanded(
                          child: PixelButton('Attacco',
                              icon: 'spada', onPressed: e.isOver ? null : () => _act(() => e.attack(_target))),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PixelButton('Abilità',
                              icon: 'scintilla', onPressed: e.isOver ? null : _openAbilities),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: PixelButton('Oggetto',
                              icon: 'pozione',
                              style: PixelButtonStyle.secondary,
                              onPressed: e.isOver ? null : _openItems),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PixelButton('Fuga',
                              icon: 'vento',
                              style: PixelButtonStyle.secondary,
                              onPressed: e.isOver || !e.canFlee ? null : () => _act(e.flee)),
                        ),
                      ]),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _logColor(LogKind k) => switch (k) {
        LogKind.info => Px.parch,
        LogKind.playerHit => Px.gold,
        LogKind.enemyHit => Px.red,
        LogKind.heal => Px.green,
        LogKind.status => Px.pink,
        LogKind.miss => Px.mist,
        LogKind.reward => Px.yellow,
      };
}

class _EnemyCard extends StatelessWidget {
  final Combatant c;
  final bool selected;
  final double spriteSize;
  final VoidCallback? onTap;

  const _EnemyCard({required this.c, required this.selected, required this.spriteSize, this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = c.monster!;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: c.alive ? 1 : 0.25,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? Px.gold : Colors.transparent, width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) PixelIcon('giu', scale: 2, tint: const {'r': Px.gold}),
              MonsterSprite(m.id, size: spriteSize),
              const SizedBox(height: 2),
              Container(
                color: Px.ink.withValues(alpha: 0.8),
                padding: const EdgeInsets.fromLTRB(3, 3, 3, 2),
                child: Column(
                  children: [
                    Text(c.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Px.title(5.5, color: Px.white)),
                    const SizedBox(height: 3),
                    PixelBar(value: c.hp, max: c.maxHp, color: Px.red, segments: 8, height: 5),
                    Text('${c.hp}/${c.maxHp}', style: Px.body(15)),
                    _StatusRow(c.statuses),
                  ],
                ),
              ),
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
    if (statuses.isEmpty) return const SizedBox(height: 4);
    return Wrap(
      spacing: 3,
      children: [
        for (final s in statuses)
          Tooltip(
            message: '${s.type.label} (${s.turns})',
            child: PixelIcon(iconForStatus(s.type), scale: 1.3),
          ),
      ],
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: PixelPanel(
        border: summary.outcome == CombatPhase.victory ? Px.gold : Px.steel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                PixelIcon(
                  switch (summary.outcome) {
                    CombatPhase.victory => 'trofei',
                    CombatPhase.defeat => 'teschio',
                    _ => 'vento',
                  },
                  scale: 2.5,
                ),
                const SizedBox(width: 10),
                Text(title.toUpperCase(), style: Px.title(12, color: Px.gold, shadow: true)),
              ],
            ),
            if (summary.outcome == CombatPhase.victory) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('+${summary.xp} ESP   ', style: Px.body(20, color: Px.blue)),
                  CoinsText(summary.coins),
                ],
              ),
              if (summary.levelsGained > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('LIVELLO SU! (+${summary.levelsGained})', style: Px.title(8, color: Px.yellow)),
                ),
              const SizedBox(height: 8),
              MaterialsSummary(summary.drops, emptyText: 'Nessun materiale.'),
            ],
            const SizedBox(height: 12),
            PixelButton('Continua', icon: 'freccia', onPressed: onContinue),
          ],
        ),
      ),
    );
  }
}
