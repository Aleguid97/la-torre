import 'dart:math';

import '../models/defs.dart';
import '../models/player.dart';
import '../models/rarity.dart';
import 'loot.dart';
import 'progression.dart';

// Combattimento a turni: il personaggio contro 1–3 nemici.
// L'ordine dei turni si decide a ogni round in base all'Agilità.

class StatusEffect {
  final StatusType type;
  int turns;
  double value;

  StatusEffect(this.type, this.turns, [this.value = 0]);
}

class Combatant {
  final String name;
  final bool isPlayer;
  final MonsterDef? monster;
  int hp;
  final int maxHp;
  final double baseAttack;
  final double baseDefense;
  final double agility;
  final List<Elemento> elements;
  final List<StatusEffect> statuses = [];

  Combatant({
    required this.name,
    required this.isPlayer,
    required this.hp,
    required this.maxHp,
    required this.baseAttack,
    required this.baseDefense,
    required this.agility,
    this.monster,
    this.elements = const [],
  });

  bool get alive => hp > 0;

  bool has(StatusType t) => statuses.any((s) => s.type == t);

  StatusEffect? status(StatusType t) {
    for (final s in statuses) {
      if (s.type == t) return s;
    }
    return null;
  }

  double get attack => baseAttack * (has(StatusType.forzaSu) ? 1.3 : 1);

  double get defense =>
      baseDefense *
      (has(StatusType.difesaGiu) ? 0.7 : 1) *
      (has(StatusType.difesaSu) ? 1.5 : 1);

  /// Aggiunge uno stato; se c'è già, prende la durata e il valore maggiori.
  void addStatus(StatusType type, int turns, [double value = 0]) {
    final existing = status(type);
    if (existing != null) {
      existing.turns = max(existing.turns, turns);
      existing.value = max(existing.value, value);
    } else {
      statuses.add(StatusEffect(type, turns, value));
    }
  }

  void removeStatus(StatusType type) => statuses.removeWhere((s) => s.type == type);

  int heal(int amount) {
    final before = hp;
    hp = min(maxHp, hp + max(0, amount));
    return hp - before;
  }
}

enum CombatPhase { playerTurn, victory, defeat, fled }

enum LogKind { info, playerHit, enemyHit, heal, status, miss, reward }

class LogLine {
  final String text;
  final LogKind kind;
  const LogLine(this.text, this.kind);
}

class CombatRewards {
  final int xp;
  final int coins;
  final Map<String, int> drops;
  const CombatRewards({required this.xp, required this.coins, required this.drops});
}

class CombatEngine {
  final PlayerCharacter player;
  final Combatant hero;
  final List<Combatant> enemies;
  final bool isBoss;
  final Random rng;
  final double heroMagia;

  final List<LogLine> log = [];
  final Map<String, int> cooldowns = {};

  /// Oggetti consumati durante lo scontro (uid → quantità), da togliere dall'inventario.
  final Map<String, int> usedItems = {};

  CombatPhase phase = CombatPhase.playerTurn;

  /// Modalità Dio: la Vita dell'eroe non scende sotto 1.
  bool get immortal => player.godMode;
  CombatRewards? rewards;
  int round = 0;

  List<Combatant> _order = [];
  int _turnIndex = 0;

  CombatEngine._(this.player, this.hero, this.enemies, this.isBoss, this.rng,
      this.heroMagia);

