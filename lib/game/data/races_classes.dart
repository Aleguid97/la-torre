import 'package:flutter/material.dart';

import '../models/defs.dart';
import '../models/stats.dart';

// ─── Razze ──────────────────────────────────────────────────────────────────

const races = <RaceDef>[
  RaceDef(
    id: 'umano',
    name: 'Umano',
    description:
        'Adattabili e testardi, gli umani imparano in fretta da ogni battaglia.',
    perk: '+10% XP guadagnata',
    base: Stats(vita: 24, forza: 4, difesa: 4, agilita: 4, magia: 4),
    growth: Stats(vita: 2, forza: 0.5, difesa: 0.5, agilita: 0.5, magia: 0.5),
    xpBonus: 0.10,
  ),
  RaceDef(
    id: 'elfo',
    name: 'Elfo',
    description:
        'Leggeri e longevi, gli elfi sentono la magia scorrere nella torre.',
    perk: 'Più Agilità e Magia',
    base: Stats(vita: 20, forza: 3, difesa: 3, agilita: 6, magia: 6),
    growth: Stats(vita: 1.5, forza: 0.3, difesa: 0.3, agilita: 0.8, magia: 0.8),
  ),
  RaceDef(
    id: 'nano',
    name: 'Nano',
    description:
        'Robusti come la roccia, i nani hanno il fuoco della forgia nel sangue.',
    perk: 'Più Vita e Difesa, 10% di probabilità di migliorare la rarità in Fucina',
    base: Stats(vita: 28, forza: 5, difesa: 6, agilita: 2, magia: 2),
    growth: Stats(vita: 2.5, forza: 0.6, difesa: 0.8, agilita: 0.2, magia: 0.2),
    forgeBonus: 0.10,
  ),
];

RaceDef raceById(String id) =>
    races.firstWhere((r) => r.id == id, orElse: () => races.first);

// ─── Abilità ────────────────────────────────────────────────────────────────
// Sbloccate ai livelli 1, 4, 8, 14, 22, 35, 55, 80.

const _guerrieroAbilities = <AbilityDef>[
  AbilityDef(
    id: 'colpo_pesante',
    name: 'Colpo Pesante',
    description: 'Un fendente con tutto il peso del corpo: 150% di danno.',
    level: 1,
    cooldown: 2,
    power: 1.5,
  ),
  AbilityDef(
    id: 'grido_di_guerra',
    name: 'Grido di Guerra',
    description: 'Attacco +30% per 3 turni.',
    level: 4,
    cooldown: 5,
    selfStatus: StatusType.forzaSu,
    selfTurns: 3,
  ),
  AbilityDef(
    id: 'fendente_ampio',
    name: 'Fendente Ampio',
    description: 'Colpisce tutti i nemici con l\'80% di danno.',
    level: 8,
    cooldown: 3,
    power: 0.8,
    aoe: true,
  ),
  AbilityDef(
    id: 'muro_di_scudi',
    name: 'Muro di Scudi',
    description: 'Dimezza i danni subiti per 2 turni.',
    level: 14,
    cooldown: 5,
    selfStatus: StatusType.riduzioneDanno,
    selfTurns: 2,
  ),
  AbilityDef(
    id: 'spezzaguardia',
    name: 'Spezzaguardia',
    description: '120% di danno e Difesa del nemico -30% per 3 turni.',
    level: 22,
    cooldown: 4,
    power: 1.2,
    inflict: StatusType.difesaGiu,
    inflictTurns: 3,
  ),
  AbilityDef(
    id: 'secondo_respiro',
    name: 'Secondo Respiro',
    description: 'Recupera il 30% della Vita massima.',
    level: 35,
    cooldown: 6,
    healPercent: 0.30,
  ),
  AbilityDef(
    id: 'furia',
    name: 'Furia',
    description: 'Tre colpi rapidi al 70% di danno.',
    level: 55,
    cooldown: 5,
    power: 0.7,
    hits: 3,
  ),
  AbilityDef(
    id: 'colpo_del_titano',
    name: 'Colpo del Titano',
    description: 'Un colpo devastante: 300% di danno.',
    level: 80,
    cooldown: 7,
    power: 3.0,
  ),
];

const _rogueAbilities = <AbilityDef>[
  AbilityDef(
    id: 'pugnalata_rapida',
    name: 'Pugnalata Rapida',
    description: 'Due colpi al 65% di danno.',
    level: 1,
    cooldown: 2,
    power: 0.65,
    hits: 2,
  ),
  AbilityDef(
    id: 'lama_avvelenata',
    name: 'Lama Avvelenata',
    description: '90% di danno e avvelena il nemico per 3 turni.',
    level: 4,
    cooldown: 4,
    power: 0.9,
    inflict: StatusType.veleno,
    inflictTurns: 3,
  ),
  AbilityDef(
    id: 'schivata',
    name: 'Passo d\'Ombra',
    description: 'Probabilità di schivare molto più alta per 2 turni.',
    level: 8,
    cooldown: 4,
    selfStatus: StatusType.schivata,
    selfTurns: 2,
  ),
  AbilityDef(
    id: 'pioggia_di_frecce',
    name: 'Pioggia di Lame',
    description: 'Colpisce tutti i nemici con il 70% di danno.',
    level: 14,
    cooldown: 3,
    power: 0.7,
    aoe: true,
  ),
  AbilityDef(
    id: 'colpo_alle_spalle',
    name: 'Colpo alle Spalle',
    description: '180% di danno, sempre critico.',
    level: 22,
    cooldown: 5,
    power: 1.8,
    sureCrit: true,
  ),
  AbilityDef(
    id: 'fumogeno',
    name: 'Fumogeno',
    description: 'Tutti i nemici sono accecati per 3 turni.',
    level: 35,
    cooldown: 6,
    aoe: true,
    inflict: StatusType.precisioneGiu,
    inflictTurns: 3,
  ),
  AbilityDef(
    id: 'danza_di_lame',
    name: 'Danza di Lame',
    description: 'Quattro colpi al 55% di danno.',
    level: 55,
    cooldown: 5,
    power: 0.55,
    hits: 4,
  ),
  AbilityDef(
    id: 'colpo_fatale',
    name: 'Colpo Fatale',
    description: '350% di danno su un bersaglio.',
    level: 80,
    cooldown: 7,
    power: 3.5,
  ),
];

