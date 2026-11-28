import '../../models/defs.dart';
import '../../models/rarity.dart';

// Quale icona a pixel rappresenta ogni cosa del gioco.

String iconForCategory(MaterialCategory c) => c.name; // stesso nome della griglia

String iconForWeapon(WeaponCategory w) => w.name;

String iconForItem(ItemTemplate t) {
  final w = t.weaponCategory;
  if (w != null) return iconForWeapon(w);
  return switch (t.kind) {
    ItemKind.arma => 'spada',
    ItemKind.armatura => 'armatura',
    ItemKind.scudo => 'scudo',
    ItemKind.accessorio => 'amuleto',
    ItemKind.pozione => 'pozione',
    ItemKind.cibo => 'cibo',
    ItemKind.bomba => 'bomba',
  };
}

String iconForSlot(EquipSlot s) => switch (s) {
      EquipSlot.arma => 'spada',
      EquipSlot.armatura => 'armatura',
      EquipSlot.scudo => 'scudo',
      EquipSlot.accessorio => 'amuleto',
    };

String iconForElement(Elemento e) => e.name;

String iconForStatus(StatusType s) => switch (s) {
      StatusType.veleno => 'veleno',
      StatusType.bruciatura => 'fuoco',
      StatusType.stordito => 'scintilla',
      StatusType.difesaGiu => 'giu',
      StatusType.forzaSu => 'su',
      StatusType.riduzioneDanno => 'scudo_su',
      StatusType.schivata => 'vento',
      StatusType.scudoArcano => 'scudo_su',
      StatusType.rigenerazione => 'cuore',
      StatusType.precisioneGiu => 'occhio',
      StatusType.difesaSu => 'scudo_su',
    };

String iconForStation(Station s) => s.name; // fucina, alchimia, cucina

String iconForBiome(String biome) => switch (biome.toLowerCase()) {
      'prateria' => 'prateria',
      'foresta' => 'foresta',
      'palude' => 'palude',
      'caverne' => 'caverne',
      'rovine' => 'rovine',
      'tundra' => 'tundra',
      'vulcano' => 'vulcano',
      'giungla' => 'giungla',
      'cripta' => 'cripta',
      'cielo' => 'cielo',
      _ => 'torre',
    };

String sceneForBiome(String biome) => iconForBiome(biome) == 'torre' ? 'prateria' : iconForBiome(biome);

String iconForAchievement(String id) => switch (id) {
      'primo_sangue' || 'cacciatore' || 'sterminatore' => 'spada',
      'oltre_i_prati' || 'davanti_al_guardiano' => 'scale',
      'guardiano_caduto' || 'titano_caduto' => 'teschio',
      'sopra_le_nuvole' => 'cielo',
      'livello_5' || 'livello_10' || 'livello_25' => 'stella',
      'apprendista' || 'mastro_artigiano' => 'fucina',
      'intuito' => 'scintilla',
      'ricettario' => 'commissioni',
      'tocco_epico' || 'leggenda_forgiata' => 'stella',
      'arma_unica' => 'cristallo',
      'esploratore' => 'spedizioni',
      'uomo_di_fiducia' => 'commissioni',
      'buona_forchetta' => 'cibo',
      'tesoro' => 'moneta',
      _ => 'trofei',
    };
