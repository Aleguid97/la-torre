import 'dart:math';

import '../models/defs.dart';

/// Tira una tabella di drop e aggiunge il risultato a [into].
void rollDrops(
  List<DropEntry> table,
  Random rng,
  Map<String, int> into, {
  double chanceMultiplier = 1,
}) {
  for (final d in table) {
    if (rng.nextDouble() < d.chance * chanceMultiplier) {
      final qty = d.min + (d.max > d.min ? rng.nextInt(d.max - d.min + 1) : 0);
      into[d.materialId] = (into[d.materialId] ?? 0) + qty;
    }
  }
}

/// Monete con una piccola variazione casuale (±20%).
int rollCoins(int base, Random rng) =>
    max(0, (base * (0.8 + rng.nextDouble() * 0.4)).round());

/// Numero di nemici in un incontro: da 1 a 3, i gruppi grandi sono più rari.
int rollEncounterSize(Random rng) {
  final r = rng.nextDouble();
  if (r < 0.55) return 1;
  if (r < 0.88) return 2;
  return 3;
}
