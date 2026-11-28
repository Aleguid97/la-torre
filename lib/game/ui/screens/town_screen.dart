import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/game_music.dart';
import '../../config.dart';
import '../../data/achievements.dart';
import '../../data/floors.dart';
import '../../data/races_classes.dart';
import '../../engine/exploration_engine.dart';
import '../../engine/progression.dart';
import '../../models/defs.dart';
import '../../models/player.dart';
import '../../state/game_controller.dart';
import '../widgets.dart';
import 'commissions_screen.dart';
import 'crafting_screen.dart';
import 'exploration_screen.dart';
import 'floor_screen.dart';
import 'god_mode_screen.dart';
import 'inventory_screen.dart';
import 'shop_screen.dart';
import 'tower_screen.dart';
import 'trophies_screen.dart';

class TownScreen extends ConsumerWidget {
  const TownScreen({super.key});

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).active;
    if (p == null) return const SizedBox.shrink();
    GameMusic.play(p.inTower ? MusicTrack.torre : MusicTrack.citta);
    final reached = p.highestFloorUnlocked > floors.length ? floors.length : p.highestFloorUnlocked;

    return Scaffold(
      appBar: AppBar(
        title: const Text('VALGUADO'),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: GameMusic.enabled,
            builder: (_, on, _) => IconButton(
              tooltip: on ? 'Spegni la musica' : 'Accendi la musica',
              icon: PixelIcon(on ? 'musica' : 'muto', scale: 2),
              onPressed: () => GameMusic.setEnabled(!on),
            ),
          ),
          if (kGodModeEnabled)
            IconButton(
              tooltip: 'Modalità Dio',
              icon: PixelIcon('stella', scale: 2),
              onPressed: () => _open(context, const GodModeScreen()),
            ),
          IconButton(
            tooltip: 'Cambia eroe',
            icon: PixelIcon('indietro', scale: 2),
            onPressed: () => ref.read(gameProvider.notifier).closeCharacter(),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const PixelScene(biome: 'citta', height: 90),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroCard(p: p),
                if (p.inTower)
                  _Banner(
                    icon: 'scale',
                    title: 'Sei nella torre, piano ${p.run!.floor}',
                    subtitle: 'Riprendi la spedizione.',
                    onTap: () => _open(context, const FloorScreen()),
                  ),
                if (p.isExploring) _ExplorationBanner(p: p, onTap: () => _open(context, const ExplorationScreen())),
                const PixelHeading('La torre'),
                _PlaceCard(
                  icon: 'torre',
                  title: 'Ingresso della Torre',
                  subtitle: 'Piano più alto: $reached di $towerTotalFloors',
                  onTap: () => _open(context, const TowerScreen()),
                ),
                _PlaceCard(
                  icon: 'spedizioni',
                  title: 'Spedizioni',
                  subtitle: 'Esplora da solo, da 15 minuti a 8 ore',
                  onTap: () => _open(context, const ExplorationScreen()),
                ),
                const PixelHeading('Botteghe'),
                for (final s in Station.values)
                  _PlaceCard(
                    icon: iconForStation(s),
                    title: s.placeName,
                    subtitle: switch (s) {
                      Station.fucina => 'Armi, armature, scudi, amuleti',
                      Station.alchimia => 'Pozioni, antidoti, bombe',
                      Station.cucina => 'Piatti che curano e rinforzano',
                    },
                    onTap: () => _open(context, CraftingScreen(station: s)),
                  ),
                const PixelHeading('Piazza'),
                _PlaceCard(
                  icon: 'emporio',
                  title: 'Emporio di Tessa',
                  subtitle: 'Materiali, ricette, vendita del bottino',
                  onTap: () => _open(context, const ShopScreen()),
                ),
                _PlaceCard(
                  icon: 'commissioni',
                  title: 'Ufficio Commissioni',
                  subtitle: 'Incarichi del giorno e degli abitanti',
                  onTap: () => _open(context, const CommissionsScreen()),
                ),
                _PlaceCard(
                  icon: 'trofei',
                  title: 'Sala dei Trofei',
                  subtitle: '${p.achievements.length} di ${achievements.length} sbloccati',
                  onTap: () => _open(context, const TrophiesScreen()),
                ),
                _PlaceCard(
                  icon: 'zaino',
                  title: 'Zaino e scheda',
                  subtitle: 'Equipaggiamento, oggetti, abilità',
                  onTap: () => _open(context, const InventoryScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final PlayerCharacter p;
  const _HeroCard({required this.p});

  @override
  Widget build(BuildContext context) {
    final cls = classById(p.classId);
    final race = raceById(p.raceId);
    final mx = maxHp(p);
    final hp = p.inTower ? p.hp : mx;
    return PixelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HeroPortrait(classId: p.classId, raceId: p.raceId, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name.toUpperCase(), style: Px.title(11, color: Px.white)),
                    const SizedBox(height: 2),
                    Text('${race.name} ${cls.name} · Liv ${p.level}', style: Px.body(20, color: Px.silver)),
                    const SizedBox(height: 2),
                    CoinsText(p.coins),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          PixelBar(value: hp, max: mx, color: Px.red, segments: 14, label: 'VITA $hp/$mx'),
          const SizedBox(height: 6),
          if (p.level < maxLevel)
            PixelBar(
              value: p.xp,
              max: xpToNext(p.level),
              color: Px.blue,
              segments: 14,
              height: 6,
              label: 'ESP ${p.xp}/${xpToNext(p.level)}',
            )
          else
            Text('LIVELLO MASSIMO', style: Px.title(7, color: Px.blue)),
          for (final f in p.foods) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                PixelIcon('su', scale: 1.5),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${f.name}: ${f.stats.describe()} (${f.fightsLeft} scontri)',
                    style: Px.body(18, color: Px.green),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Banner({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      fill: Px.slate,
      border: Px.gold,
      onTap: onTap,
      child: Row(
        children: [
          PixelIcon(icon, scale: 2.5),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), style: Px.title(7, color: Px.gold)),
                const SizedBox(height: 2),
                Text(subtitle, style: Px.body(18)),
              ],
            ),
          ),
          PixelIcon('freccia', scale: 2),
        ],
      ),
    );
  }
}

class _ExplorationBanner extends StatelessWidget {
  final PlayerCharacter p;
  final VoidCallback onTap;
  const _ExplorationBanner({required this.p, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = p.exploration!;
    final done = e.isDone(DateTime.now());
    return _Banner(
      icon: done ? 'spunta' : 'clessidra',
      title: done ? 'Spedizione tornata!' : 'In esplorazione al piano ${e.floor}',
      subtitle: done
          ? 'Raccogli il bottino.'
          : 'Durata ${formatMinutes(e.minutes)}. Intanto niente scontri né crafting.',
      onTap: onTap,
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PlaceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      onTap: onTap,
      child: Row(
        children: [
          PixelIcon(icon, scale: 3.5),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), style: Px.title(8, color: Px.white)),
                const SizedBox(height: 3),
                Text(subtitle, style: Px.body(18, color: Px.mist)),
              ],
            ),
          ),
          PixelIcon('freccia', scale: 2),
        ],
      ),
    );
  }
}
