import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/achievements.dart';
import '../data/floors.dart';
import '../data/food.dart';
import '../data/materials.dart';
import '../data/monsters.dart';
import '../data/races_classes.dart';
import '../data/recipes.dart';
import '../data/town.dart';
import '../engine/combat_engine.dart';
import '../engine/commissions_engine.dart';
import '../engine/crafting_engine.dart';
import '../engine/exploration_engine.dart';
import '../engine/loot.dart';
import '../engine/progression.dart';
import '../models/commission.dart';
import '../models/defs.dart';
import '../models/player.dart';
import '../models/rarity.dart';
import 'save_repository.dart';

class GameState {
  final List<PlayerCharacter> saves;
  final String? activeId;
  final bool loaded;
  final int version;

  /// Trofei appena sbloccati e un contatore che cambia a ogni nuovo sblocco,
  /// così l'interfaccia sa quando mostrare l'avviso.
  final List<String> unlocked;
  final int unlockSeq;

  const GameState({
    required this.saves,
    required this.activeId,
    required this.loaded,
    this.version = 0,
    this.unlocked = const [],
    this.unlockSeq = 0,
  });

  PlayerCharacter? get active {
    for (final s in saves) {
      if (s.id == activeId) return s;
    }
    return null;
  }
}

/// Esito di un evento "Esplora" dentro un piano.
sealed class FloorEvent {}

class GatherEvent extends FloorEvent {
  final Map<String, int> found;
  GatherEvent(this.found);
}

class FightEvent extends FloorEvent {
  final CombatEngine engine;
  FightEvent(this.engine);
}

/// Cosa è successo dopo uno scontro, per mostrarlo al giocatore.
class CombatSummary {
  final CombatPhase outcome;
  final int xp;
  final int coins;
  final Map<String, int> drops;
  final int levelsGained;
  final int? unlockedFloor;
  final Map<String, int> lostMaterials;
  final bool bossDefeated;

  const CombatSummary({
    required this.outcome,
    this.xp = 0,
    this.coins = 0,
    this.drops = const {},
    this.levelsGained = 0,
    this.unlockedFloor,
    this.lostMaterials = const {},
    this.bossDefeated = false,
  });
}

final gameProvider = NotifierProvider<GameController, GameState>(GameController.new);

class GameController extends Notifier<GameState> {
  final _repo = SaveRepository();
  final _rng = Random();
  Future<void> _saveQueue = Future.value();

  @override
  GameState build() {
    Future.microtask(_load);
    return const GameState(saves: [], activeId: null, loaded: false);
  }

  Future<void> _load() async {
    final data = await _repo.load();
    state = GameState(
      saves: data.saves,
      activeId: data.activeId,
      loaded: true,
      version: state.version + 1,
    );
  }

  PlayerCharacter get _p {
    final a = state.active;
    if (a == null) throw StateError('Nessun personaggio attivo');
    return a;
  }

  /// Pubblica il nuovo stato e salva su disco (in coda, uno alla volta).
  void _commit() {
    final active = state.active;
    final fresh = active == null ? const <String>[] : _checkAchievements(active);
    state = GameState(
      saves: state.saves,
      activeId: state.activeId,
      loaded: true,
      version: state.version + 1,
      unlocked: fresh.isEmpty ? state.unlocked : fresh,
      unlockSeq: fresh.isEmpty ? state.unlockSeq : state.unlockSeq + 1,
    );
    final saves = List<PlayerCharacter>.from(state.saves);
    final activeId = state.activeId;
    _saveQueue = _saveQueue.then((_) => _repo.save(saves, activeId)).catchError((_) {});
  }

  /// Sblocca i trofei raggiunti e paga le ricompense. Ritorna gli id nuovi.
  List<String> _checkAchievements(PlayerCharacter p) {
    final fresh = <String>[];
    for (final a in achievements) {
      if (p.achievements.contains(a.id) || !a.isMet(p)) continue;
      p.achievements.add(a.id);
      p.coins += a.rewardCoins;
      fresh.add(a.id);
    }
    return fresh;
  }

  // ─── Profili ────────────────────────────────────────────────────────────

