import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/achievements.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class TrophiesScreen extends ConsumerWidget {
  const TrophiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final done = achievements.where((a) => p.achievements.contains(a.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Sala dei Trofei')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatBar(
            value: done,
            max: achievements.length,
            color: GameColors.gold,
            label: 'Trofei sbloccati: $done di ${achievements.length}',
          ),
          const SizedBox(height: 12),
          for (final a in achievements)
            Builder(builder: (context) {
              final unlocked = p.achievements.contains(a.id);
              final progress = min(a.progress(p), a.target);
              return Opacity(
                opacity: unlocked ? 1 : 0.6,
                child: Card(
                  color: unlocked ? GameColors.surfaceHigh : null,
                  child: ListTile(
                    leading: GameArt(
                      asset: 'assets/game/trophies/${a.id}.png',
                      fallbackIcon: unlocked ? a.icon : Icons.lock_outline,
                      color: unlocked ? GameColors.gold : GameColors.textDim,
                      size: 44,
                      radius: 22,
                    ),
                    title: Text(a.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: unlocked ? GameColors.gold : GameColors.text)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.description),
                        if (!unlocked && a.target > 1) ...[
                          const SizedBox(height: 6),
                          StatBar(
                            value: progress,
                            max: a.target,
                            color: GameColors.xp,
                            height: 5,
                          ),
                        ],
                        if (a.rewardCoins > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('Ricompensa: ${formatCoins(a.rewardCoins)}',
                                style: const TextStyle(fontSize: 12, color: GameColors.textDim)),
                          ),
                      ],
                    ),
                    trailing: unlocked
                        ? const Icon(Icons.check_circle, color: GameColors.gold)
                        : Text('$progress/${a.target}',
                            style: const TextStyle(fontSize: 12, color: GameColors.textDim)),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
