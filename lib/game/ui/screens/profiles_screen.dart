import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/races_classes.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';
import 'create_character_screen.dart';

class ProfilesScreen extends ConsumerWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saves = ref.watch(gameProvider).saves;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            PixelScene(
              biome: 'citta',
              height: 220,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelIcon('torre', scale: 6),
                    const SizedBox(height: 10),
                    Text('LA TORRE', style: Px.title(24, color: Px.gold, shadow: true)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Cinquanta piani. Ognuno un mondo.',
                    textAlign: TextAlign.center,
                    style: Px.body(22, color: Px.mist),
                  ),
                  if (saves.isNotEmpty) const PixelHeading('I tuoi eroi'),
                  for (final s in saves)
                    PixelPanel(
                      onTap: () => ref.read(gameProvider.notifier).selectCharacter(s.id),
                      child: Row(
                        children: [
                          HeroPortrait(classId: s.classId, raceId: s.raceId, size: 60),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.name.toUpperCase(), style: Px.title(10, color: Px.white)),
                                const SizedBox(height: 4),
                                Text(
                                  '${raceById(s.raceId).name} ${classById(s.classId).name} · Liv ${s.level}',
                                  style: Px.body(19, color: Px.silver),
                                ),
                                Text('Piano ${s.highestFloorUnlocked}', style: Px.body(17, color: Px.mist)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _confirmDelete(context, ref, s.id, s.name),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: PixelIcon('croce', scale: 2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  PixelButton(
                    'Nuovo eroe',
                    icon: 'piu',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreateCharacterScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) async {
    final ok = await showPixelDialog<bool>(
      context,
      title: 'Eliminare $name?',
      body: const Text('Il salvataggio verrà cancellato per sempre.'),
      actions: [
        PixelButton('Annulla', style: PixelButtonStyle.secondary, onPressed: () => Navigator.pop(context, false)),
        PixelButton('Elimina', style: PixelButtonStyle.danger, onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) ref.read(gameProvider.notifier).deleteCharacter(id);
  }
}
