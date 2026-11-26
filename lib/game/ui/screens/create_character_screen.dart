import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/races_classes.dart';
import '../../models/stats.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class CreateCharacterScreen extends ConsumerStatefulWidget {
  const CreateCharacterScreen({super.key});

  @override
  ConsumerState<CreateCharacterScreen> createState() => _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends ConsumerState<CreateCharacterScreen> {
  final _name = TextEditingController();
  String _raceId = races.first.id;
  String _classId = classes.first.id;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final race = raceById(_raceId);
    final cls = classById(_classId);
    final stats = race.base + cls.base;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo personaggio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            maxLength: 20,
            decoration: const InputDecoration(
              labelText: 'Nome',
              border: OutlineInputBorder(),
            ),
          ),
          const SectionTitle('Razza'),
          for (final r in races)
            _ChoiceCard(
              selected: r.id == _raceId,
              title: r.name,
              subtitle: '${r.description}\n${r.perk}',
              art: GameArt(
                asset: 'assets/game/races/${r.id}.png',
                fallbackIcon: Icons.person,
                color: GameColors.gold,
                size: 52,
              ),
              onTap: () => setState(() => _raceId = r.id),
            ),
          const SectionTitle('Classe'),
          for (final c in classes)
            _ChoiceCard(
              selected: c.id == _classId,
              title: c.name,
              subtitle: '${c.description}\nStatistica principale: ${c.mainStat.label}',
              art: GameArt(
                asset: 'assets/game/classes/${c.id}.png',
                fallbackIcon: c.icon,
                color: c.color,
                size: 52,
              ),
              onTap: () => setState(() => _classId = c.id),
            ),
          const SectionTitle('Statistiche iniziali'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final t in StatType.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          SizedBox(width: 70, child: Text(t.label)),
                          Expanded(
                            child: StatBar(
                              value: stats.get(t).round(),
                              max: t == StatType.vita ? 60 : 16,
                              color: t == StatType.vita ? GameColors.hp : cls.color,
                              height: 8,
                            ),
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '${stats.get(t).round()}',
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Prima abilità: ${cls.abilities.first.name}. ${cls.abilities.first.description}',
                    style: const TextStyle(fontSize: 13, color: GameColors.textDim),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () {
              ref.read(gameProvider.notifier).createCharacter(_name.text, _raceId, _classId);
              Navigator.of(context).pop();
            },
            child: const Text('Entra nella città'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final Widget art;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? GameColors.surfaceHigh : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? GameColors.gold : Colors.white.withValues(alpha: 0.06),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              art,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 13, color: GameColors.textDim)),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.check_circle, color: GameColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}
