import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'game/game_app.dart';

// Branch "game": l'app ora avvia il gioco della Torre.
// Il vecchio copilota resta disponibile con: flutter run -t lib/main_copilota.dart
void main() {
  runApp(const ProviderScope(child: TowerGameApp()));
}
