import 'dart:math';

import '../data/food.dart';
import '../data/items.dart';
import 'commission.dart';
import 'defs.dart';
import 'rarity.dart';
import 'stats.dart';

final _rng = Random();

String newUid() =>
    '${DateTime.now().microsecondsSinceEpoch}_${_rng.nextInt(1 << 30)}';

// ─── Oggetto posseduto ──────────────────────────────────────────────────────

class GameItem {
  final String uid;
  final String templateId;
  final Rarity rarity;
  final List<Elemento> elements;
  final int quantity;

  const GameItem({
    required this.uid,
    required this.templateId,
    required this.rarity,
    this.elements = const [],
    this.quantity = 1,
  });

  ItemTemplate get template => templateById(templateId);
  ItemKind get kind => template.kind;
  String get name => template.name;
  bool get stackable => template.kind.isConsumable;

  /// Stessa specie di oggetto impilabile (stesso modello e rarità).
  bool sameStackAs(GameItem o) =>
      stackable && o.templateId == templateId && o.rarity == rarity;

  int get attack =>
      kind == ItemKind.arma ? template.baseAttack + rarity.bonus : 0;

  int get defense => (kind == ItemKind.armatura || kind == ItemKind.scudo)
      ? template.baseDefense + rarity.bonus
      : 0;

  Stats get bonusStats => kind == ItemKind.accessorio
      ? template.statBonus * (1 + 0.5 * rarity.index)
      : template.statBonus;

  double get healPercent => template.healPercent > 0
      ? template.healPercent + 0.05 * rarity.index
      : 0;

  int get bombDamage => (template.bombDamage * (1 + 0.4 * rarity.index)).round();

  Stats get foodBuff => template.foodBuff * (1 + 0.25 * rarity.index);

  /// Cura data dal piatto cotto (frazione della Vita massima).
  double get foodHeal {
    final origin = template.foodOrigin;
    if (kind != ItemKind.cibo || origin == null) return 0;
    return foodHealPercent(cooked: true, origin: origin, rarity: rarity);
  }
  int get foodFights => template.foodFights + rarity.index;

  int get unitValue => (template.value * rarity.valueMultiplier).round();

  /// Riga descrittiva con i numeri che contano per questo oggetto.
  String get summary {
    final parts = <String>[];
    switch (kind) {
      case ItemKind.arma:
        parts.add('Attacco $attack');
        final wc = template.weaponCategory;
        if (wc != null) parts.add('${wc.label} · ${wc.scalingStat.label}');
      case ItemKind.armatura:
      case ItemKind.scudo:
        parts.add('Difesa $defense');
      case ItemKind.accessorio:
        break;
      case ItemKind.pozione:
        if (healPercent > 0) parts.add('Cura ${(healPercent * 100).round()}%');
        if (template.cleanses) parts.add('Rimuove veleno e fiamme');
        if (template.selfStatus != null) parts.add(template.description);
      case ItemKind.bomba:
        parts.add('$bombDamage danni a tutti');
      case ItemKind.cibo:
        if (foodHeal > 0) parts.add('Cura ${(foodHeal * 100).round()}%');
        parts.add('${foodBuff.describe()} per $foodFights combattimenti');
    }
    final extra = bonusStats.describe();
    if (extra.isNotEmpty && kind != ItemKind.cibo) parts.add(extra);
    return parts.join(' · ');
  }

  GameItem copyWith({int? quantity}) => GameItem(
        uid: uid,
        templateId: templateId,
        rarity: rarity,
        elements: elements,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'templateId': templateId,
        'rarity': rarity.name,
        'elements': elements.map((e) => e.name).toList(),
        'quantity': quantity,
      };

  factory GameItem.fromJson(Map<String, dynamic> j) => GameItem(
        uid: j['uid'] as String,
        templateId: j['templateId'] as String,
        rarity: Rarity.values.byName(j['rarity'] as String),
        elements: (j['elements'] as List<dynamic>? ?? [])
            .map((e) => Elemento.values.byName(e as String))
            .toList(),
        quantity: j['quantity'] as int? ?? 1,
      );
}

// ─── Bonus del cibo ─────────────────────────────────────────────────────────

class FoodBuff {
  final String templateId;
  final String name;
  final Stats stats;
  final int fightsLeft;

  const FoodBuff({
    required this.templateId,
    required this.name,
    required this.stats,
    required this.fightsLeft,
  });

  FoodBuff withFights(int n) =>
      FoodBuff(templateId: templateId, name: name, stats: stats, fightsLeft: n);

  Map<String, dynamic> toJson() => {
        'templateId': templateId,
        'name': name,
        'stats': stats.toJson(),
        'fightsLeft': fightsLeft,
      };

  factory FoodBuff.fromJson(Map<String, dynamic> j) => FoodBuff(
        templateId: j['templateId'] as String? ?? j['name'] as String,
        name: j['name'] as String,
        stats: Stats.fromJson(j['stats'] as Map<String, dynamic>),
        fightsLeft: j['fightsLeft'] as int,
      );
}

