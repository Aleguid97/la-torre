import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/materials.dart';
import '../../data/races_classes.dart';
import '../../engine/progression.dart';
import '../../models/defs.dart';
import '../../models/player.dart';
import '../../models/rarity.dart';
import '../../models/stats.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ZAINO'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'SCHEDA'),
              Tab(text: 'EQUIPAGGIAMENTO'),
              Tab(text: 'OGGETTI'),
              Tab(text: 'MATERIALI'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SheetTab(p: p),
            _EquipTab(p: p),
            _ItemsTab(p: p),
            _MaterialsTab(p: p),
          ],
        ),
      ),
    );
  }
}

// ─── Scheda ─────────────────────────────────────────────────────────────────

class _SheetTab extends StatelessWidget {
  final PlayerCharacter p;
  const _SheetTab({required this.p});

  @override
  Widget build(BuildContext context) {
    final cls = classById(p.classId);
    final race = raceById(p.raceId);
    final base = baseStats(p);
    final total = totalStats(p);
    final weapon = p.equippedIn(EquipSlot.arma);
    final wc = weapon?.template.weaponCategory;
    final top = [total.forza, total.difesa, total.agilita, total.magia]
        .reduce((a, b) => a > b ? a : b)
        .round();

    Widget kv(String k, String v, [Color color = Px.parch]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(k, style: Px.body(19, color: Px.mist))),
              Flexible(child: Text(v, textAlign: TextAlign.right, style: Px.body(19, color: color))),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
      children: [
        PixelPanel(
          child: Row(
            children: [
              HeroPortrait(classId: p.classId, raceId: p.raceId, size: 80),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name.toUpperCase(), style: Px.title(10, color: Px.white)),
                    Text('${race.name} ${cls.name} · Liv ${p.level}', style: Px.body(19, color: Px.silver)),
                    Text(race.perk, style: Px.body(17, color: Px.gold)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PixelHeading('Statistiche'),
        PixelPanel(
          child: Column(
            children: [
              for (final t in StatType.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(width: 48, child: Text(t.short, style: Px.title(7, color: Px.silver))),
                      Expanded(
                        child: PixelBar(
                          value: total.get(t).round(),
                          max: t == StatType.vita ? total.vita.round() : top,
                          color: t == StatType.vita ? Px.red : Px.gold,
                          segments: 10,
                          height: 6,
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text('${total.get(t).round()}', textAlign: TextAlign.right, style: Px.body(20)),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          total.get(t).round() != base.get(t).round()
                              ? '+${total.get(t).round() - base.get(t).round()}'
                              : '',
                          textAlign: TextAlign.right,
                          style: Px.body(17, color: Px.green),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              kv('Attacco', attackPower(p).round().toString(), Px.gold),
              kv('Critico', '${(critChance(total.agilita) * 100).round()}%'),
              kv(
                'Arma',
                weapon == null
                    ? 'Pugni'
                    : '${weapon.name}${wc != null && !isProficientWith(p, wc) ? ' (non della tua classe)' : ''}',
              ),
              kv('Oggetti creati', '${p.craftSuccesses} su ${p.craftAttempts}'),
            ],
          ),
        ),
        const PixelHeading('Abilità'),
        for (final a in cls.abilities)
          Opacity(
            opacity: a.level <= p.level ? 1 : 0.4,
            child: PixelPanel(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.all(5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 40,
                    child: Column(
                      children: [
                        Text('${a.level}', style: Px.title(10, color: Px.gold)),
                        Text('LIV', style: Px.title(5, color: Px.mist)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name.toUpperCase(), style: Px.title(7, color: Px.white)),
                        const SizedBox(height: 2),
                        Text('${a.description} Ricarica ${a.cooldown} turni.',
                            style: Px.body(17, color: Px.silver)),
                      ],
                    ),
                  ),
                  if (a.level > p.level) PixelIcon('lucchetto', scale: 1.5),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Equipaggiamento ────────────────────────────────────────────────────────

class _EquipTab extends ConsumerWidget {
  final PlayerCharacter p;
  const _EquipTab({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
      children: [
        if (p.inTower)
          Text('Sei nella torre: puoi cambiare equipaggiamento solo in città.',
              style: Px.body(19, color: Px.gold)),
        for (final slot in EquipSlot.values) ...[
          PixelHeading(slot.label),
          Builder(builder: (context) {
            final item = p.equippedIn(slot);
            return PixelPanel(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(4),
              onTap: p.inTower ? null : () => _pick(context, ref, slot),
              child: item == null
                  ? Row(
                      children: [
                        IconSlot(iconForSlot(slot), size: 46),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Vuoto · tocca per scegliere', style: Px.body(19, color: Px.mist))),
                      ],
                    )
                  : ItemTile(
                      item: item,
                      equipped: true,
                      trailing: p.inTower
                          ? null
                          : GestureDetector(
                              onTap: () => ref.read(gameProvider.notifier).unequip(slot),
                              child: PixelIcon('croce', scale: 2),
                            ),
                    ),
            );
          }),
        ],
      ],
    );
  }

  void _pick(BuildContext context, WidgetRef ref, EquipSlot slot) {
    final options = p.items.where((i) => i.kind.slot == slot && !p.isEquipped(i)).toList()
      ..sort((a, b) => b.rarity.index.compareTo(a.rarity.index));
    showPixelSheet(
      context,
      title: slot.label,
      children: [
        if (options.isEmpty) Text('Non hai oggetti per questo spazio. Creali in Fucina.', style: Px.body(19)),
        for (final it in options)
          ItemTile(
            item: it,
            onTap: () {
              Navigator.pop(context);
              final err = ref.read(gameProvider.notifier).equip(it.uid);
              if (err != null) showSnack(context, err);
            },
          ),
      ],
    );
  }
}

// ─── Oggetti ────────────────────────────────────────────────────────────────

class _ItemsTab extends ConsumerWidget {
  final PlayerCharacter p;
  const _ItemsTab({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [...p.items]..sort((a, b) {
        final k = a.kind.index.compareTo(b.kind.index);
        return k != 0 ? k : b.rarity.index.compareTo(a.rarity.index);
      });
    if (items.isEmpty) {
      return Center(child: Text('Nessun oggetto.', style: Px.body(20, color: Px.mist)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
      children: [
        for (final it in items)
          ItemTile(item: it, equipped: p.isEquipped(it), onTap: () => _details(context, ref, it)),
      ],
    );
  }

  void _details(BuildContext context, WidgetRef ref, GameItem it) {
    final ctrl = ref.read(gameProvider.notifier);
    void run(String? Function() action, String ok) {
      Navigator.pop(context);
      final err = action();
      showSnack(context, err ?? ok);
    }

    showPixelSheet(
      context,
      title: it.name,
      children: [
        ItemTile(item: it, equipped: p.isEquipped(it)),
        Text(it.template.description, style: Px.body(19, color: Px.silver)),
        for (final el in it.elements)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${el.label}: ${el.description}', style: Px.body(18, color: el.color)),
          ),
        if (it.kind == ItemKind.cibo)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              p.foods.any((f) => f.templateId == it.templateId)
                  ? 'Questo piatto è già attivo: mangiandolo ne rinnovi la durata.'
                  : 'Il bonus si somma a quelli degli altri piatti. '
                      'Nella torre il piatto cura anche il ${(it.foodHeal * 100).round()}% della Vita.',
              style: Px.body(17, color: Px.mist),
            ),
          ),
        const SizedBox(height: 12),
        if (it.kind.slot != null && !p.isEquipped(it))
          PixelButton('Equipaggia', icon: iconForItem(it.template), onPressed: () => run(() => ctrl.equip(it.uid), 'Equipaggiato.')),
        if (it.kind == ItemKind.cibo)
          PixelButton('Mangia', icon: 'cibo', onPressed: () => run(() => ctrl.eat(it.uid), 'Buon appetito!')),
        if (it.kind == ItemKind.pozione && it.healPercent > 0 && p.inTower)
          PixelButton('Bevi', icon: 'pozione', onPressed: () => run(() => ctrl.drink(it.uid), 'Ti senti meglio.')),
      ],
    );
  }
}

// ─── Materiali ──────────────────────────────────────────────────────────────

class _MaterialsTab extends StatelessWidget {
  final PlayerCharacter p;
  const _MaterialsTab({required this.p});

  @override
  Widget build(BuildContext context) {
    final byCat = <MaterialCategory, List<MapEntry<String, int>>>{};
    for (final e in p.materials.entries) {
      final m = materialById(e.key);
      if (m == null || e.value <= 0) continue;
      byCat.putIfAbsent(m.category, () => []).add(e);
    }
    if (byCat.isEmpty) {
      return Center(child: Text('Il magazzino è vuoto.', style: Px.body(20, color: Px.mist)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
      children: [
        for (final cat in MaterialCategory.values)
          if (byCat[cat] != null) ...[
            PixelHeading(cat.label),
            for (final e in byCat[cat]!
              ..sort((a, b) =>
                  materialById(a.key)!.rarity.index.compareTo(materialById(b.key)!.rarity.index)))
              MaterialRow(materialId: e.key, count: e.value),
          ],
      ],
    );
  }
}
