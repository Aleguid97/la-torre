import 'package:flutter/material.dart';

import '../models/defs.dart';

// Piani della torre disponibili nella prima versione.
// La torre ne avrà 50: gli altri si aggiungono qui, con lo stesso formato.

const int towerTotalFloors = 50;

const floors = <FloorDef>[
  FloorDef(
    number: 1,
    name: 'Prati del Risveglio',
    biome: 'Prateria',
    description:
        'Oltre la porta della torre si apre un cielo che non dovrebbe esserci. '
        'Colline d\'erba alta, vento caldo, un villaggio di pastori lontano. '
        'Slime e lupi sono i primi a metterti alla prova.',
    monsterIds: ['slime_verde', 'ratto_gigante', 'lupo_grigio', 'cinghiale'],
    gatherables: [
      DropEntry('erba_medica', 0.5, min: 1, max: 3),
      DropEntry('ramo_frassino', 0.4, min: 1, max: 2),
      DropEntry('bacche_selvatiche', 0.35, min: 1, max: 2),
      DropEntry('pietra_ferrosa', 0.35, min: 1, max: 2),
    ],
    color: Color(0xFF8FBF5A),
    icon: Icons.landscape,
  ),
  FloorDef(
    number: 2,
    name: 'Bosco Sussurrante',
    biome: 'Foresta',
    description:
        'Querce millenarie che si parlano col vento. Tra le radici vivono '
        'i folletti, che non amano gli stranieri, e gli orsi, che non amano nessuno.',
    monsterIds: ['micotide', 'ragno_tessitore', 'folletto_spinoso', 'orso_bruno'],
    gatherables: [
      DropEntry('legno_quercia', 0.5, min: 1, max: 3),
      DropEntry('lino_selvatico', 0.4, min: 1, max: 2),
      DropEntry('porcini', 0.4, min: 1, max: 2),
      DropEntry('miele_selvatico', 0.15),
      DropEntry('erba_medica', 0.3, min: 1, max: 2),
    ],
    color: Color(0xFF3F7D4E),
    icon: Icons.forest,
  ),
  FloorDef(
    number: 3,
    name: 'Palude Nebbiosa',
    biome: 'Palude',
    description:
        'Acqua ferma, nebbia bassa, case su palafitte di un popolo silenzioso. '
        'Qualcosa si muove sempre appena fuori dalla vista.',
    monsterIds: ['rana_gigante', 'sanguisuga', 'spirito_nebbia', 'lucertola_palude'],
    gatherables: [
      DropEntry('giunco', 0.5, min: 1, max: 3),
      DropEntry('erba_palude', 0.45, min: 1, max: 2),
      DropEntry('ferro_palude', 0.25),
    ],
    color: Color(0xFF5B7A6E),
    icon: Icons.water,
  ),
  FloorDef(
    number: 4,
    name: 'Caverne di Cristallo',
    biome: 'Caverne',
    description:
        'Un labirinto sotterraneo illuminato da cristalli che pulsano. '
        'I coboldi lo scavano da generazioni e non vogliono dividerlo.',
    monsterIds: ['pipistrello', 'coboldo_minatore', 'verme_rocce', 'golem_quarzo'],
    gatherables: [
      DropEntry('cristallo_grezzo', 0.45, min: 1, max: 2),
      DropEntry('minerale_ferro', 0.45, min: 1, max: 2),
      DropEntry('fungo_caverna', 0.25),
    ],
    color: Color(0xFF5E8FB8),
    icon: Icons.diamond,
  ),
  FloorDef(
    number: 5,
    name: 'Rovine del Guardiano',
    biome: 'Rovine',
    description:
        'Una città di pietra bianca, abbandonata da secoli. Al centro, '
        'immobile sulla piazza, il Colosso di Bronzo aspetta chi vuole salire.',
    monsterIds: ['scheletro_soldato', 'gargoyle', 'cultista'],
    bossId: 'colosso_bronzo',
    gatherables: [
      DropEntry('bronzo_ossidato', 0.4, min: 1, max: 2),
      DropEntry('edera_antica', 0.4, min: 1, max: 2),
    ],
    color: Color(0xFFC9B48A),
    icon: Icons.account_balance,
  ),
];

FloorDef? floorByNumber(int n) {
  for (final f in floors) {
    if (f.number == n) return f;
  }
  return null;
}