  void createCharacter(String name, String raceId, String classId) {
    final cls = classById(classId);
    final p = PlayerCharacter(
      id: newUid(),
      name: name.trim().isEmpty ? 'Avventuriero' : name.trim(),
      raceId: raceId,
      classId: classId,
      createdAt: DateTime.now(),
      coins: startingCoins,
      knownRecipes: {cls.starterRecipeId, ...starterRecipeIds},
    );
    // Equipaggiamento di partenza: un'arma di classe, una tunica, tre pozioni.
    final weapon = GameItem(uid: newUid(), templateId: cls.starterWeaponId, rarity: Rarity.comune);
    final armor = GameItem(uid: newUid(), templateId: 'armatura_cuoio', rarity: Rarity.comune);
    p.addItem(weapon);
    p.addItem(armor);
    p.addItem(GameItem(
        uid: newUid(), templateId: 'pozione_cura', rarity: Rarity.comune, quantity: 3));
    p.equipped[EquipSlot.arma] = weapon.uid;
    p.equipped[EquipSlot.armatura] = armor.uid;
    p.addMaterial('erba_medica', 2);
    p.hp = maxHp(p);

    state = GameState(
      saves: [...state.saves, p],
      activeId: p.id,
      loaded: true,
      version: state.version + 1,
    );
    _commit();
  }

  void selectCharacter(String id) {
    state = GameState(saves: state.saves, activeId: id, loaded: true, version: state.version + 1);
    _commit();
  }

  void closeCharacter() {
    state = GameState(saves: state.saves, activeId: null, loaded: true, version: state.version + 1);
    _commit();
  }

  void deleteCharacter(String id) {
    final active = state.activeId == id ? null : state.activeId;
    state = GameState(
      saves: state.saves.where((s) => s.id != id).toList(),
      activeId: active,
      loaded: true,
      version: state.version + 1,
    );
    _commit();
  }

  // ─── Equipaggiamento e cibo ─────────────────────────────────────────────

  /// Ritorna un messaggio di errore, o null se tutto ok.
  String? equip(String uid) {
    final p = _p;
    final item = p.itemByUid(uid);
    final slot = item?.kind.slot;
    if (item == null || slot == null) return 'Questo oggetto non si equipaggia.';
    if (p.inTower) return 'Puoi cambiare equipaggiamento solo in città.';

    final wc = item.template.weaponCategory;
    if (slot == EquipSlot.scudo) {
      final w = p.equippedIn(EquipSlot.arma)?.template.weaponCategory;
      if (w != null && w.twoHanded) return 'Con un\'arma a due mani non puoi usare lo scudo.';
    }
    if (slot == EquipSlot.arma && wc != null && wc.twoHanded) {
      p.equipped.remove(EquipSlot.scudo);
    }
    p.equipped[slot] = uid;
    p.hp = maxHp(p);
    _commit();
    return null;
  }

  void unequip(EquipSlot slot) {
    final p = _p;
    if (p.inTower) return;
    p.equipped.remove(slot);
    p.hp = maxHp(p);
    _commit();
  }

  /// Mangia un piatto cotto: cura (se sei nella torre) e aggiunge il suo bonus.
  /// Piatti diversi si sommano; lo stesso piatto rinnova la durata.
  String? eat(String uid) {
    final p = _p;
    final item = p.itemByUid(uid);
    if (item == null || item.kind != ItemKind.cibo) return 'Non è cibo.';
    final buff = FoodBuff(
      templateId: item.templateId,
      name: item.name,
      stats: item.foodBuff,
      fightsLeft: item.foodFights,
    );
    final idx = p.foods.indexWhere((f) => f.templateId == item.templateId);
    if (idx >= 0) {
      // Tiene il bonus più forte e la durata più lunga.
      final old = p.foods[idx];
      double weight(FoodBuff f) =>
          f.stats.vita * 0.25 + f.stats.forza + f.stats.difesa + f.stats.agilita + f.stats.magia;
      final stronger = weight(buff) >= weight(old) ? buff : old;
      p.foods[idx] = stronger.withFights(max(old.fightsLeft, buff.fightsLeft));
    } else {
      p.foods.add(buff);
    }
    p.consumeOne(uid);
    p.bump('meals');
    final mx = maxHp(p);
    if (p.inTower) {
      p.hp = min(mx, p.hp + (mx * item.foodHeal).round());
    } else {
      p.hp = mx;
    }
    _commit();
    return null;
  }

  /// Mangia crudo un materiale trovato nella spedizione (carne o frutto).
  /// Cura poco, ma permette di continuare a esplorare.
  String? eatRaw(String materialId) {
    final p = _p;
    final run = p.run;
    if (run == null) return 'In città non ce n\'è bisogno: la Vita è piena.';
    final m = materialById(materialId);
    final heal = m == null ? null : rawMaterialHeal(m);
    if (m == null || heal == null) return 'Non si mangia.';
    final have = run.bag[materialId] ?? 0;
    if (have <= 0) return 'Non ne hai nello zaino.';
    final mx = maxHp(p);
    if (p.hp >= mx) return 'Sei già in piena salute.';
    if (have == 1) {
      run.bag.remove(materialId);
    } else {
      run.bag[materialId] = have - 1;
    }
    p.hp = min(mx, p.hp + max(1, (mx * heal).round()));
    p.bump('meals');
    _commit();
    return null;
  }

