import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/floors.dart';
import '../../data/materials.dart';
import '../../data/recipes.dart';
import '../../engine/progression.dart';
import '../../models/defs.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

/// Pannello per provare il gioco senza giocare. Si spegne in config.dart.
class GodModeScreen extends ConsumerStatefulWidget {
  const GodModeScreen({super.key});

  @override
  ConsumerState<GodModeScreen> createState() => _GodModeScreenState();
}

class _GodModeScreenState extends ConsumerState<GodModeScreen> {
  MaterialCategory? _filter;

  GameController get _ctrl => ref.read(gameProvider.notifier);

  void _done(String msg) => showSnack(context, msg);

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final list = materials.where((m) => _filter == null || m.category == _filter).toList()
      ..sort((a, b) {
        final c = a.category.index.compareTo(b.category.index);
        return c != 0 ? c : a.rarity.index.compareTo(b.rarity.index);
      });

    Widget row(List<Widget> buttons) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: buttons[i]),
              ],
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('MODALITÀ DIO')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          PixelPanel(
            fill: Px.purple,
            border: Px.gold,
            child: Row(
              children: [
                PixelIcon('stella', scale: 3),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Strumenti per provare il gioco. Non usarli se vuoi giocare sul serio: '
                    'i trofei si sbloccano lo stesso.',
                    style: Px.body(18),
                  ),
                ),
              ],
            ),
          ),
          PixelPanel(
            onTap: () => _ctrl.godToggle(!p.godMode),
            fill: p.godMode ? Px.slate : Px.night,
            border: p.godMode ? Px.gold : Px.steel,
            child: Row(
              children: [
                PixelIcon(p.godMode ? 'scudo_su' : 'teschio', scale: 2.5),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IMMORTALE: ${p.godMode ? 'SÌ' : 'NO'}',
                          style: Px.title(8, color: p.godMode ? Px.gold : Px.white)),
                      Text('La Vita non scende sotto 1 e in combattimento compare "Vinci subito".',
                          style: Px.body(17, color: Px.mist)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const PixelHeading('Eroe'),
          Text('Livello ${p.level} · ${formatCoins(p.coins)}', style: Px.body(19)),
          row([
            PixelButton('Liv +1', style: PixelButtonStyle.secondary, onPressed: () => _ctrl.godSetLevel(p.level + 1)),
            PixelButton('Liv +5', style: PixelButtonStyle.secondary, onPressed: () => _ctrl.godSetLevel(p.level + 5)),
            PixelButton('Liv 20', style: PixelButtonStyle.secondary, onPressed: () => _ctrl.godSetLevel(20)),
          ]),
          row([
            PixelButton('Liv 1', style: PixelButtonStyle.secondary, onPressed: () => _ctrl.godSetLevel(1)),
            PixelButton('Liv max', style: PixelButtonStyle.secondary, onPressed: () => _ctrl.godSetLevel(maxLevel)),
            PixelButton('Cura', icon: 'cuore', style: PixelButtonStyle.secondary, onPressed: () {
              _ctrl.godHeal();
              _done('Vita piena.');
            }),
          ]),
          row([
            PixelButton('+10 oro', icon: 'moneta', style: PixelButtonStyle.gold, onPressed: () => _ctrl.godAddCoins(1000)),
            PixelButton('+100 oro', icon: 'moneta', style: PixelButtonStyle.gold, onPressed: () => _ctrl.godAddCoins(10000)),
          ]),
          const PixelHeading('Mondo'),
          row([
            PixelButton('Tutti i piani', icon: 'scale', onPressed: () {
              _ctrl.godUnlockFloors();
              _done('Sbloccati i piani 1–${floors.length}, boss compresi.');
            }),
          ]),
          row([
            PixelButton('Tutte le ricette', icon: 'commissioni', onPressed: () {
              _ctrl.godLearnAllRecipes();
              _done('Conosci tutte le ${recipes.length} ricette.');
            }),
          ]),
          row([
            PixelButton(
              'Spedizione finita',
              icon: 'clessidra',
              onPressed: p.isExploring
                  ? () {
                      _ctrl.godFinishExploration();
                      _done('La spedizione è tornata: raccogli il bottino.');
                    }
                  : null,
            ),
          ]),
          const PixelHeading('Materiali'),
          row([
            PixelButton('Tutti x5', icon: 'zaino', onPressed: () {
              _ctrl.godAddAllMaterials(5);
              _done('+5 di ogni materiale.');
            }),
            PixelButton('Tutti x20', icon: 'zaino', onPressed: () {
              _ctrl.godAddAllMaterials(20);
              _done('+20 di ogni materiale.');
            }),
          ]),
          const SizedBox(height: 6),
          // Filtro per categoria
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              GestureDetector(
                onTap: () => setState(() => _filter = null),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _filter == null ? Px.slate : Px.ink,
                    border: Border.all(color: _filter == null ? Px.gold : Px.steel, width: 2),
                  ),
                  child: Text('TUTTI', style: Px.title(6)),
                ),
              ),
              for (final c in MaterialCategory.values)
                GestureDetector(
                  onTap: () => setState(() => _filter = c),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _filter == c ? Px.slate : Px.ink,
                      border: Border.all(color: _filter == c ? Px.gold : Px.steel, width: 2),
                    ),
                    child: PixelIcon(iconForCategory(c), scale: 1.6),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (final m in list)
            MaterialRow(
              materialId: m.id,
              count: p.materialCount(m.id),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('x${p.materialCount(m.id)}', style: Px.title(6, color: Px.mist)),
                  const SizedBox(width: 6),
                  PixelButton('+1',
                      expand: false,
                      height: 32,
                      style: PixelButtonStyle.secondary,
                      onPressed: () => _ctrl.godAddMaterial(m.id, 1)),
                  const SizedBox(width: 4),
                  PixelButton('+10',
                      expand: false,
                      height: 32,
                      style: PixelButtonStyle.secondary,
                      onPressed: () => _ctrl.godAddMaterial(m.id, 10)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
