import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/items.dart';
import '../../data/materials.dart';
import '../../data/recipes.dart';
import '../../engine/crafting_engine.dart';
import '../../models/defs.dart';
import '../../models/rarity.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

const int _maxBench = 8;

class CraftingScreen extends ConsumerStatefulWidget {
  final Station station;
  const CraftingScreen({super.key, required this.station});

  @override
  ConsumerState<CraftingScreen> createState() => _CraftingScreenState();
}

class _CraftingScreenState extends ConsumerState<CraftingScreen> {
  final Map<String, int> _bench = {};

  int get _benchUnits => _bench.values.fold(0, (a, b) => a + b);

  void _add(String id) {
    if (_benchUnits >= _maxBench) {
      showSnack(context, 'Il banco contiene al massimo $_maxBench materiali.');
      return;
    }
    setState(() => _bench[id] = (_bench[id] ?? 0) + 1);
  }

  void _remove(String id) {
    setState(() {
      final n = (_bench[id] ?? 0) - 1;
      if (n <= 0) {
        _bench.remove(id);
      } else {
        _bench[id] = n;
      }
    });
  }

  Future<void> _try() async {
    final p = ref.read(gameProvider).active!;
    final match = matchRecipe(widget.station, _bench);
    final known = match != null && p.knownRecipes.contains(match.id);
    if (!known) {
      final ok = await showPixelDialog<bool>(
        context,
        title: 'Combinazione sconosciuta',
        body: const Text('Non conosci una ricetta con questi materiali. Se la combinazione '
            'non esiste, i materiali andranno perduti. Provi lo stesso?'),
        actions: [
          PixelButton('No', style: PixelButtonStyle.secondary, onPressed: () => Navigator.pop(context, false)),
          PixelButton('Prova', onPressed: () => Navigator.pop(context, true)),
        ],
      );
      if (ok != true) return;
    }

    final out = ref.read(gameProvider.notifier).craft(widget.station, Map.of(_bench));
    if (!mounted) return;
    setState(_bench.clear);
    final item = out.item;
    await showPixelDialog<void>(
      context,
      title: out.success ? (out.newRecipe ? 'Scoperta!' : 'Fatto!') : 'Fallito',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item == null) Center(child: PixelIcon('croce', scale: 4)),
          if (item == null) const SizedBox(height: 8),
          Text(out.message),
          if (item != null) ...[
            const SizedBox(height: 10),
            ItemTile(item: item),
            if (out.luckyUpgrade)
              Text('Colpo di fortuna: la rarità è salita!', style: Px.body(19, color: Px.gold)),
          ],
        ],
      ),
      actions: [PixelButton('OK', onPressed: () => Navigator.pop(context))],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final s = widget.station;
    final blocked = p.isExploring
        ? 'Il tuo eroe è in esplorazione: non può craftare.'
        : p.inTower
            ? 'Sei nella torre. Torna in città per usare le postazioni.'
            : null;

    final stationRecipes = recipes.where((r) => r.station == s).toList();
    final known = stationRecipes.where((r) => p.knownRecipes.contains(r.id)).toList();
    final unknownCount = stationRecipes.length - known.length;

    final counts = categoryCounts(_bench);
    final match = _bench.isEmpty ? null : matchRecipe(s, _bench);
    final matchKnown = match != null && p.knownRecipes.contains(match.id);
    final preview = matchKnown ? (match.fixedRarity ?? baseRarity(_bench)) : null;

    final owned = p.materials.entries.where((e) => e.value > 0 && materialById(e.key) != null).toList()
      ..sort((a, b) {
        final ma = materialById(a.key)!;
        final mb = materialById(b.key)!;
        final c = ma.category.index.compareTo(mb.category.index);
        return c != 0 ? c : ma.rarity.index.compareTo(mb.rarity.index);
      });

    return Scaffold(
      appBar: AppBar(title: Text(s.placeName.toUpperCase())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          Row(
            children: [
              PixelIcon(iconForStation(s), scale: 5),
              const SizedBox(width: 12),
              Expanded(child: Text(s.placeDescription, style: Px.body(19, color: Px.mist))),
            ],
          ),
          if (blocked != null)
            PixelPanel(
              fill: Px.slate,
              border: Px.gold,
              child: Text(blocked, style: Px.body(19, color: Px.gold)),
            ),
          const PixelHeading('Banco di lavoro'),
          PixelPanel(
            fill: Px.darkBrown,
            border: Px.brown,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Gli 8 posti del banco
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final e in _bench.entries)
                      for (var i = 0; i < e.value; i++)
                        GestureDetector(
                          onTap: () => _remove(e.key),
                          child: IconSlot(
                            iconForCategory(materialById(e.key)!.category),
                            border: materialById(e.key)!.rarity.color,
                            size: 40,
                          ),
                        ),
                    for (var i = _benchUnits; i < _maxBench; i++)
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Px.ink.withValues(alpha: 0.5),
                          border: Border.all(color: Px.brown, width: 3),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_bench.isEmpty)
                  Text('Tocca i materiali del magazzino per metterli sul banco. '
                      'Conta il tipo di materiale; quali scegli decide la rarità.',
                      style: Px.body(18, color: Px.peach))
                else ...[
                  Text(
                    [
                      for (final e in _bench.entries) '${materialById(e.key)!.name} x${e.value}',
                    ].join(', '),
                    style: Px.body(18, color: Px.peach),
                  ),
                  Text(counts.entries.map((e) => '${e.value} ${e.key.label}').join(' + '),
                      style: Px.body(19)),
                  Text(
                    preview != null
                        ? 'Ricetta: ${templateById(match!.outputId).name} · ${preview.label}'
                        : 'Combinazione sconosciuta',
                    style: Px.body(19, color: preview?.color ?? Px.mist),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: PixelButton('Svuota',
                          style: PixelButtonStyle.secondary,
                          onPressed: _bench.isEmpty ? null : () => setState(_bench.clear)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PixelButton('Prova',
                          icon: iconForStation(s),
                          onPressed: _bench.isEmpty || blocked != null ? null : _try),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PixelHeading(
            'Ricettario',
            trailing: Text(unknownCount > 0 ? '?$unknownCount' : 'OK',
                style: Px.title(7, color: Px.mist)),
          ),
          if (known.isEmpty)
            Text('Nessuna ricetta conosciuta. Sperimenta o comprale all\'Emporio.',
                style: Px.body(18, color: Px.mist)),
          for (final r in known)
            PixelPanel(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  IconSlot(iconForItem(templateById(r.outputId)),
                      border: r.fixedRarity?.color ?? Px.slate, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(templateById(r.outputId).name.toUpperCase(),
                            style: Px.title(7, color: r.fixedRarity?.color ?? Px.white)),
                        const SizedBox(height: 2),
                        Text(describeRecipe(r), style: Px.body(17, color: Px.silver)),
                      ],
                    ),
                  ),
                  PixelButton(
                    'Prepara',
                    expand: false,
                    height: 36,
                    style: PixelButtonStyle.secondary,
                    onPressed: () {
                      final fill = autoFill(p, r);
                      if (fill == null) {
                        showSnack(context, 'Ti mancano dei materiali per questa ricetta.');
                        return;
                      }
                      setState(() {
                        _bench
                          ..clear()
                          ..addAll(fill);
                      });
                    },
                  ),
                ],
              ),
            ),
          const PixelHeading('Magazzino'),
          if (owned.isEmpty)
            Text('Il magazzino è vuoto. Esplora la torre per raccogliere materiali.',
                style: Px.body(18, color: Px.mist)),
          for (final e in owned)
            MaterialRow(
              materialId: e.key,
              count: e.value,
              onTap: e.value - (_bench[e.key] ?? 0) > 0 ? () => _add(e.key) : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('x${e.value - (_bench[e.key] ?? 0)}', style: Px.title(7)),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: e.value - (_bench[e.key] ?? 0) > 0 ? 1 : 0.3,
                    child: PixelIcon('piu', scale: 2),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
