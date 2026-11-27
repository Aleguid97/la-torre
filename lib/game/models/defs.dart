import 'package:flutter/material.dart';

import 'rarity.dart';
import 'stats.dart';

// Definizioni statiche del gioco (i "cataloghi"): non cambiano durante la partita.

// ─── Materiali ──────────────────────────────────────────────────────────────

enum MaterialCategory {
  metallo,
  legno,
  pelle,
  osso,
  fibra,
  erba,
  cristallo,
  carne,
  frutto,
  essenza,
}

extension MaterialCategoryInfo on MaterialCategory {
  String get label => switch (this) {
        MaterialCategory.metallo => 'Metallo',
        MaterialCategory.legno => 'Legno',
        MaterialCategory.pelle => 'Pelle',
        MaterialCategory.osso => 'Osso',
        MaterialCategory.fibra => 'Fibra',
        MaterialCategory.erba => 'Erba',
        MaterialCategory.cristallo => 'Cristallo',
        MaterialCategory.carne => 'Carne',
        MaterialCategory.frutto => 'Frutto',
        MaterialCategory.essenza => 'Essenza',
      };

  IconData get icon => switch (this) {
        MaterialCategory.metallo => Icons.hardware,
        MaterialCategory.legno => Icons.forest,
        MaterialCategory.pelle => Icons.texture,
        MaterialCategory.osso => Icons.pets,
        MaterialCategory.fibra => Icons.gesture,
        MaterialCategory.erba => Icons.grass,
        MaterialCategory.cristallo => Icons.diamond,
        MaterialCategory.carne => Icons.restaurant,
        MaterialCategory.frutto => Icons.eco,
        MaterialCategory.essenza => Icons.blur_on,
      };
}

class MaterialDef {
  final String id;
  final String name;
  final MaterialCategory category;
  final Rarity rarity;
  final Elemento? element;
  final int value; // in monete di rame
  final String description;

  const MaterialDef({
    required this.id,
    required this.name,
    required this.category,
    required this.rarity,
    required this.value,
    required this.description,
    this.element,
  });
}

/// Una voce di una tabella di drop o di raccolta.
class DropEntry {
  final String materialId;
  final double chance; // 0..1
  final int min;
  final int max;

  const DropEntry(this.materialId, this.chance, {this.min = 1, this.max = 1});
}

// ─── Stati alterati ─────────────────────────────────────────────────────────

enum StatusType {
  veleno,
  bruciatura,
  stordito,
  difesaGiu,
  forzaSu,
  riduzioneDanno,
  schivata,
  scudoArcano,
  rigenerazione,
  precisioneGiu,
  difesaSu,
}

extension StatusTypeInfo on StatusType {
  String get label => switch (this) {
        StatusType.veleno => 'Avvelenato',
        StatusType.bruciatura => 'In fiamme',
        StatusType.stordito => 'Stordito',
        StatusType.difesaGiu => 'Difesa ridotta',
        StatusType.forzaSu => 'Attacco aumentato',
        StatusType.riduzioneDanno => 'Danni ridotti',
        StatusType.schivata => 'Schivata',
        StatusType.scudoArcano => 'Scudo arcano',
        StatusType.rigenerazione => 'Rigenerazione',
        StatusType.precisioneGiu => 'Accecato',
        StatusType.difesaSu => 'Corazzato',
      };

  IconData get icon => switch (this) {
        StatusType.veleno => Icons.science,
        StatusType.bruciatura => Icons.local_fire_department,
        StatusType.stordito => Icons.blur_circular,
        StatusType.difesaGiu => Icons.shield_outlined,
        StatusType.forzaSu => Icons.trending_up,
        StatusType.riduzioneDanno => Icons.shield,
        StatusType.schivata => Icons.air,
        StatusType.scudoArcano => Icons.auto_awesome,
        StatusType.rigenerazione => Icons.favorite,
        StatusType.precisioneGiu => Icons.visibility_off,
        StatusType.difesaSu => Icons.security,
      };