const _magoAbilities = <AbilityDef>[
  AbilityDef(
    id: 'dardo_arcano',
    name: 'Dardo Arcano',
    description: 'Un dardo di energia pura: 140% di danno.',
    level: 1,
    cooldown: 1,
    power: 1.4,
  ),
  AbilityDef(
    id: 'palla_di_fuoco',
    name: 'Palla di Fuoco',
    description: 'Tutti i nemici: 100% di danno, possono prendere fuoco.',
    level: 4,
    cooldown: 3,
    power: 1.0,
    aoe: true,
    inflict: StatusType.bruciatura,
    inflictTurns: 2,
    inflictChance: 0.5,
  ),
  AbilityDef(
    id: 'scudo_arcano',
    name: 'Scudo Arcano',
    description: 'Uno scudo che assorbe danni pari al doppio della tua Magia.',
    level: 8,
    cooldown: 5,
    selfStatus: StatusType.scudoArcano,
    selfTurns: 4,
  ),
  AbilityDef(
    id: 'gelo',
    name: 'Morsa di Gelo',
    description: '120% di danno, il nemico salta il prossimo turno.',
    level: 14,
    cooldown: 5,
    power: 1.2,
    inflict: StatusType.stordito,
    inflictTurns: 1,
  ),
  AbilityDef(
    id: 'rigenerazione',
    name: 'Rigenerazione',
    description: 'Cura il 25% della Vita e rigenera per 3 turni.',
    level: 22,
    cooldown: 6,
    healPercent: 0.25,
    selfStatus: StatusType.rigenerazione,
    selfTurns: 3,
  ),
  AbilityDef(
    id: 'fulmine_a_catena',
    name: 'Fulmine a Catena',
    description: 'Tutti i nemici: 130% di danno.',
    level: 35,
    cooldown: 4,
    power: 1.3,
    aoe: true,
  ),
  AbilityDef(
    id: 'meteora',
    name: 'Meteora',
    description: 'Tutti i nemici: 220% di danno.',
    level: 55,
    cooldown: 6,
    power: 2.2,
    aoe: true,
  ),
  AbilityDef(
    id: 'distorsione',
    name: 'Distorsione',
    description: 'Piega lo spazio attorno a un nemico: 400% di danno.',
    level: 80,
    cooldown: 7,
    power: 4.0,
  ),
];

// ─── Classi ─────────────────────────────────────────────────────────────────

const classes = <ClassDef>[
  ClassDef(
    id: 'guerriero',
    name: 'Guerriero',
    description:
        'Resiste in prima linea e colpisce duro. Spade, asce, mazze e scudi.',
    mainStat: StatType.forza,
    weapons: [WeaponCategory.spada, WeaponCategory.ascia, WeaponCategory.mazza],
    base: Stats(vita: 24, forza: 6, difesa: 4, agilita: 2, magia: 0),
    growth: Stats(vita: 6, forza: 2, difesa: 1.5, agilita: 0.5, magia: 0.2),
    abilities: _guerrieroAbilities,
    starterWeaponId: 'spada',
    starterRecipeId: 'r_spada',
    icon: Icons.shield,
    color: Color(0xFFD0543B),
  ),
  ClassDef(
    id: 'rogue',
    name: 'Rogue',
    description:
        'Veloce e preciso, colpisce più volte e schiva. Pugnali e archi.',
    mainStat: StatType.agilita,
    weapons: [WeaponCategory.pugnale, WeaponCategory.arco],
    base: Stats(vita: 18, forza: 2, difesa: 2, agilita: 7, magia: 1),
    growth: Stats(vita: 4.5, forza: 0.5, difesa: 0.8, agilita: 2.2, magia: 0.3),
    abilities: _rogueAbilities,
    starterWeaponId: 'pugnale',
    starterRecipeId: 'r_pugnale',
    icon: Icons.content_cut,
    color: Color(0xFF4CAF7A),
  ),
  ClassDef(
    id: 'mago',
    name: 'Mago',
    description:
        'Fragile ma devastante, colpisce gruppi di nemici. Bastoni e bacchette.',
    mainStat: StatType.magia,
    weapons: [WeaponCategory.bastone, WeaponCategory.bacchetta],
    base: Stats(vita: 14, forza: 1, difesa: 1, agilita: 3, magia: 8),
    growth: Stats(vita: 3.5, forza: 0.2, difesa: 0.5, agilita: 0.8, magia: 2.4),
    abilities: _magoAbilities,
    starterWeaponId: 'bastone',
    starterRecipeId: 'r_bastone',
    icon: Icons.auto_fix_high,
    color: Color(0xFF6C7BE8),
  ),
];

ClassDef classById(String id) =>
    classes.firstWhere((c) => c.id == id, orElse: () => classes.first);
