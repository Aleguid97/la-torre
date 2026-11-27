import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/game_music.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Città di Valguado'),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: GameMusic.enabled,
            builder: (_, on, _) => IconButton(
              tooltip: on ? 'Spegni la musica' : 'Accendi la musica',
              icon: Icon(on ? Icons.music_note : Icons.music_off),
              onPressed: () => GameMusic.setEnabled(!on),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'profiles') ref.read(gameProvider.notifier).closeCharacter();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'profiles', child: Text('Cambia personaggio')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _HeroCard(p: p),
          if (p.inTower)
            Card(
              color: GameColors.surfaceHigh,
              child: ListTile(
                leading: const Icon(Icons.stairs, color: GameColors.gold),
                title: Text('Sei ancora nella torre, piano ${p.run!.floor}'),
                subtitle: const Text('Riprendi la spedizione.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, const FloorScreen()),
              ),
            ),
          if (p.isExploring) _ExplorationBanner(p: p, onTap: () => _open(context, const ExplorationScreen())),
          const SectionTitle('La torre'),
          _PlaceCard(
            title: 'Ingresso della Torre',
            subtitle: 'Piano più alto raggiunto: ${p.highestFloorUnlocked > floors.length ? floors.length : p.highestFloorUnlocked} di $towerTotalFloors',
            icon: Icons.castle,
            color: GameColors.gold,
            asset: 'assets/game/places/torre.png',
            onTap: () => _open(context, const TowerScreen()),
          ),
          _PlaceCard(
            title: 'Spedizioni',
            subtitle: 'Manda il personaggio a esplorare da solo, da 15 minuti a 8 ore.',
            icon: Icons.explore,
            color: const Color(0xFF7FB3D5),
            asset: 'assets/game/places/spedizioni.png',
            onTap: () => _open(context, const ExplorationScreen()),
          ),
          const SectionTitle('Botteghe'),
          for (final s in Station.values)
            _PlaceCard(
              title: s.placeName,
              subtitle: s.placeDescription,
              icon: s.icon,
              color: s.color,
              asset: 'assets/game/places/${s.name}.png',
              onTap: () => _open(context, CraftingScreen(station: s)),
            ),
          const SectionTitle('Piazza'),
          _PlaceCard(
            title: 'Emporio di Tessa',
            subtitle: 'Materiali di base e pergamene di ricette. Compra anche il tuo bottino.',
            icon: Icons.storefront,
            color: const Color(0xFFB98BD9),
            asset: 'assets/game/places/negozio.png',
            onTap: () => _open(context, const ShopScreen()),
          ),
          _PlaceCard(
            title: 'Ufficio Commissioni',
            subtitle: 'Incarichi giornalieri e richieste degli abitanti.',
            icon: Icons.assignment,
            color: const Color(0xFF8FBF5A),
            asset: 'assets/game/places/commissioni.png',
            onTap: () => _open(context, const CommissionsScreen()),
          ),
          _PlaceCard(
            title: 'Sala dei Trofei',
            subtitle: 'Trofei sbloccati: ${p.achievements.length} di ${achievements.length}.',
            icon: Icons.emoji_events,
            color: GameColors.gold,
            asset: 'assets/game/places/trofei.png',
            onTap: () => _open(context, const TrophiesScreen()),
          ),
          _PlaceCard(
            title: 'Zaino e scheda',
            subtitle: 'Equipaggiamento, oggetti, materiali e abilità.',
            icon: Icons.backpack,
            color: const Color(0xFFD9B44A),
            asset: 'assets/game/places/zaino.png',
            onTap: () => _open(context, const InventoryScreen()),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GameArt(
                  asset: 'assets/game/classes/${cls.id}.png',
                  fallbackIcon: cls.icon,
                  color: cls.color,
                  size: 60,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      Text('${race.name} ${cls.name} · Livello ${p.level}',
                          style: const TextStyle(color: GameColors.textDim)),
                      const SizedBox(height: 4),
                      CoinsText(p.coins),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StatBar(value: hp, max: mx, color: GameColors.hp, label: 'Vita $hp / $mx'),
            const SizedBox(height: 8),
            if (p.level < maxLevel)
              StatBar(
                value: p.xp,
                max: xpToNext(p.level),
                color: GameColors.xp,
                label: 'Esperienza ${p.xp} / ${xpToNext(p.level)}',
                height: 6,
              )
            else
              const Text('Livello massimo raggiunto', style: TextStyle(color: GameColors.xp)),
            for (final f in p.foods) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.lunch_dining, size: 16, color: GameColors.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${f.name}: ${f.stats.describe()} '
                      '(ancora ${f.fightsLeft} combattimenti)',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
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
    return Card(
      color: GameColors.surfaceHigh,
      child: ListTile(
        leading: Icon(done ? Icons.check_circle : Icons.hourglass_top, color: GameColors.gold),
        title: Text(done
            ? 'La spedizione al piano ${e.floor} è tornata!'
            : 'In esplorazione al piano ${e.floor}'),
        subtitle: Text(done
            ? 'Raccogli il bottino.'
            : 'Durata ${formatMinutes(e.minutes)}. Intanto non puoi combattere né craftare.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String asset;
  final VoidCallback onTap;

  const _PlaceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.asset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GameArt(asset: asset, fallbackIcon: icon, color: color, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 13, color: GameColors.textDim)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: GameColors.textDim),
            ],
          ),
        ),
      ),
    );
  }
}