// ─── Esplorazione automatica ────────────────────────────────────────────────

class Exploration {
  final int floor;
  final DateTime startedAt;
  final int minutes;

  const Exploration({
    required this.floor,
    required this.startedAt,
    required this.minutes,
  });

  DateTime get endsAt => startedAt.add(Duration(minutes: minutes));
  bool isDone(DateTime now) => !now.isBefore(endsAt);
  Duration remaining(DateTime now) {
    final r = endsAt.difference(now);
    return r.isNegative ? Duration.zero : r;
  }

  Map<String, dynamic> toJson() => {
        'floor': floor,
        'startedAt': startedAt.toIso8601String(),
        'minutes': minutes,
      };

  factory Exploration.fromJson(Map<String, dynamic> j) => Exploration(
        floor: j['floor'] as int,
        startedAt: DateTime.parse(j['startedAt'] as String),
        minutes: j['minutes'] as int,
      );
}

// ─── Spedizione nella torre ─────────────────────────────────────────────────

class TowerRun {
  final int floor;
  final Map<String, int> bag;

  TowerRun({required this.floor, Map<String, int>? bag}) : bag = bag ?? {};

  int get bagCount => bag.values.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {'floor': floor, 'bag': bag};

  factory TowerRun.fromJson(Map<String, dynamic> j) => TowerRun(
        floor: j['floor'] as int,
        bag: (j['bag'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, v as int)),
      );
}

// ─── Personaggio ────────────────────────────────────────────────────────────

/// Lo stato completo di un salvataggio. È mutabile: lo modifica solo
/// il GameController, che poi pubblica un nuovo stato.
class PlayerCharacter {
  final String id;
  String name;
  final String raceId;
  final String classId;
  final DateTime createdAt;

  int level;
  int xp;
  int coins; // rame
  int hp;

  Map<String, int> materials;
  List<GameItem> items;
  Map<EquipSlot, String> equipped; // slot → uid
  Set<String> knownRecipes;

  int highestFloorUnlocked;
  Map<int, int> floorWins;
  Set<int> bossesDefeated;
  Map<String, int> killCounts;

  /// Piatti attivi: piatti diversi si sommano, lo stesso piatto rinnova la durata.
  List<FoodBuff> foods;
  Exploration? exploration;
  TowerRun? run;

  List<Commission> dailyCommissions;
  String dailyDate;
  Map<String, int> acceptedCommissions; // id → uccisioni del bersaglio al momento dell'accettazione
  Set<String> completedCommissions;

  int craftAttempts;
  int craftSuccesses;

  /// Modalità Dio: l'eroe non può morire e può vincere subito gli scontri.
  bool godMode;

  /// Contatori per i trofei (uccisioni, piatti mangiati, spedizioni...).
  Map<String, int> counters;
  Set<String> achievements;

  PlayerCharacter({
    required this.id,
    required this.name,
    required this.raceId,
    required this.classId,
    required this.createdAt,
    this.level = 1,
    this.xp = 0,
    this.coins = 0,
    this.hp = 1,
    Map<String, int>? materials,
    List<GameItem>? items,
    Map<EquipSlot, String>? equipped,
    Set<String>? knownRecipes,
    this.highestFloorUnlocked = 1,
    Map<int, int>? floorWins,
    Set<int>? bossesDefeated,
    Map<String, int>? killCounts,
    List<FoodBuff>? foods,
    this.exploration,
    this.run,
    List<Commission>? dailyCommissions,
    this.dailyDate = '',
    Map<String, int>? acceptedCommissions,
    Set<String>? completedCommissions,
    this.craftAttempts = 0,
    this.craftSuccesses = 0,
    this.godMode = false,
    Map<String, int>? counters,
    Set<String>? achievements,
  })  : materials = materials ?? {},
        foods = foods ?? [],
        counters = counters ?? {},
        achievements = achievements ?? {},
        items = items ?? [],
        equipped = equipped ?? {},
        knownRecipes = knownRecipes ?? {},
        floorWins = floorWins ?? {},
        bossesDefeated = bossesDefeated ?? {},
        killCounts = killCounts ?? {},
        dailyCommissions = dailyCommissions ?? [],
        acceptedCommissions = acceptedCommissions ?? {},
        completedCommissions = completedCommissions ?? {};

  bool get inTower => run != null;
  bool get isExploring => exploration != null;
  bool get isBusy => isExploring;

  GameItem? itemByUid(String uid) {
    for (final i in items) {
      if (i.uid == uid) return i;
    }
    return null;
  }

  GameItem? equippedIn(EquipSlot slot) {
    final uid = equipped[slot];
    return uid == null ? null : itemByUid(uid);
  }

  bool isEquipped(GameItem item) => equipped.values.contains(item.uid);

  int materialCount(String id) => materials[id] ?? 0;

  int counter(String key) => counters[key] ?? 0;
  void bump(String key, [int by = 1]) => counters[key] = counter(key) + by;

  void addMaterial(String id, int qty) {
    if (qty <= 0) return;
    materials[id] = (materials[id] ?? 0) + qty;
  }

