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
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 24),
            const Center(
              child: GameArt(
                asset: 'assets/game/ui/logo.png',
                fallbackIcon: Icons.castle,
                color: GameColors.gold,
                size: 110,
                radius: 24,
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'LA TORRE',
                style: TextStyle(
                  fontSize: 32,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w800,
                  color: GameColors.gold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Cinquanta piani. Ognuno un mondo.',
                style: TextStyle(color: GameColors.textDim),
              ),
            ),
            const SizedBox(height: 28),
            if (saves.isNotEmpty) const SectionTitle('I tuoi personaggi'),
            for (final s in saves)
              Card(
                child: ListTile(
                  leading: GameArt(
                    asset: 'assets/game/classes/${s.classId}.png',
                    fallbackIcon: classById(s.classId).icon,
                    color: classById(s.classId).color,
                    size: 48,
                  ),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${raceById(s.raceId).name} ${classById(s.classId).name} · '
                    'Livello ${s.level} · Piano ${s.highestFloorUnlocked}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Elimina',
                    onPressed: () => _confirmDelete(context, ref, s.id, s.name),
                  ),
                  onTap: () => ref.read(gameProvider.notifier).selectCharacter(s.id),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Nuovo personaggio'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateCharacterScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Eliminare $name?'),
        content: const Text('Il salvataggio verrà cancellato per sempre.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annulla')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Elimina')),
        ],
      ),
    );
    if (ok == true) ref.read(gameProvider.notifier).deleteCharacter(id);
  }
}
