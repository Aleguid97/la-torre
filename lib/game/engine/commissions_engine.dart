import 'dart:math';

import '../data/floors.dart';
import '../data/materials.dart';
import '../data/monsters.dart';
import '../data/town.dart';
import '../models/commission.dart';
import '../models/player.dart';
import '../models/rarity.dart';

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Genera le 3 commissioni del giorno se la data è cambiata.
void ensureDailyCommissions(PlayerCharacter p, DateTime now) {
  final key = dateKey(now);
  if (p.dailyDate == key && p.dailyCommissions.isNotEmpty) return;

  // Le giornaliere del giorno prima scadono, anche se accettate.
  for (final old in p.dailyCommissions) {
    p.acceptedCommissions.remove(old.id);
    p.completedCommissions.remove(old.id);
  }

  final rng = Random(key.hashCode ^ p.id.hashCode);
  final unlocked = floors.where((f) => f.number <= p.highestFloorUnlocked).toList();
  final list = <Commission>[];
  for (var i = 0; i < 3; i++) {
    final floor = unlocked[rng.nextInt(unlocked.length)];
    final id = 'd_${key}_$i';
    if (rng.nextBool()) {
      final mId = floor.monsterIds[rng.nextInt(floor.monsterIds.length)];
      final m = monsterById(mId);
      final amount = 3 + rng.nextInt(4);
      list.add(Commission(
        id: id,
        title: 'Caccia: ${m.name}',
        description: 'Sconfiggi ${m.name} sul piano ${floor.number}.',
        type: CommissionType.caccia,
        targetId: mId,
        amount: amount,
        rewardCoins: m.coins * amount * 2 + 10,
        minFloor: floor.number,
        isDaily: true,
      ));
    } else {
      final pool = <String>{
        for (final mId in floor.monsterIds)
          for (final d in monsterById(mId).drops) d.materialId,
        for (final g in floor.gatherables) g.materialId,
      }.where((id) {
        final r = materialById(id)?.rarity;
        return r != null && r.index <= Rarity.nonComune.index;
      }).toList();
      final matId = pool[rng.nextInt(pool.length)];
      final mat = materialById(matId)!;
      final amount = 3 + rng.nextInt(4);
      list.add(Commission(
        id: id,
        title: 'Consegna: ${mat.name}',
        description: 'Porta ${mat.name} all\'ufficio. Si trova sul piano ${floor.number}.',
        type: CommissionType.consegna,
        targetId: matId,
        amount: amount,
        rewardCoins: mat.value * amount * 2 + 10,
        minFloor: floor.number,
        isDaily: true,
      ));
    }
  }
  p.dailyCommissions = list;
  p.dailyDate = key;
}

/// Commissioni visibili: le giornaliere e le fisse dei piani sbloccati non ancora completate.
List<Commission> availableCommissions(PlayerCharacter p) => [
      ...p.dailyCommissions,
      ...fixedCommissions.where((c) =>
          c.minFloor <= p.highestFloorUnlocked &&
          !p.completedCommissions.contains(c.id)),
    ];

Commission? commissionById(PlayerCharacter p, String id) {
  for (final c in availableCommissions(p)) {
    if (c.id == id) return c;
  }
  return null;
}

/// Avanzamento attuale di una commissione accettata.
int commissionProgress(PlayerCharacter p, Commission c) {
  switch (c.type) {
    case CommissionType.caccia:
      final start = p.acceptedCommissions[c.id] ?? 0;
      return min(c.amount, (p.killCounts[c.targetId] ?? 0) - start);
    case CommissionType.consegna:
      return min(c.amount, p.materialCount(c.targetId));
    case CommissionType.boss:
      return p.bossesDefeated.contains(int.parse(c.targetId)) ? 1 : 0;
  }
}

bool canComplete(PlayerCharacter p, Commission c) =>
    p.acceptedCommissions.containsKey(c.id) &&
    !p.completedCommissions.contains(c.id) &&
    commissionProgress(p, c) >= c.amount;

String commissionTargetName(Commission c) => switch (c.type) {
      CommissionType.caccia => monstersById[c.targetId]?.name ?? c.targetId,
      CommissionType.consegna => materialById(c.targetId)?.name ?? c.targetId,
      CommissionType.boss => 'Boss del piano ${c.targetId}',
    };