  /// Bere una pozione fuori dal combattimento (solo cure).
  String? drink(String uid) {
    final p = _p;
    final item = p.itemByUid(uid);
    if (item == null || item.kind != ItemKind.pozione || item.healPercent <= 0) {
      return 'Questa pozione si usa solo in combattimento.';
    }
    final mx = maxHp(p);
    if (p.hp >= mx) return 'Sei già in piena salute.';
    p.hp = min(mx, p.hp + (mx * item.healPercent).round());
    p.consumeOne(uid);
    _commit();
    return null;
  }

  // ─── Torre ──────────────────────────────────────────────────────────────

  String? enterTower(int floor) {
    final p = _p;
    if (p.isExploring) return 'Il tuo personaggio è in esplorazione.';
    if (floor > p.highestFloorUnlocked) return 'Piano non ancora sbloccato.';
    if (floorByNumber(floor) == null) return 'Questo piano non esiste ancora.';
    p.hp = maxHp(p);
    p.run = TowerRun(floor: floor);
    _commit();
    return null;
  }

  /// Torna in città: il bottino entra nel magazzino e la Vita si ricarica.
  Map<String, int> leaveTower() {
    final p = _p;
    final run = p.run;
    if (run == null) return const {};
    final bag = Map<String, int>.from(run.bag);
    bag.forEach(p.addMaterial);
    p.run = null;
    p.hp = maxHp(p);
    _commit();
    return bag;
  }

  /// Sale al piano successivo senza tornare in città (il bottino resta nello zaino).
  String? climb() {
    final p = _p;
    final run = p.run;
    if (run == null) return 'Non sei nella torre.';
    final next = run.floor + 1;
    if (floorByNumber(next) == null) return 'I piani successivi arriveranno presto.';
    if (next > p.highestFloorUnlocked) return 'Il piano ${run.floor + 1} non è ancora sbloccato.';
    p.run = TowerRun(floor: next, bag: run.bag);
    _commit();
    return null;
  }

  /// Un passo di esplorazione nel piano attuale: raccolta o scontro.
  FloorEvent exploreStep() {
    final p = _p;
    final run = p.run!;
    final floor = floorByNumber(run.floor)!;
    if (_rng.nextDouble() < 0.25) {
      final found = <String, int>{};
      rollDrops(floor.gatherables, _rng, found);
      if (found.isEmpty) {
        final g = floor.gatherables[_rng.nextInt(floor.gatherables.length)];
        found[g.materialId] = 1;
      }
      found.forEach((k, v) => run.bag[k] = (run.bag[k] ?? 0) + v);
      _commit();
      return GatherEvent(found);
    }
    final size = rollEncounterSize(_rng);
    final defs = List.generate(
      size,
      (_) => monsterById(floor.monsterIds[_rng.nextInt(floor.monsterIds.length)]),
    );
    return FightEvent(CombatEngine.start(p, defs, rng: _rng));
  }

  CombatEngine startBossFight() {
    final p = _p;
    final floor = floorByNumber(p.run!.floor)!;
    return CombatEngine.start(p, [monsterById(floor.bossId!)], rng: _rng);
  }

  bool bossAvailable(PlayerCharacter p, FloorDef floor) =>
      floor.hasBoss && (p.floorWins[floor.number] ?? 0) >= floor.winsToAdvance;

