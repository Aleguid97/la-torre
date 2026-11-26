import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/items.dart';
import '../../data/materials.dart';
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
    final accepted = all.where((c) => p.acceptedCommissions.containsKey(c.id)).toList();
    final daily = all
        .where((c) => c.isDaily && !p.acceptedCommissions.containsKey(c.id))
        .toList();
    final fixed = all
        .where((c) => !c.isDaily && !p.acceptedCommissions.containsKey(c.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ufficio Commissioni')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Commissioni attive: ${accepted.length}/$maxActiveCommissions. '
            'Le uccisioni contano da quando accetti.',
            style: const TextStyle(color: GameColors.textDim),
          ),
          if (accepted.isNotEmpty) const SectionTitle('In corso'),
          for (final c in accepted) _CommissionCard(c: c, p: p),
          const SectionTitle('Di oggi'),
          if (daily.isEmpty)
            const Text('Hai già preso tutte le commissioni di oggi.',
                style: TextStyle(color: GameColors.textDim)),
          for (final c in daily) _CommissionCard(c: c, p: p),
          const SectionTitle('Richieste degli abitanti'),
          if (fixed.isEmpty)
            const Text('Nessuna richiesta per ora. Sali di piano per sbloccarne altre.',
                style: TextStyle(color: GameColors.textDim)),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(gameProvider.notifier);
    final accepted = p.acceptedCommissions.containsKey(c.id);
    final done = p.completedCommissions.contains(c.id);
    final progress = accepted ? commissionProgress(p, c) : 0;
    final ready = canComplete(p, c);

    final rewards = <String>[
      formatCoins(c.rewardCoins),
      for (final e in c.rewardMaterials.entries)
        '${materialById(e.key)?.name ?? e.key} x${e.value}',
      if (c.rewardRecipeId != null)
        'Ricetta: ${templateById(recipeById(c.rewardRecipeId!).outputId).name}',
    ];

    return Opacity(
      opacity: done ? 0.5 : 1,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: GameColors.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(c.type.label,
                        style: const TextStyle(fontSize: 11, color: GameColors.gold)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(c.title,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(c.description, style: const TextStyle(color: GameColors.textDim)),
              const SizedBox(height: 6),
              Text('Obiettivo: ${commissionTargetName(c)} x${c.amount}',
                  style: const TextStyle(fontSize: 13)),
              Text('Ricompensa: ${rewards.join(' · ')}',
                  style: const TextStyle(fontSize: 13, color: GameColors.gold)),
              if (accepted) ...[
                const SizedBox(height: 8),
                StatBar(
                  value: progress,
                  max: c.amount,
                  color: ready ? const Color(0xFF8FD48F) : GameColors.xp,
                  label: 'Avanzamento $progress/${c.amount}',
                  height: 6,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (done)
                    const Text('Completata', style: TextStyle(color: GameColors.textDim))
                  else if (!accepted)
                    FilledButton(
                      onPressed: () {
                        final err = ctrl.acceptCommission(c);
                        if (err != null) showSnack(context, err);
                      },
                      child: const Text('Accetta'),
                    )
                  else ...[
                    TextButton(
                      onPressed: () => ctrl.abandonCommission(c.id),
                      child: const Text('Abbandona'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: ready
                          ? () {
                              final err = ctrl.completeCommission(c);
                              showSnack(context, err ?? 'Commissione completata!');
                            }
                          : null,
                      child: Text(c.type == CommissionType.consegna ? 'Consegna' : 'Riscuoti'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
