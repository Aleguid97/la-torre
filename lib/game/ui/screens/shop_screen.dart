import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/items.dart';
import '../../data/materials.dart';
import '../../data/recipes.dart';
import '../../data/town.dart';
import '../../models/defs.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Emporio di Tessa'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Materiali'),
            Tab(text: 'Ricette'),
            Tab(text: 'Vendi'),
          ]),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  const Text('Le tue monete: '),
                  CoinsText(p.coins),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _BuyMaterials(p: p),
                  _BuyRecipes(p: p),
                  _Sell(p: p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuyMaterials extends ConsumerWidget {
  final PlayerCharacter p;
  const _BuyMaterials({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            '"Solo roba di base, eh. Il resto te lo vai a prendere lassù."',
            style: TextStyle(fontStyle: FontStyle.italic, color: GameColors.textDim),
          ),
        ),
        for (final e in shopMaterials.entries)
          MaterialRow(
            materialId: e.key,
            count: p.materialCount(e.key),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(formatCoins(e.value), style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                for (final qty in const [1, 5])
                  TextButton(
                    onPressed: p.coins >= e.value * qty
                        ? () {
                            final err =
                                ref.read(gameProvider.notifier).buyMaterial(e.key, qty);
                            if (err != null) showSnack(context, err);
                          }
                        : null,
                    child: Text('+$qty'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BuyRecipes extends ConsumerWidget {
  final PlayerCharacter p;
  const _BuyRecipes({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forSale = recipes.where((r) => r.shopPrice != null).toList()
      ..sort((a, b) => a.station.index.compareTo(b.station.index));
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final r in forSale)
          ListTile(
            leading: Icon(r.station.icon, color: r.station.color),
            title: Text('${templateById(r.outputId).name} · ${r.station.label}'),
            subtitle: Text(
              p.knownRecipes.contains(r.id) ? r.describeRequirement() : 'Pergamena sigillata',
            ),
            trailing: p.knownRecipes.contains(r.id)
                ? const Text('Conosciuta', style: TextStyle(color: GameColors.textDim))
                : FilledButton(
                    onPressed: p.coins >= r.shopPrice!
                        ? () {
                            final err = ref.read(gameProvider.notifier).buyRecipe(r.id);
                            showSnack(context,
                                err ?? 'Hai imparato: ${templateById(r.outputId).name}.');
                          }
                        : null,
                    child: Text(formatCoins(r.shopPrice!)),
                  ),
          ),
      ],
    );
  }
}

class _Sell extends ConsumerWidget {
  final PlayerCharacter p;
  const _Sell({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mats = p.materials.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final items = p.items.where((i) => !p.isEquipped(i)).toList();
    if (mats.isEmpty && items.isEmpty) {
      return const Center(child: Text('Non hai niente da vendere.'));
    }
    return ListView(
      children: [
        if (mats.isNotEmpty) const SectionTitle('Materiali'),
        for (final e in mats)
          if (materialById(e.key) != null)
            MaterialRow(
              materialId: e.key,
              count: e.value,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('x${e.value}  '),
                  TextButton(
                    onPressed: () {
                      final err = ref.read(gameProvider.notifier).sellMaterial(e.key, 1);
                      if (err != null) showSnack(context, err);
                    },
                    child: Text(formatCoins(
                        max(1, (materialById(e.key)!.value * shopSellRatio).round()))),
                  ),
                ],
              ),
            ),
        if (items.isNotEmpty) const SectionTitle('Oggetti'),
        for (final it in items)
          ItemTile(
            item: it,
            trailing: TextButton(
              onPressed: () {
                final err = ref.read(gameProvider.notifier).sellItem(it.uid);
                if (err != null) showSnack(context, err);
              },
              child: Text(formatCoins(max(1, (it.unitValue * shopSellRatio).round()))),
            ),
          ),
      ],
    );
  }
}
