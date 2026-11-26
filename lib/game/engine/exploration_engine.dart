import 'dart:math';

import '../data/floors.dart';
import '../data/monsters.dart';
import '../models/player.dart';
import 'loot.dart';

// Esplorazione automatica in tempo reale: il risultato si calcola al ritorno.

const explorationDurations = <int>[15, 30, 60, 120, 240, 480];

String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

class ExplorationReport {
  final int floor;
  final int encounters;
  final int victories;
  final bool aborted;
  final Map<String, int> materials;
  final int coins;
  final int xp;

  const ExplorationReport({
    required this.floor,
    required this.encounters,
    required this.victories,
    required this.aborted,
    required this.materials,
    required this.coins,
    required this.xp,
  });
}

/// Probabilità di vincere ogni scontro, in base al divario di livello.
double explorationWinChance(PlayerCharacter p, int floorNumber) {
  final floor = floorByNumber(floorNumber);
  if (floor == null) return 0;
  final gap = floor.recommendedLevel - p.level;
  if (gap <= 0) return 0.95;
  return max(0.1, 0.95 - 0.15 * gap);
}

String riskLabel(double winChance) {
  if (winChance >= 0.9) return 'Basso';
  if (winChance >= 0.7) return 'Medio';
  if (winChance >= 0.45) return 'Alto';
  return 'Molto alto';
}

ExplorationReport resolveExploration(
  PlayerCharacter p,
  Exploration e,
  Random rng,
) {
  final floor = floorByNumber(e.floor);
  if (floor == null) {
    return ExplorationReport(
      floor: e.floor,
      encounters: 0,
      victories: 0,
      aborted: true,
      materials: const {},
      coins: 0,
      xp: 0,
    );
  }

  final total = max(1, e.minutes ~/ 6);
  final winChance = explorationWinChance(p, e.floor);
  final overLevel = floor.recommendedLevel > p.level;
  final mats = <String, int>{};
  var xp = 0.0;
  var coins = 0;
  var victories = 0;
  var encounters = 0;
  var aborted = false;

  for (var i = 0; i < total; i++) {
    encounters++;
    final monster = monsterById(floor.monsterIds[rng.nextInt(floor.monsterIds.length)]);
    if (rng.nextDouble() < winChance) {
      victories++;
      xp += monster.xp * 0.5;
      coins += rollCoins((monster.coins * 0.5).round(), rng);
      rollDrops(monster.drops, rng, mats);
    } else if (overLevel && rng.nextDouble() < 0.5) {
      // Solo sui piani sopra il proprio livello una sconfitta può far ritirare.
      aborted = true;
      break;
    }
    if (i % 3 == 2) rollDrops(floor.gatherables, rng, mats);
  }

  if (aborted) {
    // Ritirata: metà del bottino resta per strada.
    mats.updateAll((_, v) => v ~/ 2);
    mats.removeWhere((_, v) => v <= 0);
    coins = coins ~/ 2;
  }

  return ExplorationReport(
    floor: e.floor,
    encounters: encounters,
    victories: victories,
    aborted: aborted,
    materials: mats,
    coins: coins,
    xp: xp.round(),
  );
}
