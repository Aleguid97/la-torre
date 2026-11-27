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
          title: const Text('Zaino e scheda'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Scheda'),
              Tab(text: 'Equipaggiamento'),
              Tab(text: 'Oggetti'),
              Tab(text: 'Materiali'),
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${p.name} · ${race.name} ${cls.name} · Livello ${p.level}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(race.perk, style: const TextStyle(color: GameColors.textDim)),
        const SectionTitle('Statistiche'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (final t in StatType.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(t.label)),
                        Text('${total.get(t).round()}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        SizedBox(
                          width: 70,
                          child: Text(
                            total.get(t).round() != base.get(t).round()
                                ? '(${base.get(t).round()} base)'
                                : '',
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 12, color: GameColors.textDim),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                _kv('Attacco', attackPower(p).round().toString()),
                _kv('Probabilità di critico', '${(critChance(total.agilita) * 100).round()}%'),
                _kv(
                  'Arma',
                  weapon == null
                      ? 'Nessuna (pugni)'
                      : '${weapon.name}${wc != null && !isProficientWith(p, wc) ? ' · non è della tua classe' : ''}',
                ),
                _kv('Oggetti creati', '${p.craftSuccesses} su ${p.craftAttempts} tentativi'),
              ],
            ),
          ),
        ),
        const SectionTitle('Abilità'),
        for (final a in cls.abilities)
          Opacity(
            opacity: a.level <= p.level ? 1 : 0.45,
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: cls.color.withValues(alpha: 0.25),
                  child: Text('${a.level}',
                      style: TextStyle(color: cls.color, fontWeight: FontWeight.w700)),
                ),
                title: Text(a.name),
                subtitle: Text('${a.description} Ricarica: ${a.cooldown} turni.'),
                trailing: a.level <= p.level
                    ? const Icon(Icons.lock_open, size: 18)
                    : Text('Liv. ${a.level}'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(k, style: const TextStyle(color: GameColors.textDim))),
            Flexible(child: Text(v, textAlign: TextAlign.right)),
          ],
        ),
      );
}

// ─── Equipaggiamento ────────────────────────────────────────────────────────

class _EquipTab extends ConsumerWidget {
  final PlayerCharacter p;
  const _EquipTab({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (p.inTower)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Sei nella torre: puoi cambiare equipaggiamento solo in città.',
                style: TextStyle(color: GameColors.gold)),
          ),
        for (final slot in EquipSlot.values) ...[
          SectionTitle(slot.label),
          Builder(builder: (context) {
            final item = p.equippedIn(slot);
            if (item == null) {
              return Card(
                child: ListTile(
                  leading: Icon(slot.icon, color: GameColors.textDim),
                  title: const Text('Vuoto', style: TextStyle(color: GameColors.textDim)),
                  trailing: TextButton(
                    onPressed: p.inTower ? null : () => _pick(context, ref, slot),
                    child: const Text('Scegli'),
                  ),
                ),
              );
            }
            return Card(
              child: ItemTile(
                item: item,
                equipped: true,
                trailing: PopupMenuButton<String>(
                  enabled: !p.inTower,
                  onSelected: (v) {
                    if (v == 'change') _pick(context, ref, slot);
                    if (v == 'remove') ref.read(gameProvider.notifier).unequip(slot);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'change', child: Text('Cambia')),
                    PopupMenuItem(value: 'remove', child: Text('Togli')),
                  ],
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: GameColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            if (options.isEmpty)
              const ListTile(title: Text('Non hai oggetti per questo spazio. Creali in Fucina.')),
            for (final it in options)
              ItemTile(
                item: it,
                onTap: () {
                  Navigator.pop(ctx);
                  final err = ref.read(gameProvider.notifier).equip(it.uid);
                  if (err != null) showSnack(context, err);
                },
              ),
          ],
        ),
      ),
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
      return const Center(child: Text('Nessun oggetto.'));
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final it in items)
          ItemTile(
            item: it,
            equipped: p.isEquipped(it),
            onTap: () => _details(context, ref, it),
          ),
      ],
    );
  }

  void _details(BuildContext context, WidgetRef ref, GameItem it) {
    final ctrl = ref.read(gameProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: GameColors.surface,
      builder: (ctx) {
        void run(String? Function() action, String ok) {
          Navigator.pop(ctx);
          final err = action();
          showSnack(context, err ?? ok);
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemTile(item: it, equipped: p.isEquipped(it)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(it.template.description,
                      style: const TextStyle(color: GameColors.textDim)),
                ),
                for (final el in it.elements)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Text('${el.label}: ${el.description}',
                        style: TextStyle(color: el.color, fontSize: 13)),
                  ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  children: [
                    if (it.kind.slot != null && !p.isEquipped(it))
                      FilledButton(
                        onPressed: () => run(() => ctrl.equip(it.uid), 'Equipaggiato.'),
                        child: const Text('Equipaggia'),
                      ),
                    if (it.kind == ItemKind.cibo)
                      FilledButton(
                        onPressed: () => run(() => ctrl.eat(it.uid), 'Buon appetito!'),
                        child: const Text('Mangia'),
                      ),
                    if (it.kind == ItemKind.pozione && it.healPercent > 0 && p.inTower)
                      FilledButton(
                        onPressed: () => run(() => ctrl.drink(it.uid), 'Ti senti meglio.'),
                        child: const Text('Bevi'),
                      ),
                  ],
                ),
                if (it.kind == ItemKind.cibo)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      p.foods.any((f) => f.templateId == it.templateId)
                          ? 'Questo piatto è già attivo: mangiandolo ne rinnovi la durata.'
                          : 'Il bonus si somma a quelli degli altri piatti attivi. '
                              'Nella torre il piatto cura anche il ${(it.foodHeal * 100).round()}% della Vita.',
                      style: const TextStyle(fontSize: 12, color: GameColors.textDim),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
      return const Center(child: Text('Il magazzino è vuoto.'));
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final cat in MaterialCategory.values)
          if (byCat[cat] != null) ...[
            SectionTitle(cat.label),
            for (final e in byCat[cat]!
              ..sort((a, b) => materialById(a.key)!
                  .rarity
                  .index
                  .compareTo(materialById(b.key)!.rarity.index)))
              MaterialRow(materialId: e.key, count: e.value),
          ],
      ],
    );
  }
}