  factory CombatEngine.start(
    PlayerCharacter player,
    List<MonsterDef> defs, {
    Random? rng,
  }) {
    final weapon = player.equippedIn(EquipSlot.arma);
    final stats = totalStats(player);
    final hero = Combatant(
      name: player.name,
      isPlayer: true,
      hp: min(max(player.hp, 1), maxHp(player)),
      maxHp: maxHp(player),
      baseAttack: attackPower(player),
      baseDefense: stats.difesa,
      agility: stats.agilita,
      elements: weapon?.elements ?? const [],
    );

    // Nomi distinti se ci sono più nemici uguali: "Lupo grigio A", "Lupo grigio B".
    final counts = <String, int>{};
    for (final d in defs) {
      counts[d.id] = (counts[d.id] ?? 0) + 1;
    }
    final seen = <String, int>{};
    final enemies = <Combatant>[];
    for (final d in defs) {
      var name = d.name;
      if ((counts[d.id] ?? 0) > 1) {
        final n = seen[d.id] ?? 0;
        seen[d.id] = n + 1;
        name = '$name ${String.fromCharCode(65 + n)}';
      }
      enemies.add(Combatant(
        name: name,
        isPlayer: false,
        monster: d,
        hp: d.hp,
        maxHp: d.hp,
        baseAttack: d.attack,
        baseDefense: d.defense,
        agility: d.agility,
      ));
    }

    final engine = CombatEngine._(
      player,
      hero,
      enemies,
      defs.any((d) => d.isBoss),
      rng ?? Random(),
      stats.magia,
    );
    final names = enemies.map((e) => e.name).join(', ');
    engine._log('Compaiono: $names!', LogKind.info);
    engine._startRound();
    engine._advance();
    return engine;
  }

  List<Combatant> get aliveEnemies => enemies.where((e) => e.alive).toList();
  bool get isOver => phase != CombatPhase.playerTurn;
  bool get canFlee => !isBoss;

  int cooldownOf(AbilityDef a) => cooldowns[a.id] ?? 0;
  bool canUse(AbilityDef a) =>
      phase == CombatPhase.playerTurn && cooldownOf(a) <= 0 && a.level <= player.level;

  // ─── Azioni del giocatore ───────────────────────────────────────────────

  void attack(int targetIndex) {
    if (phase != CombatPhase.playerTurn) return;
    final target = _validTarget(targetIndex);
    if (target == null) return;
    final dmg = _hit(hero, target, 1.0);
    if (dmg > 0) _weaponProcs(target, dmg);
    _finishPlayerTurn();
  }

  void useAbility(AbilityDef a, int? targetIndex) {
    if (!canUse(a)) return;
    _log('${hero.name} usa ${a.name}!', LogKind.info);
    cooldowns[a.id] = a.cooldown + 1;

    if (a.healPercent > 0) {
      final healed = hero.heal((hero.maxHp * a.healPercent).round());
      _log('${hero.name} recupera $healed Vita.', LogKind.heal);
    }
    final self = a.selfStatus;
    if (self != null) {
      final value = switch (self) {
        StatusType.scudoArcano => max(10.0, heroMagia * 2),
        StatusType.rigenerazione => hero.maxHp * 0.10,
        _ => 0.0,
      };
      hero.addStatus(self, a.selfTurns, value);
      _log('${hero.name}: ${self.label}.', LogKind.status);
    }

    if (a.affectsEnemies) {
      final List<Combatant> targets;
      if (a.aoe) {
        targets = aliveEnemies;
      } else {
        final t = _validTarget(targetIndex ?? -1);
        targets = t == null ? <Combatant>[] : [t];
      }
      for (final t in targets) {
        var landed = !a.dealsDamage;
        if (a.dealsDamage) {
          for (var h = 0; h < a.hits && t.alive; h++) {
            final dmg = _hit(hero, t, a.power, sureCrit: a.sureCrit);
            if (dmg > 0) {
              landed = true;
              _weaponProcs(t, dmg);
            }
          }
        }
        final inflict = a.inflict;
        if (inflict != null && landed && t.alive && rng.nextDouble() < a.inflictChance) {
          _inflict(t, inflict, a.inflictTurns, hero.attack);
        }
      }
    }
    _finishPlayerTurn();
  }

