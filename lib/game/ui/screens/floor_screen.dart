import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/game_music.dart';
import '../../data/floors.dart';
import '../../data/food.dart';
import '../../data/materials.dart';
import '../../engine/combat_engine.dart';
import '../../engine/progression.dart';
import '../../models/defs.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';
import 'combat_screen.dart';

class FloorScreen extends ConsumerStatefulWidget {
  const FloorScreen({super.key});

  @override
  ConsumerState<FloorScreen> createState() => _FloorScreenState();
}

class _FloorScreenState extends ConsumerState<FloorScreen> {
  bool _busy = false;

  GameController get _ctrl => ref.read(gameProvider.notifier);

  Future<void> _explore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final event = _ctrl.exploreStep();
    switch (event) {
      case GatherEvent(:final found):
        setState(() => _busy = false);
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Raccolta'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Esplorando trovi:'),
                  const SizedBox(height: 10),
                  MaterialsSummary(found),
                ],
              ),
              actions: [
                FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Continua')),
              ],
            ),
          );
        }
      case FightEvent(:final engine):
        await _fight(engine);
    }
  }

  Future<void> _fight(CombatEngine engine) async {
    final summary = await Navigator.of(context).push<CombatSummary>(
      MaterialPageRoute(builder: (_) => CombatScreen(engine: engine)),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (summary == null) return;

    if (summary.outcome == CombatPhase.defeat) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Sconfitta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  'Ti risvegli all\'ingresso della torre. L\'equipaggiamento è salvo, '
                  'ma metà del bottino della spedizione è andato perso:'),
              const SizedBox(height: 10),
              MaterialsSummary(summary.lostMaterials, emptyText: 'Lo zaino era vuoto.'),
            ],
          ),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Torna in città')),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
      return;
    }

    if (summary.unlockedFloor != null) {
      final next = floorByNumber(summary.unlockedFloor!);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(summary.bossDefeated ? 'Il Guardiano è caduto!' : 'Nuovo piano!'),
          content: Text(next == null
              ? 'Hai superato tutti i piani disponibili per ora. I prossimi arriveranno presto.'
              : 'Le scale per il piano ${next.number}, ${next.name}, sono aperte.'),
          actions: [
            FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ottimo')),
          ],
        ),
      );
    }
  }

  Future<void> _boss() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _fight(_ctrl.startBossFight());
  }

  Future<void> _leave() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final bag = _ctrl.leaveTower();
    navigator.pop();
    if (bag.isNotEmpty) {
      final n = bag.values.fold(0, (a, b) => a + b);
      messenger.showSnackBar(
          SnackBar(content: Text('Bottino portato in magazzino: $n materiali.')));
    }
  }

  Future<void> _confirmLeave() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tornare in città?'),
        content: const Text('Il bottino va in magazzino e la Vita si ricarica.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Resta')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Torna')),
        ],
      ),
    );
    if (ok == true) await _leave();
  }

  /// Pozioni, piatti cotti e cibo crudo trovato nello zaino della spedizione.
  void _openCare() {
    final p = ref.read(gameProvider).active!;
    final run = p.run!;
    final potions = p.items.where((i) => i.kind == ItemKind.pozione && i.healPercent > 0).toList();
    final dishes = p.items.where((i) => i.kind == ItemKind.cibo).toList();
    final raw = run.bag.entries
        .where((e) => materialById(e.key) != null && rawMaterialHeal(materialById(e.key)!) != null)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GameColors.surface,
      builder: (ctx) {
        void act(String? Function() action) {
          Navigator.pop(ctx);
          final err = action();
          if (err != null) showSnack(context, err);
        }

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.75),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                const SectionTitle('Pozioni'),
                if (potions.isEmpty)
                  const ListTile(dense: true, title: Text('Nessuna pozione di cura.')),
                for (final it in potions)
                  ItemTile(item: it, onTap: () => act(() => _ctrl.drink(it.uid))),
                const SectionTitle('Piatti cotti'),
                if (dishes.isEmpty)
                  const ListTile(
                      dense: true, title: Text('Nessun piatto. Si preparano in Cucina.')),
                for (final it in dishes)
                  ItemTile(item: it, onTap: () => act(() => _ctrl.eat(it.uid))),
                const SectionTitle('Crudo, dallo zaino'),
                if (raw.isEmpty)
                  const ListTile(
                      dense: true, title: Text('Niente da mangiare: carne e frutti si trovano esplorando.')),
                for (final e in raw)
                  MaterialRow(
                    materialId: e.key,
                    count: e.value,
                    trailing: TextButton(
                      onPressed: () => act(() => _ctrl.eatRaw(e.key)),
                      child: Text(
                          'Mangia (+${(rawMaterialHeal(materialById(e.key)!)! * 100).round()}%)'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    final run = p?.run;
    if (p == null || run == null) {
      return const Scaffold(body: Center(child: Text('Non sei nella torre.')));
    }
    GameMusic.play(MusicTrack.torre);
    final floor = floorByNumber(run.floor)!;
    final mx = maxHp(p);
    final wins = p.floorWins[floor.number] ?? 0;
    final canBoss = _ctrl.bossAvailable(p, floor);
    final canClimb = run.floor < p.highestFloorUnlocked && floorByNumber(run.floor + 1) != null;
    final gap = floor.recommendedLevel - p.level;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Piano ${floor.number} · ${floor.name}')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GameArt(
              asset: 'assets/game/floors/floor_${floor.number}.png',
              fallbackIcon: floor.icon,
              color: floor.color,
              size: MediaQuery.of(context).size.width - 32,
              radius: 18,
            ),
            const SizedBox(height: 12),
            Text(floor.description, style: const TextStyle(color: GameColors.textDim)),
            if (gap > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Attenzione: livello consigliato ${floor.recommendedLevel}, tu sei al ${p.level}.',
                style: const TextStyle(color: Color(0xFFE8613B)),
              ),
            ],
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatBar(value: p.hp, max: mx, color: GameColors.hp, label: 'Vita ${p.hp} / $mx'),
                    const SizedBox(height: 10),
                    Text(
                      floor.hasBoss
                          ? (p.bossesDefeated.contains(floor.number)
                              ? 'Boss già sconfitto. Puoi sfidarlo di nuovo.'
                              : 'Vittorie per sfidare il boss: ${wins.clamp(0, floor.winsToAdvance)}/${floor.winsToAdvance}')
                          : 'Vittorie per salire: ${wins.clamp(0, floor.winsToAdvance)}/${floor.winsToAdvance}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Zaino della spedizione'),
            MaterialsSummary(run.bag, emptyText: 'Ancora vuoto.'),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.travel_explore),
              label: const Text('Esplora'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _busy ? null : _explore,
            ),
            if (canBoss) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                icon: const Icon(Icons.whatshot),
                label: const Text('Affronta il boss'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: const Color(0xFFB8432F),
                  foregroundColor: Colors.white,
                ),
                onPressed: _busy ? null : _boss,
              ),
            ],
            if (canClimb) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.stairs),
                label: Text('Sali al piano ${run.floor + 1}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () {
                  final err = _ctrl.climb();
                  if (err != null) showSnack(context, err);
                },
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.restaurant),
                    label: const Text('Cura e cibo'),
                    onPressed: _openCare,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.home),
                    label: const Text('Torna in città'),
                    onPressed: _confirmLeave,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
