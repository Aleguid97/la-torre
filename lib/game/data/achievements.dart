import 'package:flutter/material.dart';

import '../models/player.dart';
import 'recipes.dart';

// Trofei: obiettivi a lungo termine con una piccola ricompensa in monete.

class AchievementDef {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final int target;
  final int rewardCoins; // rame
  final int Function(PlayerCharacter p) progress;

  const AchievementDef({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.target,
    required this.progress,
    this.rewardCoins = 0,
  });

  bool isMet(PlayerCharacter p) => progress(p) >= target;
}

int _kills(PlayerCharacter p) => p.counter('kills');
int _uniqueOwnedOrMade(PlayerCharacter p) => p.counter('crafts_unique');

final achievements = <AchievementDef>[
  AchievementDef(
    id: 'primo_sangue',
    name: 'Primo sangue',
    description: 'Vinci il tuo primo combattimento.',
    icon: Icons.sports_kabaddi,
    target: 1,
    rewardCoins: 20,
    progress: _kills,
  ),
  AchievementDef(
    id: 'cacciatore',
    name: 'Cacciatore',
    description: 'Sconfiggi 50 mostri.',
    icon: Icons.pets,
    target: 50,
    rewardCoins: 100,
    progress: _kills,
  ),
  AchievementDef(
    id: 'sterminatore',
    name: 'Sterminatore',
    description: 'Sconfiggi 300 mostri.',
    icon: Icons.local_fire_department,
    target: 300,
    rewardCoins: 500,
    progress: _kills,
  ),
  AchievementDef(
    id: 'oltre_i_prati',
    name: 'Oltre i prati',
    description: 'Sblocca il secondo piano.',
    icon: Icons.stairs,
    target: 2,
    rewardCoins: 30,
    progress: (p) => p.highestFloorUnlocked,
  ),
  AchievementDef(
    id: 'davanti_al_guardiano',
    name: 'Davanti al Guardiano',
    description: 'Raggiungi le Rovine del quinto piano.',
    icon: Icons.account_balance,
    target: 5,
    rewardCoins: 150,
    progress: (p) => p.highestFloorUnlocked,
  ),
  AchievementDef(
    id: 'guardiano_caduto',
    name: 'Il Guardiano è caduto',
    description: 'Sconfiggi il Colosso di Bronzo.',
    icon: Icons.emoji_events,
    target: 1,
    rewardCoins: 400,
    progress: (p) => p.bossesDefeated.contains(5) ? 1 : 0,
  ),
  AchievementDef(
    id: 'sopra_le_nuvole',
    name: 'Sopra le nuvole',
    description: 'Raggiungi la Cittadella del Cielo, al decimo piano.',
    icon: Icons.cloud,
    target: 10,
    rewardCoins: 600,
    progress: (p) => p.highestFloorUnlocked,
  ),
  AchievementDef(
    id: 'titano_caduto',
    name: 'Il tuono tace',
    description: 'Sconfiggi il Titano della Tempesta.',
    icon: Icons.bolt,
    target: 1,
    rewardCoins: 1500,
    progress: (p) => p.bossesDefeated.contains(10) ? 1 : 0,
  ),
  AchievementDef(
    id: 'livello_5',
    name: 'Le prime cicatrici',
    description: 'Raggiungi il livello 5.',
    icon: Icons.trending_up,
    target: 5,
    rewardCoins: 50,
    progress: (p) => p.level,
  ),
  AchievementDef(
    id: 'livello_10',
    name: 'Veterano',
    description: 'Raggiungi il livello 10.',
    icon: Icons.military_tech,
    target: 10,
    rewardCoins: 200,
    progress: (p) => p.level,
  ),
  AchievementDef(
    id: 'livello_25',
    name: 'Eroe della torre',
    description: 'Raggiungi il livello 25.',
    icon: Icons.workspace_premium,
    target: 25,
    rewardCoins: 1000,
    progress: (p) => p.level,
  ),
  AchievementDef(
    id: 'apprendista',
    name: 'Apprendista',
    description: 'Crea il tuo primo oggetto.',
    icon: Icons.hardware,
    target: 1,
    rewardCoins: 20,
    progress: (p) => p.craftSuccesses,
  ),
  AchievementDef(
    id: 'mastro_artigiano',
    name: 'Mastro artigiano',
    description: 'Crea 40 oggetti.',
    icon: Icons.handyman,
    target: 40,
    rewardCoins: 300,
    progress: (p) => p.craftSuccesses,
  ),
  AchievementDef(
    id: 'intuito',
    name: 'Intuito',
    description: 'Scopri una ricetta sperimentando al banco.',
    icon: Icons.lightbulb,
    target: 1,
    rewardCoins: 40,
    progress: (p) => p.counter('discoveries'),
  ),
  AchievementDef(
    id: 'ricettario',
    name: 'Ricettario pieno',
    description: 'Conosci 20 ricette.',
    icon: Icons.menu_book,
    target: 20,
    rewardCoins: 300,
    progress: (p) => p.knownRecipes.where(recipesById.containsKey).length,
  ),
  AchievementDef(
    id: 'tocco_epico',
    name: 'Tocco epico',
    description: 'Crea un oggetto epico.',
    icon: Icons.auto_awesome,
    target: 1,
    rewardCoins: 200,
    progress: (p) => p.counter('crafts_epic'),
  ),
  AchievementDef(
    id: 'leggenda_forgiata',
    name: 'Leggenda forgiata',
    description: 'Crea un oggetto leggendario.',
    icon: Icons.star,
    target: 1,
    rewardCoins: 800,
    progress: (p) => p.counter('crafts_legendary'),
  ),
  AchievementDef(
    id: 'arma_unica',
    name: 'Pezzo unico',
    description: 'Crea un oggetto unico con una ricetta precisa.',
    icon: Icons.diamond,
    target: 1,
    rewardCoins: 200,
    progress: _uniqueOwnedOrMade,
  ),
  AchievementDef(
    id: 'esploratore',
    name: 'Esploratore',
    description: 'Completa 10 spedizioni automatiche.',
    icon: Icons.explore,
    target: 10,
    rewardCoins: 150,
    progress: (p) => p.counter('explorations'),
  ),
  AchievementDef(
    id: 'uomo_di_fiducia',
    name: 'Uomo di fiducia',
    description: 'Completa 15 commissioni.',
    icon: Icons.assignment_turned_in,
    target: 15,
    rewardCoins: 250,
    progress: (p) => p.counter('commissions'),
  ),
  AchievementDef(
    id: 'buona_forchetta',
    name: 'Buona forchetta',
    description: 'Mangia 50 volte, cotto o crudo.',
    icon: Icons.restaurant,
    target: 50,
    rewardCoins: 100,
    progress: (p) => p.counter('meals'),
  ),
  AchievementDef(
    id: 'tesoro',
    name: 'Un bel gruzzolo',
    description: 'Possiedi 20 monete d\'oro.',
    icon: Icons.savings,
    target: 2000,
    rewardCoins: 0,
    progress: (p) => p.coins,
  ),
];

AchievementDef? achievementById(String id) {
  for (final a in achievements) {
    if (a.id == id) return a;
  }
  return null;
}
