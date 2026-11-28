import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/items.dart';
import '../../data/materials.dart';
import '../../data/recipes.dart';
import '../../data/town.dart';
import '../../models/defs.dart';
import '../../models/player.dart';
import '../../models/rarity.dart';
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
          title: const Text('EMPORIO DI TESSA'),
          bottom: const TabBar(tabs: [
            Tab(text: 'MATERIALI'),
            Tab(text: 'RICETTE'),
            Tab(text: 'VENDI'),
          ]),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: PixelPanel(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    PixelIcon('emporio', scale: 3),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('"Solo roba di base, eh. Il resto te lo vai a prendere lassù."',
                          style: Px.body(18, color: Px.peach)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Text('BORSA ', style: Px.title(7, color: Px.mist)),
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
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
      children: [
        for (final e in shopMaterials.entries)
          MaterialRow(
            materialId: e.key,
            count: p.materialCount(e.key),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatCoins(e.value), style: Px.body(16, color: Px.gold)),
                    Text('hai ${p.materialCount(e.key)}', style: Px.body(15, color: Px.mist)),
                  ],
                ),
                const SizedBox(width: 6),
                for (final qty in const [1, 5])
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: PixelButton(
                      '+$qty',
                      expand: false,
                      height: 34,
                      style: PixelButtonStyle.secondary,
                      onPressed: p.coins >= e.value * qty
                          ? () {
                              final err = ref.read(gameProvider.notifier).buyMaterial(e.key, qty);
                              if (err != null) showSnack(context, err);
                            }
                          : null,
                    ),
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
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
      children: [
        for (final r in forSale)
          PixelPanel(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                IconSlot(iconForItem(templateById(r.outputId)),
                    border: r.fixedRarity?.color ?? Px.slate, size: 42),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(templateById(r.outputId).name.toUpperCase(), style: Px.title(7, color: Px.white)),
                      Text(
                        p.knownRecipes.contains(r.id)
                            ? describeRecipe(r)
                            : '${r.station.label} · pergamena sigillata',
                        style: Px.body(17, color: Px.silver),
                      ),
                    ],
                  ),
                ),
                p.knownRecipes.contains(r.id)
                    ? PixelIcon('spunta', scale: 2)
                    : PixelButton(
                        formatCoins(r.shopPrice!),
                        expand: false,
                        height: 34,
                        style: PixelButtonStyle.gold,
                        onPressed: p.coins >= r.shopPrice!
                            ? () {
                                final err = ref.read(gameProvider.notifier).buyRecipe(r.id);
                                showSnack(context, err ?? 'Hai imparato: ${templateById(r.outputId).name}.');
                              }
                            : null,
                      ),
              ],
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
    final mats = p.materials.entries.where((e) => e.value > 0 && materialById(e.key) != null).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final items = p.items.where((i) => !p.isEquipped(i)).toList();
    if (mats.isEmpty && items.isEmpty) {
      return Center(child: Text('Non hai niente da vendere.', style: Px.body(20, color: Px.mist)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
      children: [
        if (mats.isNotEmpty) const PixelHeading('Materiali'),
        for (final e in mats)
          MaterialRow(
            materialId: e.key,
            count: e.value,
            trailing: PixelButton(
              formatCoins(max(1, (materialById(e.key)!.value * shopSellRatio).round())),
              expand: false,
              height: 34,
              style: PixelButtonStyle.secondary,
              onPressed: () {
                final err = ref.read(gameProvider.notifier).sellMaterial(e.key, 1);
                if (err != null) showSnack(context, err);
              },
            ),
          ),
        if (items.isNotEmpty) const PixelHeading('Oggetti'),
        for (final it in items)
          ItemTile(
            item: it,
            trailing: PixelButton(
              formatCoins(max(1, (it.unitValue * shopSellRatio).round())),
              expand: false,
              height: 34,
              style: PixelButtonStyle.secondary,
              onPressed: () {
                final err = ref.read(gameProvider.notifier).sellItem(it.uid);
                if (err != null) showSnack(context, err);
              },
            ),
          ),
      ],
    );
  }
}
