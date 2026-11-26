import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/floors.dart';
import '../../engine/exploration_engine.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class ExplorationScreen extends ConsumerStatefulWidget {
  const ExplorationScreen({super.key});

  @override
  ConsumerState<ExplorationScreen> createState() => _ExplorationScreenState();
}

class _ExplorationScreenState extends ConsumerState<ExplorationScreen> {
  Timer? _ticker;
  int? _floor;
  int _minutes = explorationDurations.first;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  Future<void> _collect() async {
    final res = ref.read(gameProvider.notifier).collectExploration();
    if (res == null || !mounted) return;
    final r = res.report;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(r.aborted ? 'Ritorno anticipato' : 'Spedizione conclusa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.aborted
                  ? 'Il piano era troppo pericoloso: il personaggio si è ritirato '
                      'dopo ${r.encounters} scontri, perdendo metà del bottino.'
                  : 'Scontri vinti: ${r.victories} su ${r.encounters}.'),
              const SizedBox(height: 8),
              Row(children: [Text('+${r.xp} XP   '), CoinsText(r.coins)]),
              if (res.levels > 0)
                Text('Sali di livello! (+${res.levels})',
                    style: const TextStyle(color: GameColors.xp, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              MaterialsSummary(r.materials, emptyText: 'Nessun materiale.'),
            ],
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Richiamare il personaggio?'),
        content: const Text('Tornerà subito, ma senza bottino né esperienza.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Richiama')),
        ],
      ),
    );
    if (ok == true) ref.read(gameProvider.notifier).cancelExploration();
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final e = p.exploration;

    if (e != null) {
      final now = DateTime.now();
      final done = e.isDone(now);
      final total = e.minutes * 60;
      final left = e.remaining(now).inSeconds;
      final floor = floorByNumber(e.floor);
      return Scaffold(
        appBar: AppBar(title: const Text('Spedizioni')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (floor != null)
              GameArt(
                asset: 'assets/game/floors/floor_${floor.number}.png',
                fallbackIcon: floor.icon,
                color: floor.color,
                size: MediaQuery.of(context).size.width - 32,
                radius: 18,
              ),
            const SizedBox(height: 14),
            Text(
              'Piano ${e.floor}${floor != null ? ' · ${floor.name}' : ''}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text('Durata: ${formatMinutes(e.minutes)}',
                style: const TextStyle(color: GameColors.textDim)),
            const SizedBox(height: 14),
            StatBar(
              value: total - left,
              max: total,
              color: GameColors.gold,
              label: done ? 'Tornato!' : 'Ritorno tra ${_fmt(e.remaining(now))}',
            ),
            const SizedBox(height: 20),
            if (done)
              FilledButton.icon(
                icon: const Icon(Icons.inventory_2),
                label: const Text('Raccogli il bottino'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: _collect,
              )
            else
              OutlinedButton(
                onPressed: _cancel,
                child: const Text('Richiama subito (perdi tutto)'),
              ),
          ],
        ),
      );
    }

    final available = floors.where((f) => f.number <= p.highestFloorUnlocked).toList();
    final selected = _floor ?? available.last.number;
    final chance = explorationWinChance(p, selected);

    return Scaffold(
      appBar: AppBar(title: const Text('Spedizioni')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Il personaggio esplora da solo, anche ad app chiusa. Più a lungo resta, '
            'più porta indietro. Se il piano è sopra il tuo livello, rischia di ritirarsi '
            'e perdere metà del bottino. Mentre è via non puoi combattere né craftare.',
            style: TextStyle(color: GameColors.textDim),
          ),
          if (p.inTower) ...[
            const SizedBox(height: 12),
            const Text('Sei nella torre: torna in città per partire.',
                style: TextStyle(color: GameColors.gold)),
          ],
          const SectionTitle('Piano'),
          for (final f in available)
            Card(
              color: f.number == selected ? GameColors.surfaceHigh : null,
              child: ListTile(
                leading: Icon(f.icon, color: f.color),
                title: Text('Piano ${f.number} · ${f.name}'),
                subtitle: Text('Livello consigliato ${f.recommendedLevel} · '
                    'rischio ${riskLabel(explorationWinChance(p, f.number))}'),
                trailing: f.number == selected
                    ? const Icon(Icons.check_circle, color: GameColors.gold)
                    : null,
                onTap: () => setState(() => _floor = f.number),
              ),
            ),
          const SectionTitle('Durata'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in explorationDurations)
                ChoiceChip(
                  label: Text(formatMinutes(m)),
                  selected: m == _minutes,
                  onSelected: (_) => setState(() => _minutes = m),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Circa ${(_minutes ~/ 6).clamp(1, 999)} scontri · rischio ${riskLabel(chance)}',
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            icon: const Icon(Icons.explore),
            label: const Text('Parti'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: p.inTower
                ? null
                : () {
                    final err =
                        ref.read(gameProvider.notifier).startExploration(selected, _minutes);
                    if (err != null) showSnack(context, err);
                  },
          ),
        ],
      ),
    );
  }
}