  bool get isNegative => switch (this) {
        StatusType.veleno ||
        StatusType.bruciatura ||
        StatusType.stordito ||
        StatusType.difesaGiu ||
        StatusType.precisioneGiu =>
          true,
        _ => false,
      };
}

// ─── Mostri ─────────────────────────────────────────────────────────────────

enum MonsterSkillKind {
  colpoForte, // danno x power
  multiplo, // 2 colpi da power
  veleno, // danno normale + veleno
  brucia, // danno x power + bruciatura
  stordente, // danno normale + stordimento
  risucchio, // danno e cura metà del danno
  cura, // cura power% della Vita massima
  difesa, // Difesa aumentata per 2 turni
  accecante, // danno ridotto + precisione giù
}

class MonsterSkill {
  final String name;
  final MonsterSkillKind kind;
  final double power;
  final double chance; // probabilità di usarla nel turno

  const MonsterSkill(this.name, this.kind, {this.power = 1, this.chance = 0.25});
}

class MonsterDef {
  final String id;
  final String name;
  final String description;
  final int level;
  final int hp;
  final double attack;
  final double defense;
  final double agility;
  final int xp;
  final int coins; // rame
  final List<MonsterSkill> skills;
  final List<DropEntry> drops;
  final bool isBoss;
  final IconData icon;
  final Color color;

  const MonsterDef({
    required this.id,
    required this.name,
    required this.description,
    required this.level,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.agility,
    required this.xp,
    required this.coins,
    required this.drops,
    required this.icon,
    required this.color,
    this.skills = const [],
    this.isBoss = false,
  });
}

// ─── Piani ──────────────────────────────────────────────────────────────────

class FloorDef {
  final int number;
  final String name;
  final String biome;
  final String description;
  final List<String> monsterIds;
  final String? bossId;
  final List<DropEntry> gatherables;
  final int winsToAdvance;
  final Color color;
  final IconData icon;

  const FloorDef({
    required this.number,
    required this.name,
    required this.biome,
    required this.description,
    required this.monsterIds,
    required this.gatherables,
    required this.color,
    required this.icon,
    this.bossId,
    this.winsToAdvance = 5,
  });

  /// Livello consigliato: piano N → livello 2N-1 (piano 50 ≈ livello 99).
  int get recommendedLevel => number * 2 - 1;
  bool get hasBoss => bossId != null;
}

// ─── Oggetti e crafting ─────────────────────────────────────────────────────

enum Station { fucina, alchimia, cucina }

extension StationInfo on Station {
  String get label => switch (this) {
        Station.fucina => 'Fucina',
        Station.alchimia => 'Alchimia',
        Station.cucina => 'Cucina',
      };

  String get placeName => switch (this) {
        Station.fucina => 'Fucina di Brann',
        Station.alchimia => 'Laboratorio d\'Alchimia',
        Station.cucina => 'Cucina della Locanda',
      };

  String get placeDescription => switch (this) {
        Station.fucina =>
          'Il vecchio Brann ti lascia usare incudine e forgia. Armi, armature, scudi e amuleti.',
        Station.alchimia =>
          'Alambicchi, fumi colorati e scaffali di vetro. Pozioni, antidoti e bombe.',
        Station.cucina =>
          'La cucina della locanda del Gufo Grigio. Piatti che ti sostengono per diversi combattimenti.',
      };

  IconData get icon => switch (this) {
        Station.fucina => Icons.hardware,
        Station.alchimia => Icons.science,
        Station.cucina => Icons.soup_kitchen,
      };

  Color get color => switch (this) {
        Station.fucina => const Color(0xFFE07B39),
        Station.alchimia => const Color(0xFF5BC0A8),
        Station.cucina => const Color(0xFFD9B44A),
      };
}

enum WeaponCategory { spada, ascia, mazza, pugnale, arco, bastone, bacchetta }