  void useItem(GameItem item, {int? targetIndex}) {
    if (phase != CombatPhase.playerTurn) return;
    final owned = player.itemByUid(item.uid);
    final already = usedItems[item.uid] ?? 0;
    if (owned == null || owned.quantity - already <= 0) return;
    usedItems[item.uid] = already + 1;

    _log('${hero.name} usa ${item.name}.', LogKind.info);
    if (item.kind == ItemKind.pozione) {
      if (item.healPercent > 0) {
        final healed = hero.heal((hero.maxHp * item.healPercent).round());
        _log('${hero.name} recupera $healed Vita.', LogKind.heal);
      }
      if (item.template.cleanses) {
        hero.removeStatus(StatusType.veleno);
        hero.removeStatus(StatusType.bruciatura);
        _log('Veleno e fiamme svaniscono.', LogKind.status);
      }
      final st = item.template.selfStatus;
      if (st != null) {
        hero.addStatus(st, item.template.selfStatusTurns);
        _log('${hero.name}: ${st.label}.', LogKind.status);
      }
    } else if (item.kind == ItemKind.bomba) {
      final dmg = item.bombDamage;
      for (final e in aliveEnemies) {
        e.hp = max(0, e.hp - dmg);
        _log('L\'esplosione colpisce ${e.name}: $dmg danni.', LogKind.playerHit);
        final st = item.template.bombStatus;
        if (st != null && e.alive) _inflict(e, st, 3, dmg * 1.0);
        if (!e.alive) _log('${e.name} è sconfitto.', LogKind.info);
      }
    }
    _finishPlayerTurn();
  }

  /// Quante unità di [item] restano utilizzabili in questo scontro.
  int remainingQuantity(GameItem item) =>
      item.quantity - (usedItems[item.uid] ?? 0);

  /// Modalità Dio: tutti i nemici cadono e lo scontro finisce con la vittoria.
  void godWin() {
    if (phase != CombatPhase.playerTurn) return;
    for (final e in enemies) {
      e.hp = 0;
    }
    _log('Un fulmine divino spazza via i nemici!', LogKind.info);
    _checkEnd();
  }

  void flee() {
    if (phase != CombatPhase.playerTurn || !canFlee) return;
    final alive = aliveEnemies;
    final avgAgi = alive.isEmpty
        ? 0.0
        : alive.map((e) => e.agility).reduce((a, b) => a + b) / alive.length;
    final chance =
        (0.5 + (hero.agility - avgAgi) * 0.02).clamp(0.2, 0.9).toDouble();
    if (rng.nextDouble() < chance) {
      _log('${hero.name} riesce a fuggire!', LogKind.info);
      phase = CombatPhase.fled;
      return;
    }
    _log('La fuga fallisce!', LogKind.miss);
    _finishPlayerTurn();
  }

  // ─── Ciclo dei turni ────────────────────────────────────────────────────

  void _finishPlayerTurn() {
    _endTurn(hero);
    _turnIndex++;
    _advance();
  }

  void _startRound() {
    round++;
    final all = [hero, ...enemies.where((e) => e.alive)];
    final keyed = {for (final c in all) c: c.agility + rng.nextDouble() * 3};
    all.sort((a, b) => keyed[b]!.compareTo(keyed[a]!));
    _order = all;
    _turnIndex = 0;
  }

  void _advance() {
    var guard = 0;
    while (guard++ < 200) {
      if (_checkEnd()) return;
      if (_turnIndex >= _order.length) {
        _startRound();
        continue;
      }
      final c = _order[_turnIndex];
      if (!c.alive) {
        _turnIndex++;
        continue;
      }

      _startTurn(c);
      if (_checkEnd()) return;
      if (!c.alive) {
        _turnIndex++;
        continue;
      }

      if (c.has(StatusType.stordito)) {
        c.removeStatus(StatusType.stordito);
        _log('${c.name} è stordito e salta il turno.', LogKind.status);
        _endTurn(c);
        _turnIndex++;
        continue;
      }

      if (c.isPlayer) {
        phase = CombatPhase.playerTurn;
        return; // si aspetta la scelta del giocatore
      }

      _enemyAct(c);
      _endTurn(c);
      _turnIndex++;
    }
  }