  /// Applica il risultato di uno scontro concluso.
  CombatSummary finishCombat(CombatEngine engine) {
    final p = _p;
    final run = p.run;

    // Oggetti consumati durante lo scontro.
    engine.usedItems.forEach((uid, qty) {
      for (var i = 0; i < qty; i++) {
        p.consumeOne(uid);
      }
    });

    // Il cibo dura un certo numero di combattimenti.
    p.foods = [
      for (final f in p.foods)
        if (f.fightsLeft > 1) f.withFights(f.fightsLeft - 1),
    ];

    switch (engine.phase) {
      case CombatPhase.victory:
        final r = engine.rewards!;
        final race = raceById(p.raceId);
        final xp = (r.xp * (1 + race.xpBonus)).round();
        p.hp = max(1, engine.hero.hp);
        final levels = gainXp(p, xp);
        p.coins += r.coins;
        if (run != null) {
          r.drops.forEach((k, v) => run.bag[k] = (run.bag[k] ?? 0) + v);
        } else {
          r.drops.forEach(p.addMaterial);
        }
        for (final e in engine.enemies) {
          final id = e.monster!.id;
          p.killCounts[id] = (p.killCounts[id] ?? 0) + 1;
        }
        p.bump('kills', engine.enemies.length);
        p.bump('victories');

        int? unlocked;
        var bossDown = false;
        if (run != null) {
          final floor = floorByNumber(run.floor)!;
          if (engine.isBoss) {
            bossDown = true;
            p.bossesDefeated.add(floor.number);
            if (p.highestFloorUnlocked <= floor.number) {
              p.highestFloorUnlocked = floor.number + 1;
              unlocked = floor.number + 1;
            }
          } else {
            final wins = (p.floorWins[floor.number] ?? 0) + 1;
            p.floorWins[floor.number] = wins;
            if (!floor.hasBoss &&
                wins >= floor.winsToAdvance &&
                p.highestFloorUnlocked <= floor.number) {
              p.highestFloorUnlocked = floor.number + 1;
              unlocked = floor.number + 1;
            }
          }
        }
        _commit();
        return CombatSummary(
          outcome: CombatPhase.victory,
          xp: xp,
          coins: r.coins,
          drops: r.drops,
          levelsGained: levels,
          unlockedFloor: unlocked,
          bossDefeated: bossDown,
        );

      case CombatPhase.defeat:
        // Si perde metà (per eccesso) del bottino della spedizione. L'equipaggiamento resta.
        final lost = <String, int>{};
        if (run != null) {
          run.bag.forEach((k, v) {
            final l = (v + 1) ~/ 2;
            lost[k] = l;
            final keep = v - l;
            if (keep > 0) p.addMaterial(k, keep);
          });
        }
        p.run = null;
        p.hp = maxHp(p);
        p.bump('defeats');
        _commit();
        return CombatSummary(outcome: CombatPhase.defeat, lostMaterials: lost);

      case CombatPhase.fled:
        p.hp = max(1, engine.hero.hp);
        _commit();
        return const CombatSummary(outcome: CombatPhase.fled);

      case CombatPhase.playerTurn:
        return const CombatSummary(outcome: CombatPhase.playerTurn);
    }
  }

  // ─── Crafting ───────────────────────────────────────────────────────────

  CraftOutcome craft(Station station, Map<String, int> chosen) {
    final p = _p;
    if (p.isExploring) {
      return const CraftOutcome(
          success: false, message: 'Il tuo personaggio è in esplorazione.');
    }
    if (p.inTower) {
      return const CraftOutcome(
          success: false, message: 'Torna in città per usare le postazioni.');
    }
    final out = attemptCraft(p, station, chosen, _rng);
    final item = out.item;
    if (item != null) {
      if (out.newRecipe) p.bump('discoveries');
      if (item.rarity == Rarity.epico) p.bump('crafts_epic');
      if (item.rarity == Rarity.leggendario) p.bump('crafts_legendary');
      if (item.template.unique) p.bump('crafts_unique');
    }
    _commit();
    return out;
  }

  // ─── Negozio ────────────────────────────────────────────────────────────

  String? buyMaterial(String id, int qty) {
    final p = _p;
    final price = shopMaterials[id];
    if (price == null) return 'Non in vendita.';
    final cost = price * qty;
    if (p.coins < cost) return 'Monete insufficienti.';
    p.coins -= cost;
    p.addMaterial(id, qty);
    _commit();
    return null;
  }

  String? buyRecipe(String recipeId) {
    final p = _p;
    final r = recipesById[recipeId];
    final price = r?.shopPrice;
    if (r == null || price == null) return 'Non in vendita.';
    if (p.knownRecipes.contains(recipeId)) return 'La conosci già.';
    if (p.coins < price) return 'Monete insufficienti.';
    p.coins -= price;
    p.knownRecipes.add(recipeId);
    _commit();
    return null;
  }

  String? sellMaterial(String id, int qty) {
    final p = _p;
    final m = materialById(id);
    if (m == null) return 'Materiale sconosciuto.';
    if (!p.removeMaterial(id, qty)) return 'Non ne hai abbastanza.';
    p.coins += max(1, (m.value * shopSellRatio).round()) * qty;
    _commit();
    return null;
  }

  String? sellItem(String uid) {
    final p = _p;
    final item = p.itemByUid(uid);
    if (item == null) return 'Oggetto non trovato.';
    if (p.isEquipped(item)) return 'Togli prima l\'oggetto di dosso.';
    p.coins += max(1, (item.unitValue * shopSellRatio).round());
    if (item.stackable) {
      p.consumeOne(uid);
    } else {
      p.removeItem(uid);
    }
    _commit();
    return null;
  }