extension WeaponCategoryInfo on WeaponCategory {
  String get label => switch (this) {
        WeaponCategory.spada => 'Spada',
        WeaponCategory.ascia => 'Ascia',
        WeaponCategory.mazza => 'Mazza',
        WeaponCategory.pugnale => 'Pugnale',
        WeaponCategory.arco => 'Arco',
        WeaponCategory.bastone => 'Bastone',
        WeaponCategory.bacchetta => 'Bacchetta',
      };

  /// La statistica che potenzia quest'arma.
  StatType get scalingStat => switch (this) {
        WeaponCategory.spada ||
        WeaponCategory.ascia ||
        WeaponCategory.mazza =>
          StatType.forza,
        WeaponCategory.pugnale || WeaponCategory.arco => StatType.agilita,
        WeaponCategory.bastone || WeaponCategory.bacchetta => StatType.magia,
      };

  /// Le armi a due mani non permettono lo scudo.
  bool get twoHanded =>
      this == WeaponCategory.arco || this == WeaponCategory.bastone;
}

enum ItemKind { arma, armatura, scudo, accessorio, pozione, cibo, bomba }

enum EquipSlot { arma, armatura, scudo, accessorio }

extension EquipSlotInfo on EquipSlot {
  String get label => switch (this) {
        EquipSlot.arma => 'Arma',
        EquipSlot.armatura => 'Armatura',
        EquipSlot.scudo => 'Scudo',
        EquipSlot.accessorio => 'Accessorio',
      };

  IconData get icon => switch (this) {
        EquipSlot.arma => Icons.gavel,
        EquipSlot.armatura => Icons.checkroom,
        EquipSlot.scudo => Icons.shield,
        EquipSlot.accessorio => Icons.brightness_7,
      };
}

extension ItemKindInfo on ItemKind {
  EquipSlot? get slot => switch (this) {
        ItemKind.arma => EquipSlot.arma,
        ItemKind.armatura => EquipSlot.armatura,
        ItemKind.scudo => EquipSlot.scudo,
        ItemKind.accessorio => EquipSlot.accessorio,
        _ => null,
      };

  bool get isConsumable =>
      this == ItemKind.pozione || this == ItemKind.cibo || this == ItemKind.bomba;

  /// Utilizzabile in combattimento dal menu Oggetto.
  bool get usableInCombat => this == ItemKind.pozione || this == ItemKind.bomba;

  IconData get icon => switch (this) {
        ItemKind.arma => Icons.gavel,
        ItemKind.armatura => Icons.checkroom,
        ItemKind.scudo => Icons.shield,
        ItemKind.accessorio => Icons.brightness_7,
        ItemKind.pozione => Icons.local_drink,
        ItemKind.cibo => Icons.lunch_dining,
        ItemKind.bomba => Icons.whatshot,
      };
}

/// Modello di oggetto prodotto da una ricetta.
class ItemTemplate {
  final String id;
  final String name;
  final ItemKind kind;
  final String description;
  final WeaponCategory? weaponCategory;
  final int baseAttack;
  final int baseDefense;
  final Stats statBonus;

  /// Pozioni: percentuale di Vita curata (0..1).
  final double healPercent;

  /// Pozioni speciali: rimuove veleno e bruciatura.
  final bool cleanses;

  /// Pozioni speciali: stato applicato a chi la beve.
  final StatusType? selfStatus;
  final int selfStatusTurns;

  /// Bombe: danno fisso a tutti i nemici.
  final int bombDamage;
  final StatusType? bombStatus;

  /// Cibo: bonus e durata in combattimenti.
  final Stats foodBuff;
  final int foodFights;

  /// Cibo: di che cosa è fatto (decide quanto cura).
  final FoodOrigin? foodOrigin;

  /// Oggetto unico: nome, rarità ed elementi fissi, nato da una ricetta precisa.
  final bool unique;

  final int value; // valore base in rame