  void _startTurn(Combatant c) {
    if (c.isPlayer) {
      cooldowns.updateAll((_, v) => max(0, v - 1));
    }
    for (final type in [StatusType.veleno, StatusType.bruciatura]) {
      final s = c.status(type);
      if (s != null) {
        final dmg = max(1, s.value.round());
        c.hp = max(0, c.hp - dmg);
        final what = type == StatusType.veleno ? 'il veleno' : 'le fiamme';
        _log('${c.name} subisce $dmg danni per $what.',
            c.isPlayer ? LogKind.enemyHit : LogKind.playerHit);
        if (!c.alive) {
          _log('${c.name} è sconfitto.', LogKind.info);
          return;
        }
      }
    }
    final regen = c.status(StatusType.rigenerazione);
    if (regen != null) {
      final healed = c.heal(regen.value.round());
      if (healed > 0) _log('${c.name} rigenera $healed Vita.', LogKind.heal);
    }
  }

  void _endTurn(Combatant c) {
    for (final s in c.statuses) {
      if (s.type != StatusType.stordito) s.turns--;
    }
    c.statuses.removeWhere((s) =>
        s.turns <= 0 || (s.type == StatusType.scudoArcano && s.value <= 0));
  }

  bool _checkEnd() {
    if (phase == CombatPhase.fled ||
        phase == CombatPhase.victory ||
        phase == CombatPhase.defeat) {
      return true;
    }
    if (immortal && hero.hp <= 0) hero.hp = 1;
    if (!hero.alive) {
      phase = CombatPhase.defeat;
      _log('${hero.name} cade a terra...', LogKind.enemyHit);
      return true;
    }
    if (enemies.every((e) => !e.alive)) {
      phase = CombatPhase.victory;
      _computeRewards();
      return true;
    }
    return false;
  }

  void _computeRewards() {
    var xp = 0;
    var coins = 0;
    final drops = <String, int>{};
    for (final e in enemies) {
      final d = e.monster!;
      xp += d.xp;
      coins += rollCoins(d.coins, rng);
      rollDrops(d.drops, rng, drops);
    }
    rewards = CombatRewards(xp: xp, coins: coins, drops: drops);
    _log('Vittoria!', LogKind.reward);
  }

  // ─── Danni ──────────────────────────────────────────────────────────────

  Combatant? _validTarget(int index) {
    if (index >= 0 && index < enemies.length && enemies[index].alive) {
      return enemies[index];
    }
    final alive = aliveEnemies;
    return alive.isEmpty ? null : alive.first;
  }

  /// Un colpo di [att] su [def]. Ritorna il danno inflitto (0 = mancato).
  int _hit(Combatant att, Combatant def, double mult, {bool sureCrit = false}) {
    var chance = hitChance(att.agility, def.agility);
    if (def.has(StatusType.schivata)) chance -= 0.45;
    if (att.has(StatusType.precisioneGiu)) chance -= 0.3;
    chance = chance.clamp(0.05, 0.98).toDouble();
    if (rng.nextDouble() > chance) {
      _log('${att.name} manca ${def.name}.', LogKind.miss);
      return 0;
    }

    final crit = sureCrit || rng.nextDouble() < critChance(att.agility);
    final raw = att.attack * mult * (0.9 + rng.nextDouble() * 0.2) * (crit ? 1.5 : 1);
    var dmg = mitigate(raw, def.defense);
    if (def.has(StatusType.riduzioneDanno)) dmg = max(1, (dmg * 0.5).round());

    final shield = def.status(StatusType.scudoArcano);
    if (shield != null && shield.value > 0) {
      final absorbed = min(shield.value.round(), dmg);
      shield.value -= absorbed;
      dmg -= absorbed;
      _log('Lo scudo arcano assorbe $absorbed danni.', LogKind.status);
      if (shield.value <= 0) def.removeStatus(StatusType.scudoArcano);
    }

    def.hp = max(0, def.hp - dmg);
    final critText = crit ? ' Critico!' : '';
    _log('${att.name} colpisce ${def.name}: $dmg danni.$critText',
        att.isPlayer ? LogKind.playerHit : LogKind.enemyHit);
    if (!def.alive) _log('${def.name} è sconfitto.', LogKind.info);
    return max(dmg, 1);
  }

