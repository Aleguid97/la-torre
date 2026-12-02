import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/items.dart';
import '../../data/materials.dart';
import '../../data/monsters.dart';
import '../../data/recipes.dart';
import '../../data/town.dart';
import '../../engine/commissions_engine.dart';
import '../../models/commission.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';

class CommissionsScreen extends ConsumerStatefulWidget {
  const CommissionsScreen({super.key});

  @override
  ConsumerState<CommissionsScreen> createState() => _CommissionsScreenState();
}

class _CommissionsScreenState extends ConsumerState<CommissionsScreen> {
  @override
  void initState() {
    super.initState();
    // Le giornaliere si rigenerano al primo ingresso del giorno.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(gameProvider.notifier).refreshDaily();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    final all = availableCommissions(p);
    final accepted = all
        .where((c) => p.acceptedCommissions.containsKey(c.id))
        .toList();
    final daily = all
        .where((c) => c.isDaily && !p.acceptedCommissions.containsKey(c.id))
        .toList();
    final fixed = all
        .where((c) => !c.isDaily && !p.acceptedCommissions.containsKey(c.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('COMMISSIONI')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          Row(
            children: [
              PixelIcon('commissioni', scale: 4),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Attive: ${accepted.length}/$maxActiveCommissions. '
                  'Le uccisioni contano da quando accetti.',
                  style: Px.body(19, color: Px.mist),
                ),
              ),
            ],
          ),
          if (accepted.isNotEmpty) const PixelHeading('In corso'),
          for (final c in accepted) _CommissionCard(c: c, p: p),
          const PixelHeading('Di oggi'),
          if (daily.isEmpty)
            Text(
              'Hai già preso tutte le commissioni di oggi.',
              style: Px.body(18, color: Px.mist),
            ),
          for (final c in daily) _CommissionCard(c: c, p: p),
          const PixelHeading('Richieste degli abitanti'),
          if (fixed.isEmpty)
            Text(
              'Nessuna richiesta per ora. Sali di piano per sbloccarne altre.',
              style: Px.body(18, color: Px.mist),
            ),
          for (final c in fixed) _CommissionCard(c: c, p: p),
        ],
      ),
    );
  }
}

class _CommissionCard extends ConsumerWidget {
  final Commission c;
  final PlayerCharacter p;
  const _CommissionCard({required this.c, required this.p});

  String get _icon => switch (c.type) {
    CommissionType.caccia => 'spada',
    CommissionType.boss => 'teschio',
    CommissionType.consegna =>
      materialById(c.targetId) != null
          ? iconForCategory(materialById(c.targetId)!.category)
          : 'zaino',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(gameProvider.notifier);
    final accepted = p.acceptedCommissions.containsKey(c.id);
    final done = p.completedCommissions.contains(c.id);
    final progress = accepted ? commissionProgress(p, c) : 0;
    final ready = canComplete(p, c);
    final monster = c.type == CommissionType.caccia
        ? monstersById[c.targetId]
        : null;
    final recipeId = c.rewardRecipeId;

    return Opacity(
      opacity: done ? 0.45 : 1,
      child: PixelPanel(
        border: ready ? Px.gold : Px.steel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                monster != null
                    ? Container(
                        decoration: BoxDecoration(
                          color: Px.ink,
                          border: Border.all(color: Px.slate, width: 3),
                        ),
                        child: MonsterSprite(monster.id, size: 48),
                      )
                    : IconSlot(_icon, size: 54),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PixelTag(
                        c.type.label,
                        c.type == CommissionType.boss ? Px.red : Px.gold,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c.title.toUpperCase(),
                        style: Px.title(7, color: Px.white),
                      ),
                      const SizedBox(height: 3),
                      Text(c.description, style: Px.body(17, color: Px.mist)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Obiettivo: ${commissionTargetName(c)} x${c.amount}',
              style: Px.body(18),
            ),
            const SizedBox(height: 6),

            // Ricompensa: monete con il colore giusto, poi materiali, poi ricetta.
            Row(
              children: [
                Text('PREMIO ', style: Px.title(6, color: Px.mist)),
                CoinsText(c.rewardCoins, fontSize: 18),
              ],
            ),
            if (c.rewardMaterials.isNotEmpty) ...[
              const SizedBox(height: 4),
              MaterialsSummary(c.rewardMaterials),
            ],
            if (recipeId != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  PixelIcon('commissioni', scale: 1.5),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Ricetta: ${templateById(recipeById(recipeId).outputId).name}',
                      style: Px.body(18, color: Px.silver),
                    ),
                  ),
                ],
              ),
            ],

            if (accepted) ...[
              const SizedBox(height: 6),
              PixelBar(
                value: progress,
                max: c.amount,
                color: ready ? Px.green : Px.blue,
                segments: c.amount.clamp(1, 12),
                height: 6,
                label: 'Avanzamento $progress/${c.amount}',
              ),
            ],
            const SizedBox(height: 8),
            if (done)
              Text(
                'COMPLETATA',
                textAlign: TextAlign.right,
                style: Px.title(7, color: Px.green),
              )
            else if (!accepted)
              PixelButton(
                'Accetta',
                onPressed: () {
                  final err = ctrl.acceptCommission(c);
                  if (err != null) showSnack(context, err);
                },
              )
            else
              Row(
                children: [
                  Expanded(
                    child: PixelButton(
                      'Lascia',
                      style: PixelButtonStyle.secondary,
                      onPressed: () => ctrl.abandonCommission(c.id),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PixelButton(
                      c.type == CommissionType.consegna
                          ? 'Consegna'
                          : 'Riscuoti',
                      style: PixelButtonStyle.gold,
                      onPressed: ready
                          ? () {
                              final err = ctrl.completeCommission(c);
                              showSnack(
                                context,
                                err ?? 'Commissione completata!',
                              );
                            }
                          : null,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
