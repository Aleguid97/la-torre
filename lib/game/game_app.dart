import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/achievements.dart';
import 'state/game_controller.dart';
import 'ui/screens/profiles_screen.dart';
import 'ui/screens/town_screen.dart';
import 'ui/widgets.dart';

/// Permette di mostrare avvisi (es. trofei) da qualunque schermata.
final gameMessengerKey = GlobalKey<ScaffoldMessengerState>();

class TowerGameApp extends ConsumerWidget {
  const TowerGameApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<GameState>(gameProvider, (prev, next) {
      if (prev == null || next.unlockSeq == prev.unlockSeq || next.unlocked.isEmpty) return;
      for (final id in next.unlocked) {
        final a = achievementById(id);
        if (a == null) continue;
        gameMessengerKey.currentState?.showSnackBar(
          SnackBar(
            backgroundColor: GameColors.surfaceHigh,
            content: Row(
              children: [
                Icon(a.icon, color: GameColors.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Trofeo sbloccato: ${a.name}'
                    '${a.rewardCoins > 0 ? ' (+${formatCoins(a.rewardCoins)})' : ''}',
                    style: const TextStyle(color: GameColors.text),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    });

    return MaterialApp(
      title: 'La Torre',
      debugShowCheckedModeBanner: false,
      theme: buildGameTheme(),
      scaffoldMessengerKey: gameMessengerKey,
      home: const _GameRoot(),
    );
  }
}

/// Mostra la scelta del personaggio o la città, secondo lo stato.
class _GameRoot extends ConsumerWidget {
  const _GameRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    if (!game.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final active = game.active;
    if (active == null) return const ProfilesScreen();
    return TownScreen(key: ValueKey(active.id));
  }
}
