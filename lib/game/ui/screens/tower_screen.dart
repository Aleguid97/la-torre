import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/floors.dart';
import '../../data/monsters.dart';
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
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const FloorScreen()));
        return;
      }
      final err = ref.read(gameProvider.notifier).enterTower(floor);
      if (err != null) {
        showSnack(context, err);
        return;
      }
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const FloorScreen()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('La Torre')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Dall\'esterno è una torre di pietra come tante. Dentro, ogni piano è un mondo intero.',
            style: TextStyle(color: GameColors.textDim),
          ),
          const SizedBox(height: 12),
          for (final f in floors.reversed)
            _FloorCard(
              number: f.number,
              name: f.name,
              biome: f.biome,
              recommended: f.recommendedLevel,
              wins: p.floorWins[f.number] ?? 0,
              winsToAdvance: f.winsToAdvance,
              bossName: f.bossId == null ? null : monsterById(f.bossId!).name,
              bossDefeated: p.bossesDefeated.contains(f.number),
              locked: f.number > p.highestFloorUnlocked,
              current: p.run?.floor == f.number,
              color: f.color,
              icon: f.icon,
              onTap: () => enter(f.number),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_clock, color: GameColors.textDim),
              title: Text('Piani ${floors.length + 1}–$towerTotalFloors'),
              subtitle: const Text('Ancora avvolti nella nebbia. Arriveranno presto.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloorCard extends StatelessWidget {
  final int number;
  final String name;
  final String biome;
  final int recommended;
  final int wins;
  final int winsToAdvance;
  final String? bossName;
  final bool bossDefeated;
  final bool locked;
  final bool current;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _FloorCard({
    required this.number,
    required this.name,
    required this.biome,
    required this.recommended,
    required this.wins,
    required this.winsToAdvance,
    required this.bossName,
    required this.bossDefeated,
    required this.locked,
    required this.current,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = bossName == null
        ? 'Vittorie ${wins.clamp(0, winsToAdvance)}/$winsToAdvance per salire'
        : bossDefeated
            ? 'Boss sconfitto: $bossName'
            : 'Boss: $bossName (dopo $winsToAdvance vittorie, ora ${wins.clamp(0, winsToAdvance)})';
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Card(
        color: current ? GameColors.surfaceHigh : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: locked ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                GameArt(
                  asset: 'assets/game/floors/floor_$number.png',
                  fallbackIcon: locked ? Icons.lock : icon,
                  color: color,
                  size: 64,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Piano $number · $name',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text('$biome · livello consigliato $recommended',
                          style: const TextStyle(fontSize: 13, color: GameColors.textDim)),
                      const SizedBox(height: 4),
                      Text(locked ? 'Bloccato' : progress,
                          style: TextStyle(
                              fontSize: 12,
                              color: bossName != null && !bossDefeated
                                  ? const Color(0xFFE8613B)
                                  : GameColors.gold)),
                    ],
                  ),
                ),
                if (current) const Icon(Icons.place, color: GameColors.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
