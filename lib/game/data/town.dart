import '../models/commission.dart';

// Negozio e commissioni fisse della città ai piedi della torre.

/// Materiali base in vendita: id → prezzo in rame.
const shopMaterials = <String, int>{
  'pietra_ferrosa': 8,
  'ramo_frassino': 4,
  'erba_medica': 4,
  'lino_selvatico': 5,
  'bacche_selvatiche': 4,
  'pelle_ratto': 6,
  'carne_cinghiale': 8,
  'gelatina_slime': 6,
};

/// Il negozio compra i materiali a metà del loro valore.
const double shopSellRatio = 0.5;

/// Monete iniziali (in rame).
const int startingCoins = 100;

const fixedCommissions = <Commission>[
  Commission(
    id: 'f_lupi',
    title: 'Lupi alle porte',
    description: 'I pastori del primo piano perdono pecore ogni notte.',
    type: CommissionType.caccia,
    targetId: 'lupo_grigio',
    amount: 5,
    rewardCoins: 60,
    minFloor: 1,
  ),
  Commission(
    id: 'f_erbe',
    title: 'Scorte per la guaritrice',
    description: 'La guaritrice della città ha finito l\'erba medica.',
    type: CommissionType.consegna,
    targetId: 'erba_medica',
    amount: 6,
    rewardCoins: 40,
    rewardRecipeId: 'r_zuppa',
    minFloor: 1,
  ),
  Commission(
    id: 'f_seta',
    title: 'Filo per il sarto',
    description: 'Il sarto vuole provare la seta dei ragni del bosco.',
    type: CommissionType.consegna,
    targetId: 'seta_ragno',
    amount: 5,
    rewardCoins: 80,
    rewardRecipeId: 'r_amuleto_osso',
    minFloor: 2,
  ),
  Commission(
    id: 'f_miele',
    title: 'Dolce richiesta',
    description: 'L\'alchimista dice che il miele selvatico rinforza i muscoli.',
    type: CommissionType.consegna,
    targetId: 'miele_selvatico',
    amount: 3,
    rewardCoins: 50,
    rewardRecipeId: 'r_elisir_forza',
    minFloor: 2,
  ),
  Commission(
    id: 'f_orso',
    title: 'Il padrone del bosco',
    description: 'Un orso enorme blocca il sentiero dei taglialegna.',
    type: CommissionType.caccia,
    targetId: 'orso_bruno',
    amount: 3,
    rewardCoins: 120,
    minFloor: 2,
  ),
  Commission(
    id: 'f_sanguisughe',
    title: 'Acque infestate',
    description: 'Il popolo delle palafitte non riesce più a pescare.',
    type: CommissionType.caccia,
    targetId: 'sanguisuga',
    amount: 5,
    rewardCoins: 150,
    rewardMaterials: {'sangue_denso': 1},
    minFloor: 3,
  ),
  Commission(
    id: 'f_rane',
    title: 'Festa alla locanda',
    description: 'Il cuoco della locanda prepara un banchetto e gli mancano le rane.',
    type: CommissionType.consegna,
    targetId: 'coscia_rana',
    amount: 6,
    rewardCoins: 120,
    rewardRecipeId: 'r_banchetto',
    minFloor: 3,
  ),
  Commission(
    id: 'f_coboldi',
    title: 'Miniera contesa',
    description: 'I coboldi hanno occupato una miniera dei nani.',
    type: CommissionType.caccia,
    targetId: 'coboldo_minatore',
    amount: 6,
    rewardCoins: 250,
    rewardMaterials: {'pepita_argento': 1},
    minFloor: 4,
  ),
  Commission(
    id: 'f_cristalli',
    title: 'Polvere di stelle',
    description: 'Il mago della città studia la polvere delle caverne.',
    type: CommissionType.consegna,
    targetId: 'polvere_cristallo',
    amount: 6,
    rewardCoins: 140,
    rewardRecipeId: 'r_bacchetta',
    minFloor: 4,
  ),
  Commission(
    id: 'f_lame',
    title: 'Acciaio antico',
    description: 'Brann vuole rifondere le lame delle rovine.',
    type: CommissionType.consegna,
    targetId: 'lama_spezzata',
    amount: 4,
    rewardCoins: 160,
    rewardRecipeId: 'r_mazza',
    minFloor: 5,
  ),
  Commission(
    id: 'f_colosso',
    title: 'Il Guardiano',
    description: 'Nessuno è mai salito oltre il quinto piano. Sii il primo.',
    type: CommissionType.boss,
    targetId: '5',
    amount: 1,
    rewardCoins: 800,
    rewardMaterials: {'brace_eterna': 1},
    minFloor: 5,
  ),
];

/// Massimo di commissioni accettate insieme.
const int maxActiveCommissions = 3;
