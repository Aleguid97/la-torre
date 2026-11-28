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
      appBar: AppBar(title: const Text('NUOVO EROE')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Anteprima dello sprite con razza e classe scelte
          PixelPanel(
            padding: EdgeInsets.zero,
            child: PixelScene(
              biome: 'prateria',
              height: 150,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: PixelIcon.grid(heroSprite(_classId, _raceId), scale: 6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            maxLength: 20,
            style: Px.body(24),
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const PixelHeading('Razza'),
          Row(
            children: [
              for (final r in races)
                Expanded(
                  child: _ChoiceBox(
                    selected: r.id == _raceId,
                    label: r.name,
                    grid: heroSprite(_classId, r.id),
                    onTap: () => setState(() => _raceId = r.id),
                  ),
                ),
            ],
          ),
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(race.description, style: Px.body(19)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    PixelIcon('stella', scale: 1.5),
                    const SizedBox(width: 6),
                    Expanded(child: Text(race.perk, style: Px.body(18, color: Px.gold))),
                  ],
                ),
              ],
            ),
          ),
          const PixelHeading('Classe'),
          Row(
            children: [
              for (final c in classes)
                Expanded(
                  child: _ChoiceBox(
                    selected: c.id == _classId,
                    label: c.name,
                    grid: heroSprite(c.id, _raceId),
                    onTap: () => setState(() => _classId = c.id),
                  ),
                ),
            ],
          ),
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cls.description, style: Px.body(19)),
                const SizedBox(height: 6),
                Text('Prima abilità: ${cls.abilities.first.name}',
                    style: Px.body(18, color: Px.gold)),
                Text(cls.abilities.first.description, style: Px.body(17, color: Px.mist)),
              ],
            ),
          ),
          const PixelHeading('Statistiche iniziali'),
          PixelPanel(
            child: Column(
              children: [
                for (final t in StatType.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(width: 50, child: Text(t.short, style: Px.title(7, color: Px.silver))),
                        Expanded(
                          child: PixelBar(
                            value: stats.get(t).round(),
                            max: t == StatType.vita ? 60 : 16,
                            color: t == StatType.vita ? Px.red : Px.gold,
                            segments: 10,
                            height: 7,
                          ),
                        ),
                        SizedBox(
                          width: 40,
                          child: Text('${stats.get(t).round()}',
                              textAlign: TextAlign.right, style: Px.body(20)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PixelButton(
            'Entra in città',
            icon: 'freccia',
            onPressed: () {
              ref.read(gameProvider.notifier).createCharacter(_name.text, _raceId, _classId);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _ChoiceBox extends StatelessWidget {
  final bool selected;
  final String label;
  final PixelGrid grid;
  final VoidCallback onTap;

  const _ChoiceBox({
    required this.selected,
    required this.label,
    required this.grid,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      fill: selected ? Px.slate : Px.night,
      border: selected ? Px.gold : Px.steel,
      onTap: onTap,
      child: Column(
        children: [
          PixelIcon.grid(grid, scale: 3),
          const SizedBox(height: 6),
          Text(label.toUpperCase(),
              style: Px.title(7, color: selected ? Px.gold : Px.parch), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