  const ItemTemplate({
    required this.id,
    required this.name,
    required this.kind,
    required this.description,
    required this.value,
    this.weaponCategory,
    this.baseAttack = 0,
    this.baseDefense = 0,
    this.statBonus = Stats.zero,
    this.healPercent = 0,
    this.cleanses = false,
    this.selfStatus,
    this.selfStatusTurns = 0,
    this.bombDamage = 0,
    this.bombStatus,
    this.foodBuff = Stats.zero,
    this.foodFights = 0,
    this.foodOrigin,
    this.unique = false,
  });
}

/// Una ricetta può chiedere materiali precisi ([exact], per id) e/o
/// tipi di materiale ([requirement], per categoria) per il resto.
/// Le ricette con materiali precisi producono oggetti unici con
/// rarità ed elementi fissi.
class RecipeDef {
  final String id;
  final Station station;
  final String outputId; // ItemTemplate.id
  final Map<MaterialCategory, int> requirement;
  final Map<String, int> exact;
  final Rarity? fixedRarity;
  final List<Elemento> fixedElements;

  /// Prezzo della pergamena al negozio, in rame. Null = non in vendita.
  final int? shopPrice;

  const RecipeDef({
    required this.id,
    required this.station,
    required this.outputId,
    this.requirement = const {},
    this.exact = const {},
    this.fixedRarity,
    this.fixedElements = const [],
    this.shopPrice,
  });

  bool get isUnique => exact.isNotEmpty;

  int get totalMaterials =>
      requirement.values.fold(0, (a, b) => a + b) +
      exact.values.fold(0, (a, b) => a + b);
}

/// Di cosa è fatto un cibo: decide quanto cura.
enum FoodOrigin { animale, vegetale, misto }

extension FoodOriginInfo on FoodOrigin {
  String get label => switch (this) {
        FoodOrigin.animale => 'animale',
        FoodOrigin.vegetale => 'vegetale',
        FoodOrigin.misto => 'misto',
      };
}

// ─── Abilità ────────────────────────────────────────────────────────────────

class AbilityDef {
  final String id;
  final String name;
  final String description;
  final int level;
  final int cooldown;

  /// Moltiplicatore del danno per colpo (0 = nessun danno).
  final double power;
  final int hits;
  final bool aoe;
  final bool sureCrit;

  final StatusType? inflict;
  final int inflictTurns;
  final double inflictChance;

  final StatusType? selfStatus;
  final int selfTurns;

  /// Cura immediata, frazione della Vita massima.
  final double healPercent;

  const AbilityDef({
    required this.id,
    required this.name,
    required this.description,
    required this.level,
    required this.cooldown,
    this.power = 0,
    this.hits = 1,
    this.aoe = false,
    this.sureCrit = false,
    this.inflict,
    this.inflictTurns = 0,
    this.inflictChance = 1,
    this.selfStatus,
    this.selfTurns = 0,
    this.healPercent = 0,
  });

  bool get dealsDamage => power > 0;
  bool get affectsEnemies => dealsDamage || inflict != null;
  bool get needsTarget => affectsEnemies && !aoe;
}

// ─── Razze e classi ─────────────────────────────────────────────────────────

class RaceDef {
  final String id;
  final String name;
  final String description;
  final String perk;
  final Stats base;
  final Stats growth;
  final double xpBonus;
  final double forgeBonus;

  const RaceDef({
    required this.id,
    required this.name,
    required this.description,
    required this.perk,
    required this.base,
    required this.growth,
    this.xpBonus = 0,
    this.forgeBonus = 0,
  });
}

class ClassDef {
  final String id;
  final String name;
  final String description;
  final StatType mainStat;
  final List<WeaponCategory> weapons;
  final Stats base;
  final Stats growth;
  final List<AbilityDef> abilities;
  final String starterWeaponId;
  final String starterRecipeId;
  final IconData icon;
  final Color color;

  const ClassDef({
    required this.id,
    required this.name,
    required this.description,
    required this.mainStat,
    required this.weapons,
    required this.base,
    required this.growth,
    required this.abilities,
    required this.starterWeaponId,
    required this.starterRecipeId,
    required this.icon,
    required this.color,
  });
}
