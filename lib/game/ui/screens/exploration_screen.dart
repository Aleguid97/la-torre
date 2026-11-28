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
    await showPixelDialog<void>(
      context,
      title: r.aborted ? 'Ritorno anticipato' : 'Spedizione conclusa',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.aborted
              ? 'Il piano era troppo pericoloso: il tuo eroe si è ritirato '
                  'dopo ${r.encounters} scontri, perdendo metà del bottino.'
              : 'Scontri vinti: ${r.victories} su ${r.encounters}.'),
          const SizedBox(height: 8),
          Row(children: [Text('+${r.xp} ESP   ', style: Px.body(20, color: Px.blue)), CoinsText(r.coins)]),
          if (res.levels > 0) Text('LIVELLO SU! (+${res.levels})', style: Px.title(8, color: Px.yellow)),
          const SizedBox(height: 10),
          MaterialsSummary(r.materials, emptyText: 'Nessun materiale.'),
        ],
      ),
      actions: [PixelButton('OK', onPressed: () => Navigator.pop(context))],
    );
  }

  Future<void> _cancel() async {
    final ok = await showPixelDialog<bool>(
      context,
      title: 'Richiamare l\'eroe?',
      body: const Text('Tornerà subito, ma senza bottino né esperienza.'),
      actions: [
        PixelButton('No', style: PixelButtonStyle.secondary, onPressed: () => Navigator.pop(context, false)),
        PixelButton('Richiama', style: PixelButtonStyle.danger, onPressed: () => Navigator.pop(context, true)),
      ],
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
        appBar: AppBar(title: const Text('SPEDIZIONE')),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            PixelScene(
              biome: sceneForBiome(floor?.biome ?? 'prateria'),
              height: 170,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Opacity(
                    opacity: done ? 1 : 0.5,
                    child: PixelIcon.grid(heroSprite(p.classId, p.raceId), scale: 4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('PIANO ${e.floor}${floor != null ? ' · ${floor.name.toUpperCase()}' : ''}',
                      style: Px.title(9, color: Px.gold, shadow: true)),
                  const SizedBox(height: 4),
                  Text('Durata: ${formatMinutes(e.minutes)}', style: Px.body(19, color: Px.mist)),
                  PixelPanel(
                    child: Column(
                      children: [
                        PixelIcon(done ? 'spunta' : 'clessidra', scale: 4),
                        const SizedBox(height: 8),
                        Text(done ? 'TORNATO!' : _fmt(e.remaining(now)),
                            style: Px.title(14, color: done ? Px.green : Px.white)),
                        const SizedBox(height: 10),
                        PixelBar(value: total - left, max: total, color: Px.gold, segments: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (done)
                    PixelButton('Raccogli il bottino', icon: 'zaino', onPressed: _collect)
                  else
                    PixelButton('Richiama subito', style: PixelButtonStyle.danger, onPressed: _cancel),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final available = floors.where((f) => f.number <= p.highestFloorUnlocked).toList();
    final selected = _floor ?? available.last.number;
    final chance = explorationWinChance(p, selected);

    return Scaffold(
      appBar: AppBar(title: const Text('SPEDIZIONI')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          Row(
            children: [
              PixelIcon('spedizioni', scale: 4),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'L\'eroe esplora da solo, anche ad app chiusa. Più resta, più porta indietro. '
                  'Sopra il tuo livello rischia di ritirarsi e perdere metà del bottino.',
                  style: Px.body(18, color: Px.mist),
                ),
              ),
            ],
          ),
          if (p.inTower)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Sei nella torre: torna in città per partire.', style: Px.body(19, color: Px.gold)),
            ),
          const PixelHeading('Piano'),
          for (final f in available)
            PixelPanel(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.all(4),
              fill: f.number == selected ? Px.slate : Px.night,
              border: f.number == selected ? Px.gold : Px.steel,
              onTap: () => setState(() => _floor = f.number),
              child: Row(
                children: [
                  PixelIcon(iconForBiome(f.biome), scale: 2.5),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${f.number} · ${f.name.toUpperCase()}', style: Px.title(7, color: Px.white)),
                        Text('Livello ${f.recommendedLevel} · rischio ${riskLabel(explorationWinChance(p, f.number))}',
                            style: Px.body(17, color: Px.mist)),
                      ],
                    ),
                  ),
                  if (f.number == selected) PixelIcon('spunta', scale: 2),
                ],
              ),
            ),
          const PixelHeading('Durata'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in explorationDurations)
                SizedBox(
                  width: 104,
                  child: PixelButton(
                    formatMinutes(m),
                    height: 38,
                    style: m == _minutes ? PixelButtonStyle.gold : PixelButtonStyle.secondary,
                    onPressed: () => setState(() => _minutes = m),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Circa ${(_minutes ~/ 6).clamp(1, 999)} scontri · rischio ${riskLabel(chance)}',
              style: Px.body(19)),
          const SizedBox(height: 14),
          PixelButton(
            'Parti',
            icon: 'spedizioni',
            onPressed: p.inTower
                ? null
                : () {
                    final err = ref.read(gameProvider.notifier).startExploration(selected, _minutes);
                    if (err != null) showSnack(context, err);
                  },
          ),
        ],
      ),
    );
  }
}
