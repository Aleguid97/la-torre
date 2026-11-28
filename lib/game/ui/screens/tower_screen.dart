import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/floors.dart';
import '../../data/monsters.dart';
import '../../models/defs.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';
import 'floor_screen.dart';

class TowerScreen extends ConsumerWidget {
  const TowerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();

    void enter(int floor) {
      if (p.inTower) {
        if (p.run!.floor != floor) {
          showSnack(context, 'Sei già nella torre al piano ${p.run!.floor}.');
        }
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const FloorScreen()));
        return;
      }
      final err = ref.read(gameProvider.notifier).enterTower(floor);
      if (err != null) {
        showSnack(context, err);
        return;
      }
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const FloorScreen()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('LA TORRE')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          Text(
            'Dall\'esterno è una torre di pietra come tante. Dentro, ogni piano è un mondo intero.',
            style: Px.body(19, color: Px.mist),
          ),
          const SizedBox(height: 6),
          PixelPanel(
            fill: Px.ink,
            child: Row(
              children: [
                PixelIcon('lucchetto', scale: 2.5),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('PIANI ${floors.length + 1}–$towerTotalFloors\nAncora avvolti nella nebbia.',
                      style: Px.body(18, color: Px.mist)),
                ),
              ],
            ),
          ),
          for (final f in floors.reversed)
            _FloorCard(
              floor: f,
              wins: p.floorWins[f.number] ?? 0,
              bossDefeated: p.bossesDefeated.contains(f.number),
              locked: f.number > p.highestFloorUnlocked,
              current: p.run?.floor == f.number,
              onTap: () => enter(f.number),
            ),
        ],
      ),
    );
  }
}

class _FloorCard extends StatelessWidget {
  final FloorDef floor;
  final int wins;
  final bool bossDefeated;
  final bool locked;
  final bool current;
  final VoidCallback onTap;

  const _FloorCard({
    required this.floor,
    required this.wins,
    required this.bossDefeated,
    required this.locked,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bossId = floor.bossId;
    final w = wins.clamp(0, floor.winsToAdvance);
    final progress = bossId == null
        ? 'Vittorie $w/${floor.winsToAdvance} per salire'
        : bossDefeated
            ? 'Boss sconfitto: ${monsterById(bossId).name}'
            : 'Boss: ${monsterById(bossId).name} ($w/${floor.winsToAdvance})';
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: PixelPanel(
        fill: current ? Px.slate : Px.night,
        border: current ? Px.gold : Px.steel,
        onTap: locked ? null : onTap,
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            Column(
              children: [
                Text('${floor.number}', style: Px.title(14, color: Px.gold, shadow: true)),
                const SizedBox(height: 4),
                locked ? PixelIcon('lucchetto', scale: 2.5) : PixelIcon(iconForBiome(floor.biome), scale: 3),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(floor.name.toUpperCase(), style: Px.title(8, color: Px.white)),
                  const SizedBox(height: 3),
                  Text('${floor.biome} · livello ${floor.recommendedLevel}',
                      style: Px.body(18, color: Px.mist)),
                  Text(
                    locked ? 'Bloccato' : progress,
                    style: Px.body(18, color: bossId != null && !bossDefeated ? Px.salmon : Px.gold),
                  ),
                ],
              ),
            ),
            if (current) PixelIcon('freccia', scale: 2),
          ],
        ),
      ),
    );
  }
}