  void _inflict(Combatant t, StatusType type, int turns, double sourceAttack) {
    final value = switch (type) {
      StatusType.veleno || StatusType.bruciatura => max(1.0, sourceAttack * 0.15),
      _ => 0.0,
    };
    t.addStatus(type, turns, value);
    _log('${t.name}: ${type.label}.', LogKind.status);
  }

  void _weaponProcs(Combatant target, int dmg) {
    for (final el in hero.elements) {
      switch (el) {
        case Elemento.fuoco:
          if (target.alive && rng.nextDouble() < 0.25) {
            _inflict(target, StatusType.bruciatura, 3, hero.attack);
          }
        case Elemento.gelo:
          if (target.alive && rng.nextDouble() < 0.15) {
            _inflict(target, StatusType.stordito, 1, hero.attack);
          }
        case Elemento.veleno:
          if (target.alive && rng.nextDouble() < 0.30) {
            _inflict(target, StatusType.veleno, 3, hero.attack);
          }
        case Elemento.fulmine:
          if (target.alive && rng.nextDouble() < 0.25) {
            final extra = mitigate(hero.attack * 0.5, target.defense);
            target.hp = max(0, target.hp - extra);
            _log('Un fulmine scarica altri $extra danni su ${target.name}!',
                LogKind.playerHit);
            if (!target.alive) _log('${target.name} è sconfitto.', LogKind.info);
          }
        case Elemento.vampiro:
          final healed = hero.heal(max(1, (dmg * 0.15).round()));
          if (healed > 0) _log('${hero.name} assorbe $healed Vita.', LogKind.heal);
      }
    }
  }

  // ─── Nemici ─────────────────────────────────────────────────────────────

  void _enemyAct(Combatant e) {
    final def = e.monster!;
    MonsterSkill? skill;
    final shuffled = [...def.skills]..shuffle(rng);
    for (final s in shuffled) {
      if (s.kind == MonsterSkillKind.cura && e.hp > e.maxHp * 0.6) continue;
      if (s.kind == MonsterSkillKind.difesa && e.has(StatusType.difesaSu)) continue;
      if (rng.nextDouble() < s.chance) {
        skill = s;
        break;
      }
    }

    if (skill == null) {
      _hit(e, hero, 1.0);
      return;
    }

    _log('${e.name} usa ${skill.name}!', LogKind.info);
    switch (skill.kind) {
      case MonsterSkillKind.colpoForte:
        _hit(e, hero, skill.power);
      case MonsterSkillKind.multiplo:
        for (var i = 0; i < 2 && hero.alive; i++) {
          _hit(e, hero, skill.power);
        }
      case MonsterSkillKind.veleno:
        if (_hit(e, hero, 1.0) > 0 && hero.alive) {
          _inflict(hero, StatusType.veleno, 3, e.attack);
        }
      case MonsterSkillKind.brucia:
        if (_hit(e, hero, skill.power) > 0 && hero.alive) {
          _inflict(hero, StatusType.bruciatura, 3, e.attack);
        }
      case MonsterSkillKind.stordente:
        if (_hit(e, hero, 1.0) > 0 && hero.alive && rng.nextDouble() < 0.6) {
          _inflict(hero, StatusType.stordito, 1, e.attack);
        }
      case MonsterSkillKind.risucchio:
        final dmg = _hit(e, hero, 1.0);
        if (dmg > 0) {
          final healed = e.heal((dmg / 2).round());
          if (healed > 0) _log('${e.name} recupera $healed Vita.', LogKind.heal);
        }
      case MonsterSkillKind.cura:
        final healed = e.heal((e.maxHp * skill.power).round());
        _log('${e.name} recupera $healed Vita.', LogKind.heal);
      case MonsterSkillKind.difesa:
        e.addStatus(StatusType.difesaSu, 2);
        _log('${e.name}: ${StatusType.difesaSu.label}.', LogKind.status);
      case MonsterSkillKind.accecante:
        if (_hit(e, hero, skill.power) > 0 && hero.alive) {
          _inflict(hero, StatusType.precisioneGiu, 2, e.attack);
        }
    }
  }

  void _log(String text, LogKind kind) => log.add(LogLine(text, kind));
}