  /// Toglie [qty] unità; ritorna false se non bastano (e non toglie nulla).
  bool removeMaterial(String id, int qty) {
    final have = materials[id] ?? 0;
    if (have < qty) return false;
    if (have == qty) {
      materials.remove(id);
    } else {
      materials[id] = have - qty;
    }
    return true;
  }

  /// Aggiunge un oggetto, impilandolo se è un consumabile già posseduto.
  void addItem(GameItem item) {
    if (item.stackable) {
      final idx = items.indexWhere((i) => i.sameStackAs(item));
      if (idx >= 0) {
        items[idx] = items[idx].copyWith(quantity: items[idx].quantity + item.quantity);
        return;
      }
    }
    items.add(item);
  }

  /// Consuma un'unità di un oggetto impilabile.
  void consumeOne(String uid) {
    final idx = items.indexWhere((i) => i.uid == uid);
    if (idx < 0) return;
    final it = items[idx];
    if (it.quantity > 1) {
      items[idx] = it.copyWith(quantity: it.quantity - 1);
    } else {
      items.removeAt(idx);
    }
  }

  void removeItem(String uid) {
    items.removeWhere((i) => i.uid == uid);
    equipped.removeWhere((_, v) => v == uid);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'raceId': raceId,
        'classId': classId,
        'createdAt': createdAt.toIso8601String(),
        'level': level,
        'xp': xp,
        'coins': coins,
        'hp': hp,
        'materials': materials,
        'items': items.map((i) => i.toJson()).toList(),
        'equipped': equipped.map((k, v) => MapEntry(k.name, v)),
        'knownRecipes': knownRecipes.toList(),
        'highestFloorUnlocked': highestFloorUnlocked,
        'floorWins': floorWins.map((k, v) => MapEntry('$k', v)),
        'bossesDefeated': bossesDefeated.toList(),
        'killCounts': killCounts,
        'foods': foods.map((f) => f.toJson()).toList(),
        'exploration': exploration?.toJson(),
        'run': run?.toJson(),
        'dailyCommissions': dailyCommissions.map((c) => c.toJson()).toList(),
        'dailyDate': dailyDate,
        'acceptedCommissions': acceptedCommissions,
        'completedCommissions': completedCommissions.toList(),
        'craftAttempts': craftAttempts,
        'craftSuccesses': craftSuccesses,
        'godMode': godMode,
        'counters': counters,
        'achievements': achievements.toList(),
      };

  factory PlayerCharacter.fromJson(Map<String, dynamic> j) {
    Map<String, int> intMap(dynamic m) => (m as Map<String, dynamic>? ?? {})
        .map((k, v) => MapEntry(k, v as int));

    return PlayerCharacter(
      id: j['id'] as String,
      name: j['name'] as String,
      raceId: j['raceId'] as String,
      classId: j['classId'] as String,
      createdAt: DateTime.parse(j['createdAt'] as String),
      level: j['level'] as int? ?? 1,
      xp: j['xp'] as int? ?? 0,
      coins: j['coins'] as int? ?? 0,
      hp: j['hp'] as int? ?? 1,
      materials: intMap(j['materials']),
      items: (j['items'] as List<dynamic>? ?? [])
          .map((e) => GameItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      equipped: (j['equipped'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(EquipSlot.values.byName(k), v as String)),
      knownRecipes:
          (j['knownRecipes'] as List<dynamic>? ?? []).cast<String>().toSet(),
      highestFloorUnlocked: j['highestFloorUnlocked'] as int? ?? 1,
      floorWins: (j['floorWins'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(int.parse(k), v as int)),
      bossesDefeated:
          (j['bossesDefeated'] as List<dynamic>? ?? []).cast<int>().toSet(),
      killCounts: intMap(j['killCounts']),
      foods: [
        for (final f in j['foods'] as List<dynamic>? ?? [])
          FoodBuff.fromJson(f as Map<String, dynamic>),
        // Salvataggi della prima versione: un solo piatto attivo.
        if (j['food'] != null) FoodBuff.fromJson(j['food'] as Map<String, dynamic>),
      ],
      exploration: j['exploration'] == null
          ? null
          : Exploration.fromJson(j['exploration'] as Map<String, dynamic>),
      run: j['run'] == null
          ? null
          : TowerRun.fromJson(j['run'] as Map<String, dynamic>),
      dailyCommissions: (j['dailyCommissions'] as List<dynamic>? ?? [])
          .map((e) => Commission.fromJson(e as Map<String, dynamic>))
          .toList(),
      dailyDate: j['dailyDate'] as String? ?? '',
      acceptedCommissions: intMap(j['acceptedCommissions']),
      completedCommissions: (j['completedCommissions'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet(),
      craftAttempts: j['craftAttempts'] as int? ?? 0,
      craftSuccesses: j['craftSuccesses'] as int? ?? 0,
      godMode: j['godMode'] as bool? ?? false,
      counters: intMap(j['counters']),
      achievements:
          (j['achievements'] as List<dynamic>? ?? []).cast<String>().toSet(),
    );
  }
}
