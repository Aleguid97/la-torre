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
          await showPixelDialog<void>(
            context,
            title: 'Raccolta',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Esplorando trovi:'),
                const SizedBox(height: 10),
                MaterialsSummary(found),
              ],
            ),
            actions: [PixelButton('Continua', onPressed: () => Navigator.pop(context))],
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
      await showPixelDialog<void>(
        context,
        title: 'Sconfitta',
        dismissible: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: PixelIcon('teschio', scale: 4)),
            const SizedBox(height: 10),
            const Text('Ti risvegli all\'ingresso della torre. L\'equipaggiamento è salvo, '
                'ma metà del bottino della spedizione è andato perso:'),
            const SizedBox(height: 10),
            MaterialsSummary(summary.lostMaterials, emptyText: 'Lo zaino era vuoto.'),
          ],
        ),
        actions: [PixelButton('Torna in città', onPressed: () => Navigator.pop(context))],
      );
      if (mounted) Navigator.of(context).pop();
      return;
    }

    if (summary.unlockedFloor != null) {
      final next = floorByNumber(summary.unlockedFloor!);
      await showPixelDialog<void>(
        context,
        title: summary.bossDefeated ? 'Il Guardiano è caduto!' : 'Nuovo piano!',
        body: Column(
          children: [
            PixelIcon(summary.bossDefeated ? 'trofei' : 'scale', scale: 4),
            const SizedBox(height: 10),
            Text(next == null
                ? 'Hai superato tutti i piani disponibili per ora. I prossimi arriveranno presto.'
                : 'Le scale per il piano ${next.number}, ${next.name}, sono aperte.'),
          ],
        ),
        actions: [PixelButton('Ottimo', onPressed: () => Navigator.pop(context))],
      );
    }
  }

  Future<void> _boss() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _fight(_ctrl.startBossFight());
  }

  void _leave() {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final bag = _ctrl.leaveTower();
    navigator.pop();
    if (bag.isNotEmpty) {
      final n = bag.values.fold(0, (a, b) => a + b);
      messenger.showSnackBar(SnackBar(content: Text('Bottino portato in magazzino: $n materiali.')));
    }
  }

  Future<void> _confirmLeave() async {
    final ok = await showPixelDialog<bool>(
      context,
      title: 'Tornare in città?',
      body: const Text('Il bottino va in magazzino e la Vita si ricarica.'),
      actions: [
        PixelButton('Resta', style: PixelButtonStyle.secondary, onPressed: () => Navigator.pop(context, false)),
        PixelButton('Torna', onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) _leave();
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

    void act(String? Function() action) {
      Navigator.pop(context);
      final err = action();
      if (err != null) showSnack(context, err);
    }

    showPixelSheet(
      context,
      title: 'Cura e cibo',
      children: [
        Text('POZIONI', style: Px.title(7, color: Px.mist)),
        if (potions.isEmpty) Text('Nessuna pozione di cura.', style: Px.body(18, color: Px.mist)),
        for (final it in potions) ItemTile(item: it, onTap: () => act(() => _ctrl.drink(it.uid))),
        const SizedBox(height: 10),
        Text('PIATTI COTTI', style: Px.title(7, color: Px.mist)),
        if (dishes.isEmpty) Text('Nessun piatto. Si preparano in Cucina.', style: Px.body(18, color: Px.mist)),
        for (final it in dishes) ItemTile(item: it, onTap: () => act(() => _ctrl.eat(it.uid))),
        const SizedBox(height: 10),
        Text('CRUDO, DALLO ZAINO', style: Px.title(7, color: Px.mist)),
        if (raw.isEmpty)
          Text('Carne e frutti si trovano esplorando.', style: Px.body(18, color: Px.mist)),
        for (final e in raw)
          MaterialRow(
            materialId: e.key,
            count: e.value,
            trailing: PixelButton(
              '+${(rawMaterialHeal(materialById(e.key)!)! * 100).round()}%',
              icon: 'cuore',
              expand: false,
              height: 36,
              style: PixelButtonStyle.secondary,
              onPressed: () => act(() => _ctrl.eatRaw(e.key)),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    final run = p?.run;
    if (p == null || run == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    GameMusic.play(MusicTrack.torre);
    final floor = floorByNumber(run.floor)!;
    final mx = maxHp(p);
    final wins = (p.floorWins[floor.number] ?? 0).clamp(0, floor.winsToAdvance);
    final canBoss = _ctrl.bossAvailable(p, floor);
    final canClimb = run.floor < p.highestFloorUnlocked && floorByNumber(run.floor + 1) != null;
    final gap = floor.recommendedLevel - p.level;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text('PIANO ${floor.number}')),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            PixelScene(
              biome: sceneForBiome(floor.biome),
              height: 170,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PixelIcon.grid(heroSprite(p.classId, p.raceId), scale: 4),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(floor.name.toUpperCase(), style: Px.title(11, color: Px.gold, shadow: true)),
                  const SizedBox(height: 6),
                  Text(floor.description, style: Px.body(19, color: Px.mist)),
                  if (gap > 0) ...[
                    const SizedBox(height: 6),
                    Text('Attenzione: livello consigliato ${floor.recommendedLevel}, tu sei al ${p.level}.',
                        style: Px.body(19, color: Px.salmon)),
                  ],
                  PixelPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PixelBar(value: p.hp, max: mx, color: Px.red, segments: 14, label: 'VITA ${p.hp}/$mx'),
                        const SizedBox(height: 8),
                        Text(
                          floor.hasBoss
                              ? (p.bossesDefeated.contains(floor.number)
                                  ? 'Boss già sconfitto. Puoi sfidarlo di nuovo.'
                                  : 'Vittorie per sfidare il boss: $wins/${floor.winsToAdvance}')
                              : 'Vittorie per salire: $wins/${floor.winsToAdvance}',
                          style: Px.body(18),
                        ),
                      ],
                    ),
                  ),
                  const PixelHeading('Zaino della spedizione'),
                  MaterialsSummary(run.bag, emptyText: 'Ancora vuoto.'),
                  const SizedBox(height: 18),
                  PixelButton('Esplora', icon: 'spedizioni', onPressed: _busy ? null : _explore),
                  if (canBoss) ...[
                    const SizedBox(height: 10),
                    PixelButton('Affronta il boss',
                        icon: 'teschio', style: PixelButtonStyle.danger, onPressed: _busy ? null : _boss),
                  ],
                  if (canClimb) ...[
                    const SizedBox(height: 10),
                    PixelButton(
                      'Sali al piano ${run.floor + 1}',
                      icon: 'scale',
                      style: PixelButtonStyle.gold,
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
                        child: PixelButton('Cura e cibo',
                            icon: 'cuore', style: PixelButtonStyle.secondary, onPressed: _openCare),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PixelButton('Città',
                            icon: 'indietro', style: PixelButtonStyle.secondary, onPressed: _confirmLeave),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
