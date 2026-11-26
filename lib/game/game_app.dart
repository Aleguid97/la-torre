import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state/game_controller.dart';
import 'ui/screens/profiles_screen.dart';
import 'ui/screens/town_screen.dart';
import 'ui/widgets.dart';

class TowerGameApp extends StatelessWidget {
  const TowerGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Torre',
      debugShowCheckedModeBanner: false,
      theme: buildGameTheme(),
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
