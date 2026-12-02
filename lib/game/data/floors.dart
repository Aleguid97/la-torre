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
    monsterIds: ['slime_verde', 'ratto_gigante', 'lupo_grigio', 'lupo_nero', 'cinghiale'],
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
        'Querce millenarie che si parlano col vento. Tra le radici si nascondono '
        'i goblin, gli spiriti del bosco vegliano sugli alberi e gli orsi non amano nessuno.',
    monsterIds: ['goblin', 'ragno_tessitore', 'spirito_foresta', 'orso_bruno'],
    gatherables: [
      DropEntry('legno_quercia', 0.5, min: 1, max: 3),
      DropEntry('lino_selvatico', 0.4, min: 1, max: 2),
      DropEntry('porcini', 0.4, min: 1, max: 2),
      DropEntry('miele_selvatico', 0.15),
      DropEntry('erba_medica', 0.3, min: 1, max: 2),
      DropEntry('cappello_fungo', 0.15),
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
    monsterIds: ['rospo_palude', 'strisciante', 'annegato', 'lucertola_palude'],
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
        'Gli scavatori lo allargano da generazioni e i troll ne mangiano i cristalli.',
    monsterIds: ['pipistrello', 'scavatore', 'verme_rocce', 'troll_caverne'],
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
    monsterIds: ['scheletro_soldato', 'gargoyle', 'locusta'],
    bossId: 'colosso_bronzo',
    gatherables: [
      DropEntry('bronzo_ossidato', 0.4, min: 1, max: 2),
      DropEntry('edera_antica', 0.4, min: 1, max: 2),
      DropEntry('tessuto_rituale', 0.15),
      DropEntry('brace_eterna', 0.08),
    ],
    color: Color(0xFFC9B48A),
    icon: Icons.account_balance,
  ),

  FloorDef(
    number: 6,
    name: 'Pendii Innevati',
    biome: 'Tundra',
    description:
        'Oltre le rovine, una scala di ghiaccio sale fino a pendii bianchi battuti dal vento. '
        'Un popolo di cacciatori vive in tende di pelliccia e non parla con gli stranieri.',
    monsterIds: ['lupo_neve', 'yeti', 'slime_ghiaccio', 'spettro_gelo'],
    gatherables: [
      DropEntry('legno_abete', 0.5, min: 1, max: 3),
      DropEntry('bacche_ghiaccio', 0.3, min: 1, max: 2),
      DropEntry('ferro_freddo', 0.3),
    ],
    color: Color(0xFFC0CBDC),
    icon: Icons.ac_unit,
  ),
  FloorDef(
    number: 7,
    name: 'Cuore del Vulcano',
    biome: 'Vulcano',
    description:
        'Fiumi di lava, aria che brucia i polmoni, rocce nere come la notte. '
        'I coboldi del fuoco scavano qui il minerale più prezioso della torre.',
    monsterIds: ['slime_magma', 'salamandra', 'coboldo_fiamma', 'golem_magma'],
    gatherables: [
      DropEntry('carbone', 0.5, min: 1, max: 3),
      DropEntry('zolfo', 0.45, min: 1, max: 2),
      DropEntry('ossidiana', 0.25),
    ],
    color: Color(0xFFE43B44),
    icon: Icons.local_fire_department,
  ),
  FloorDef(
    number: 8,
    name: 'Giungla Velenosa',
    biome: 'Giungla',
    description:
        'Una foresta umida e soffocante, dove ogni fiore può uccidere. '
        'Una tribù dipinta vive sugli alberi e commercia antidoti a caro prezzo.',
    monsterIds: ['ragno_velenoso', 'rana_dardo', 'micotide_putrido', 'driade_corrotta'],
    gatherables: [
      DropEntry('liana', 0.5, min: 1, max: 3),
      DropEntry('frutto_esotico', 0.35, min: 1, max: 2),
      DropEntry('legno_ebano', 0.1),
    ],
    color: Color(0xFF3E8948),
    icon: Icons.forest,
  ),
  FloorDef(
    number: 9,
    name: 'Cripta degli Antichi',
    biome: 'Cripta',
    description:
        'Corridoi di pietra illuminati da candele che nessuno accende. '
        'Qui riposano i re che costruirono la torre, ma non riposano in pace.',
    monsterIds: ['cavaliere_nero', 'spettro_cripta', 'pipistrello_vampiro', 'negromante'],
    gatherables: [
      DropEntry('ferro_arrugginito', 0.5, min: 1, max: 2),
      DropEntry('muschio_tombale', 0.35, min: 1, max: 2),
      DropEntry('tessuto_funebre', 0.2),
    ],
    color: Color(0xFF68386C),
    icon: Icons.account_balance,
  ),
  FloorDef(
    number: 10,
    name: 'Picco dei Draghi',
    biome: 'Cielo',
    description:
        'Una vetta di roccia nera sopra le nuvole, battuta dal tuono, tra ossa enormi e nidi abbandonati. '
        'In cima, qualcosa di antico aspetta il suo prossimo sfidante.',
    monsterIds: ['gargoyle_tempesta', 'arpia', 'golem_fulmine'],
    bossId: 'titano_tempesta',
    gatherables: [
      DropEntry('nuvola_solida', 0.45, min: 1, max: 2),
      DropEntry('erba_vento', 0.4, min: 1, max: 2),
    ],
    color: Color(0xFF2CE8F5),
    icon: Icons.cloud,
  ),
];

FloorDef? floorByNumber(int n) {
  for (final f in floors) {
    if (f.number == n) return f;
  }
  return null;
}
