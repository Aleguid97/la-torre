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
      showSnack(context, 'Il banco può contenere al massimo $_maxBench materiali.');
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
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Combinazione sconosciuta'),
          content: const Text(
              'Non conosci una ricetta con questi materiali. Se la combinazione '
              'non esiste, i materiali andranno perduti. Provi lo stesso?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Prova')),
          ],
        ),
      );
      if (ok != true) return;
    }

    final out = ref.read(gameProvider.notifier).craft(widget.station, Map.of(_bench));
    if (!mounted) return;
    setState(_bench.clear);
    final item = out.item;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(out.success ? (out.newRecipe ? 'Scoperta!' : 'Fatto!') : 'Fallito'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(out.message),
            if (item != null) ...[
              const SizedBox(height: 12),
              ItemTile(item: item),
              if (out.luckyUpgrade)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('Colpo di fortuna: la rarità è salita!',
                      style: TextStyle(color: GameColors.gold)),
                ),
            ],
          ],
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final s = widget.station;
    final blocked = p.isExploring
        ? 'Il tuo personaggio è in esplorazione: non può craftare.'
        : p.inTower
            ? 'Sei nella torre. Torna in città per usare le postazioni.'
            : null;

    final stationRecipes = recipes.where((r) => r.station == s).toList();
    final known = stationRecipes.where((r) => p.knownRecipes.contains(r.id)).toList();
    final unknownCount = stationRecipes.length - known.length;

    final counts = categoryCounts(_bench);
    final match = _bench.isEmpty ? null : matchRecipe(s, _bench);
    final matchKnown = match != null && p.knownRecipes.contains(match.id);

    // Materiali del magazzino raggruppati per categoria.
    final owned = p.materials.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) {
        final ma = materialById(a.key);
        final mb = materialById(b.key);
        if (ma == null || mb == null) return 0;
        final c = ma.category.index.compareTo(mb.category.index);
        return c != 0 ? c : ma.rarity.index.compareTo(mb.rarity.index);
      });

    return Scaffold(
      appBar: AppBar(title: Text(s.placeName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              GameArt(
                asset: 'assets/game/places/${s.name}.png',
                fallbackIcon: s.icon,
                color: s.color,
                size: 64,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.placeDescription,
                    style: const TextStyle(color: GameColors.textDim)),
              ),
            ],
          ),
          if (blocked != null) ...[
            const SizedBox(height: 12),
            Card(
              color: GameColors.surfaceHigh,
              child: ListTile(
                leading: const Icon(Icons.info_outline, color: GameColors.gold),
                title: Text(blocked),
              ),
            ),
          ],
          const SectionTitle('Banco di lavoro'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_bench.isEmpty)
                    const Text(
                      'Aggiungi materiali dal magazzino qui sotto. Conta il tipo di '
                      'materiale; quali materiali scegli decide la rarità.',
                      style: TextStyle(color: GameColors.textDim),
                    )
                  else ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final e in _bench.entries)
                          InputChip(
                            label: Text('${materialById(e.key)?.name ?? e.key} x${e.value}'),
                            avatar: Icon(materialById(e.key)?.category.icon,
                                size: 16, color: materialById(e.key)?.rarity.color),
                            onDeleted: () => _remove(e.key),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      counts.entries.map((e) => '${e.value} ${e.key.label}').join(' + '),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      matchKnown
                          ? 'Ricetta: ${templateById(match.outputId).name} · rarità ${match.fixedRarity != null ? '' : 'prevista '}${(match.fixedRarity ?? baseRarity(_bench)).label}'
                          : 'Combinazione sconosciuta.',
                      style: TextStyle(
                        fontSize: 13,
                        color: matchKnown
                            ? (match.fixedRarity ?? baseRarity(_bench)).color
                            : GameColors.textDim,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _bench.isEmpty ? null : () => setState(_bench.clear),
                          child: const Text('Svuota'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          icon: Icon(s.icon),
                          label: const Text('Prova'),
                          onPressed: _bench.isEmpty || blocked != null ? null : _try,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(
            'Ricettario',
            trailing: Text(
              unknownCount > 0 ? 'da scoprire: $unknownCount' : 'completo',
              style: const TextStyle(fontSize: 12, color: GameColors.textDim),
            ),
          ),
          if (known.isEmpty)
            const Text('Nessuna ricetta conosciuta. Sperimenta o comprale all\'Emporio.',
                style: TextStyle(color: GameColors.textDim)),
          for (final r in known)
            Card(
              child: ListTile(
                leading: GameArt(
                  asset: 'assets/game/items/${r.outputId}.png',
                  fallbackIcon: templateById(r.outputId).kind.icon,
                  color: s.color,
                  size: 40,
                  radius: 10,
                ),
                title: Text(templateById(r.outputId).name),
                subtitle: Text(describeRecipe(r)),
                trailing: TextButton(
                  child: const Text('Prepara'),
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
              ),
            ),
          const SectionTitle('Magazzino'),
          if (owned.isEmpty)
            const Text('Il magazzino è vuoto. Esplora la torre per raccogliere materiali.',
                style: TextStyle(color: GameColors.textDim)),
          for (final e in owned)
            MaterialRow(
              materialId: e.key,
              count: e.value,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${e.value - (_bench[e.key] ?? 0)}'),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: e.value - (_bench[e.key] ?? 0) > 0 ? () => _add(e.key) : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
