import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/achievements.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

const _lockedTint = {'g': Px.slate, 'y': Px.steel, 'o': Px.night, 'h': Px.night, 'v': Px.steel, 'm': Px.slate,
  'k': Px.ink, 'p': Px.steel, 'e': Px.slate, 'a': Px.steel, 'r': Px.slate, 't': Px.slate, 's': Px.night,
  'H': Px.night, 'C': Px.steel, 'b': Px.slate, 'B': Px.night, 'w': Px.mist, 'T': Px.slate, 'l': Px.slate, 'd': Px.slate};

class TrophiesScreen extends ConsumerWidget {
  const TrophiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final done = achievements.where((a) => p.achievements.contains(a.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('TROFEI')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          Row(
            children: [
              PixelIcon('trofei', scale: 4),
              const SizedBox(width: 12),
              Expanded(
                child: PixelBar(
                  value: done,
                  max: achievements.length,
                  color: Px.gold,
                  segments: achievements.length,
                  label: 'SBLOCCATI $done DI ${achievements.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final a in achievements)
            Builder(builder: (context) {
              final unlocked = p.achievements.contains(a.id);
              final progress = min(a.progress(p), a.target);
              return PixelPanel(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.all(4),
                fill: unlocked ? Px.slate : Px.night,
                border: unlocked ? Px.gold : Px.steel,
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Px.ink, border: Border.all(color: unlocked ? Px.gold : Px.slate, width: 3)),
                      child: PixelIcon(iconForAchievement(a.id), scale: 2.5, tint: unlocked ? null : _lockedTint),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.name.toUpperCase(), style: Px.title(7, color: unlocked ? Px.gold : Px.white)),
                          const SizedBox(height: 2),
                          Text(a.description, style: Px.body(17, color: Px.silver)),
                          if (!unlocked && a.target > 1) ...[
                            const SizedBox(height: 4),
                            PixelBar(value: progress, max: a.target, color: Px.blue, segments: 10, height: 5),
                          ],
                          if (a.rewardCoins > 0)
                            Text('Premio: ${formatCoins(a.rewardCoins)}', style: Px.body(16, color: Px.mist)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    unlocked ? PixelIcon('spunta', scale: 2) : Text('$progress/${a.target}', style: Px.body(17, color: Px.mist)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
