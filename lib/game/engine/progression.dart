import 'dart:math';

import '../data/races_classes.dart';
import '../models/defs.dart';
import '../models/player.dart';
import '../models/stats.dart';

const int maxLevel = 100;

/// XP necessaria per passare dal livello [level] al successivo.
int xpToNext(int level) => (30 * pow(level, 1.5)).round() + 20;

/// Statistiche "nude": razza + classe + crescita per livello.
Stats baseStats(PlayerCharacter p) {
  final race = raceById(p.raceId);
  final cls = classById(p.classId);
  return race.base + cls.base + (race.growth + cls.growth) * (p.level - 1).toDouble();
}

/// Statistiche complete con equipaggiamento e cibo.
Stats totalStats(PlayerCharacter p) {
  var s = baseStats(p);
  for (final slot in EquipSlot.values) {
    final item = p.equippedIn(slot);
    if (item == null) continue;
    s = s + item.bonusStats + Stats(difesa: item.defense.toDouble());
  }
  final food = p.food;
  if (food != null) s = s + food.stats;
  return s;
}

int maxHp(PlayerCharacter p) => max(1, totalStats(p).vita.round());

/// Attacco usato da attacchi base e abilità.
double attackPower(PlayerCharacter p) {
  final stats = totalStats(p);
  final weapon = p.equippedIn(EquipSlot.arma);
  final category = weapon?.template.weaponCategory;
  if (weapon == null || category == null) {
    return stats.forza * 0.8 + 1;
  }
  final cls = classById(p.classId);
  final proficient = cls.weapons.contains(category);
  final raw = stats.get(category.scalingStat) + weapon.attack;
  return proficient ? raw * 1.15 : raw;
}

bool isProficientWith(PlayerCharacter p, WeaponCategory c) =>
    classById(p.classId).weapons.contains(c);

double critChance(double agility) => min(0.40, 0.05 + agility * 0.003);

double hitChance(double attackerAgi, double defenderAgi) =>
    (0.92 + (attackerAgi - defenderAgi) * 0.01).clamp(0.6, 0.98).toDouble();

/// Riduzione del danno data dalla Difesa.
int mitigate(double raw, double defense) =>
    max(1, (raw * 40 / (40 + max(0, defense))).round());

List<AbilityDef> unlockedAbilities(PlayerCharacter p) => classById(p.classId)
    .abilities
    .where((a) => a.level <= p.level)
    .toList();

/// Aggiunge XP e gestisce i passaggi di livello. Ritorna i livelli guadagnati.
int gainXp(PlayerCharacter p, int amount) {
  if (p.level >= maxLevel) return 0;
  final oldMax = maxHp(p);
  p.xp += amount;
  var gained = 0;
  while (p.level < maxLevel && p.xp >= xpToNext(p.level)) {
    p.xp -= xpToNext(p.level);
    p.level++;
    gained++;
  }
  if (p.level >= maxLevel) p.xp = 0;
  if (gained > 0) {
    // La Vita guadagnata salendo di livello si aggiunge anche a quella attuale.
    p.hp = min(maxHp(p), p.hp + (maxHp(p) - oldMax));
  }
  return gained;
}

/// Una stima della forza complessiva, utile per l'esplorazione automatica.
double powerScore(PlayerCharacter p) {
  final s = totalStats(p);
  return attackPower(p) * 2 + s.difesa * 1.5 + s.vita * 0.25 + s.agilita * 0.5;
}