  // ─── Commissioni ────────────────────────────────────────────────────────

  void refreshDaily() {
    final p = state.active;
    if (p == null) return;
    final before = p.dailyDate;
    ensureDailyCommissions(p, DateTime.now());
    if (before != p.dailyDate) _commit();
  }

  String? acceptCommission(Commission c) {
    final p = _p;
    if (p.acceptedCommissions.containsKey(c.id)) return 'Già accettata.';
    final active = p.acceptedCommissions.keys
        .where((id) => !p.completedCommissions.contains(id))
        .length;
    if (active >= maxActiveCommissions) {
      return 'Puoi avere al massimo $maxActiveCommissions commissioni attive.';
    }
    p.acceptedCommissions[c.id] =
        c.type == CommissionType.caccia ? (p.killCounts[c.targetId] ?? 0) : 0;
    _commit();
    return null;
  }

  void abandonCommission(String id) {
    final p = _p;
    p.acceptedCommissions.remove(id);
    _commit();
  }

  String? completeCommission(Commission c) {
    final p = _p;
    if (!canComplete(p, c)) return 'Non ancora completata.';
    if (c.type == CommissionType.consegna) {
      p.removeMaterial(c.targetId, c.amount);
    }
    p.coins += c.rewardCoins;
    c.rewardMaterials.forEach(p.addMaterial);
    final recipe = c.rewardRecipeId;
    if (recipe != null) p.knownRecipes.add(recipe);
    p.completedCommissions.add(c.id);
    p.acceptedCommissions.remove(c.id);
    p.bump('commissions');
    _commit();
    return null;
  }

  // ─── Esplorazione automatica ────────────────────────────────────────────

  String? startExploration(int floor, int minutes) {
    final p = _p;
    if (p.isExploring) return 'C\'è già un\'esplorazione in corso.';
    if (p.inTower) return 'Torna prima in città.';
    if (floor > p.highestFloorUnlocked || floorByNumber(floor) == null) {
      return 'Piano non disponibile.';
    }
    p.exploration = Exploration(floor: floor, startedAt: DateTime.now(), minutes: minutes);
    _commit();
    return null;
  }

  void cancelExploration() {
    final p = _p;
    p.exploration = null;
    _commit();
  }

  ({ExplorationReport report, int levels})? collectExploration() {
    final p = _p;
    final e = p.exploration;
    if (e == null || !e.isDone(DateTime.now())) return null;
    final report = resolveExploration(p, e, _rng);
    report.materials.forEach(p.addMaterial);
    p.coins += report.coins;
    final xp = (report.xp * (1 + raceById(p.raceId).xpBonus)).round();
    final levels = gainXp(p, xp);
    p.exploration = null;
    p.hp = maxHp(p);
    p.bump('explorations');
    _commit();
    return (report: report, levels: levels);
  }

  // ─── Modalità Dio ───────────────────────────────────────────────────────

  void godToggle(bool on) {
    _p.godMode = on;
    _commit();
  }

  void godAddAllMaterials(int qty) {
    final p = _p;
    for (final m in materials) {
      p.addMaterial(m.id, qty);
    }
    _commit();
  }

  void godAddMaterial(String id, int qty) {
    _p.addMaterial(id, qty);
    _commit();
  }

  void godAddCoins(int copper) {
    _p.coins += copper;
    _commit();
  }

  void godSetLevel(int level) {
    final p = _p;
    p.level = level.clamp(1, maxLevel);
    p.xp = 0;
    p.hp = maxHp(p);
    _commit();
  }

  void godUnlockFloors() {
    final p = _p;
    p.highestFloorUnlocked = floors.length;
    for (final f in floors) {
      p.floorWins[f.number] = max(p.floorWins[f.number] ?? 0, f.winsToAdvance);
    }
    _commit();
  }

  void godLearnAllRecipes() {
    _p.knownRecipes.addAll(recipes.map((r) => r.id));
    _commit();
  }

  void godHeal() {
    final p = _p;
    p.hp = maxHp(p);
    _commit();
  }

  void godFinishExploration() {
    final p = _p;
    final e = p.exploration;
    if (e == null) return;
    p.exploration = Exploration(
      floor: e.floor,
      startedAt: DateTime.now().subtract(Duration(minutes: e.minutes + 1)),
      minutes: e.minutes,
    );
    _commit();
  }

  void rename(String name) {
    final p = _p;
    if (name.trim().isEmpty) return;
    p.name = name.trim();
    _commit();
  }
}
