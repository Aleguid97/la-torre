import '../models/defs.dart';

// Ricette: ogni ricetta chiede tipi di materiale, non materiali precisi.
// Dentro una stessa postazione due ricette non hanno mai la stessa combinazione.

const recipes = <RecipeDef>[
  // ── Fucina ──
  RecipeDef(
    id: 'r_spada',
    station: Station.fucina,
    outputId: 'spada',
    requirement: {MaterialCategory.metallo: 3, MaterialCategory.legno: 1},
    shopPrice: 80,
  ),
  RecipeDef(
    id: 'r_ascia',
    station: Station.fucina,
    outputId: 'ascia',
    requirement: {MaterialCategory.metallo: 2, MaterialCategory.legno: 2},
    shopPrice: 90,
  ),
  RecipeDef(
    id: 'r_mazza',
    station: Station.fucina,
    outputId: 'mazza',
    requirement: {MaterialCategory.metallo: 4},
  ),
  RecipeDef(
    id: 'r_pugnale',
    station: Station.fucina,
    outputId: 'pugnale',
    requirement: {MaterialCategory.metallo: 1, MaterialCategory.pelle: 1},
    shopPrice: 60,
  ),
  RecipeDef(
    id: 'r_arco',
    station: Station.fucina,
    outputId: 'arco',
    requirement: {MaterialCategory.legno: 2, MaterialCategory.fibra: 1},
    shopPrice: 80,
  ),
  RecipeDef(
    id: 'r_bastone',
    station: Station.fucina,
    outputId: 'bastone',
    requirement: {MaterialCategory.legno: 2, MaterialCategory.essenza: 1},
    shopPrice: 70,
  ),
  RecipeDef(
    id: 'r_bacchetta',
    station: Station.fucina,
    outputId: 'bacchetta',
    requirement: {
      MaterialCategory.legno: 1,
      MaterialCategory.cristallo: 1,
      MaterialCategory.essenza: 1,
    },
  ),
  RecipeDef(
    id: 'r_armatura_cuoio',
    station: Station.fucina,
    outputId: 'armatura_cuoio',
    requirement: {MaterialCategory.pelle: 3, MaterialCategory.fibra: 1},
    shopPrice: 90,
  ),
  RecipeDef(
    id: 'r_cotta_maglia',
    station: Station.fucina,
    outputId: 'cotta_maglia',
    requirement: {MaterialCategory.metallo: 3, MaterialCategory.pelle: 2},
    shopPrice: 160,
  ),
  RecipeDef(
    id: 'r_veste_runica',
    station: Station.fucina,
    outputId: 'veste_runica',
    requirement: {MaterialCategory.fibra: 3, MaterialCategory.essenza: 1},
    shopPrice: 120,
  ),
  RecipeDef(
    id: 'r_scudo',
    station: Station.fucina,
    outputId: 'scudo',
    requirement: {
      MaterialCategory.legno: 2,
      MaterialCategory.metallo: 1,
      MaterialCategory.pelle: 1,
    },
    shopPrice: 100,
  ),
  RecipeDef(
    id: 'r_amuleto_osso',
    station: Station.fucina,
    outputId: 'amuleto_osso',
    requirement: {MaterialCategory.osso: 2, MaterialCategory.fibra: 1},
  ),

  // ── Alchimia ──
  RecipeDef(
    id: 'r_pozione_cura',
    station: Station.alchimia,
    outputId: 'pozione_cura',
    requirement: {MaterialCategory.erba: 2},
    shopPrice: 30,
  ),
  RecipeDef(
    id: 'r_pozione_superiore',
    station: Station.alchimia,
    outputId: 'pozione_superiore',
    requirement: {MaterialCategory.erba: 2, MaterialCategory.essenza: 1},
    shopPrice: 150,
  ),
  RecipeDef(
    id: 'r_antidoto',
    station: Station.alchimia,
    outputId: 'antidoto',
    requirement: {MaterialCategory.erba: 1, MaterialCategory.osso: 1},
    shopPrice: 60,
  ),
  RecipeDef(
    id: 'r_elisir_forza',
    station: Station.alchimia,
    outputId: 'elisir_forza',
    requirement: {MaterialCategory.erba: 1, MaterialCategory.frutto: 1},
  ),
  RecipeDef(
    id: 'r_bomba',
    station: Station.alchimia,
    outputId: 'bomba_incendiaria',
    requirement: {MaterialCategory.essenza: 2, MaterialCategory.metallo: 1},
    shopPrice: 140,
  ),

  // ── Cucina ──
  RecipeDef(
    id: 'r_spiedino',
    station: Station.cucina,
    outputId: 'spiedino',
    requirement: {MaterialCategory.carne: 2},
    shopPrice: 20,
  ),
  RecipeDef(
    id: 'r_stufato',
    station: Station.cucina,
    outputId: 'stufato',
    requirement: {MaterialCategory.carne: 1, MaterialCategory.erba: 1},
    shopPrice: 40,
  ),
  RecipeDef(
    id: 'r_zuppa',
    station: Station.cucina,
    outputId: 'zuppa_erbe',
    requirement: {MaterialCategory.erba: 3},
  ),
  RecipeDef(
    id: 'r_torta',
    station: Station.cucina,
    outputId: 'torta_bacche',
    requirement: {MaterialCategory.frutto: 2, MaterialCategory.erba: 1},
    shopPrice: 50,
  ),
  RecipeDef(
    id: 'r_banchetto',
    station: Station.cucina,
    outputId: 'banchetto',
    requirement: {MaterialCategory.carne: 2, MaterialCategory.frutto: 1},
  ),
];

final Map<String, RecipeDef> recipesById = {
  for (final r in recipes) r.id: r,
};

RecipeDef recipeById(String id) => recipesById[id]!;

/// Ricette conosciute all'inizio, oltre a quella dell'arma di classe.
const starterRecipeIds = ['r_pozione_cura', 'r_spiedino'];
