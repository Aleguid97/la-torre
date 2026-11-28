import 'dart:math';

import '../data/items.dart';
import '../data/materials.dart';
import '../data/races_classes.dart';
import '../data/recipes.dart';
import '../models/defs.dart';
import '../models/player.dart';
import '../models/rarity.dart';

// Crafting: si mettono materiali in una postazione e si prova.
// Conta il TIPO di materiale; quali materiali usi decide la rarità.
// Un tentativo sbagliato consuma comunque i materiali.

class CraftOutcome {
  final bool success;
  final RecipeDef? recipe;
  final GameItem? item;
  final bool newRecipe;
  final bool luckyUpgrade;
  final String message;

  const CraftOutcome({
    required this.success,
    required this.message,
    this.recipe,
    this.item,
    this.newRecipe = false,
    this.luckyUpgrade = false,
  });
}

/// Conta i materiali scelti per categoria.
Map<MaterialCategory, int> categoryCounts(Map<String, int> chosen) {
  final out = <MaterialCategory, int>{};
  chosen.forEach((id, qty) {
    final m = materialById(id);
    if (m == null || qty <= 0) return;
    out[m.category] = (out[m.category] ?? 0) + qty;
  });
  return out;
}

bool _sameRequirement(Map<MaterialCategory, int> a, Map<MaterialCategory, int> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}

/// Se [chosen] soddisfa [r], ritorna true. Prima si tolgono i materiali
/// precisi, poi il resto deve corrispondere esattamente ai tipi richiesti.
bool recipeMatches(RecipeDef r, Map<String, int> chosen) {
  final rest = Map<String, int>.from(chosen);
  for (final e in r.exact.entries) {
    final have = rest[e.key] ?? 0;
    if (have < e.value) return false;
    rest[e.key] = have - e.value;
  }
  rest.removeWhere((_, q) => q <= 0);
  return _sameRequirement(r.requirement, categoryCounts(rest));
}

/// La ricetta della postazione che corrisponde ai materiali scelti, se esiste.
/// Le ricette uniche hanno la precedenza su quelle generiche.
RecipeDef? matchRecipe(Station station, Map<String, int> chosen) {
  final candidates = recipes.where((r) => r.station == station).toList()
    ..sort((a, b) => (b.isUnique ? 1 : 0).compareTo(a.isUnique ? 1 : 0));
  for (final r in candidates) {
    if (recipeMatches(r, chosen)) return r;
  }
  return null;
}

/// Rarità di base: media delle rarità dei materiali, arrotondata per difetto.
Rarity baseRarity(Map<String, int> chosen) {
  var total = 0;
  var units = 0;
  chosen.forEach((id, qty) {
    final m = materialById(id);
    if (m == null || qty <= 0) return;
    total += m.rarity.index * qty;
    units += qty;
  });
  if (units == 0) return Rarity.comune;
  return Rarity.values[(total / units).floor()];
}

List<Elemento> _rollElements(Rarity rarity, Map<String, int> chosen, Random rng) {
  final count = rarity.effectCount;
  if (count == 0) return const [];
  final allowed =
      Elemento.values.where((e) => e.minRarity.index <= rarity.index).toList();

  // Gli elementi dei materiali usati hanno la precedenza.
  final weights = <Elemento, int>{};
  chosen.forEach((id, qty) {
    final el = materialById(id)?.element;
    if (el != null && allowed.contains(el)) {
      weights[el] = (weights[el] ?? 0) + qty;
    }
  });
  final fromMaterials = weights.keys.toList()
    ..sort((a, b) => weights[b]!.compareTo(weights[a]!));

  final result = <Elemento>[];
  for (final el in fromMaterials) {
    if (result.length >= count) break;
    result.add(el);
  }
  final rest = allowed.where((e) => !result.contains(e)).toList()..shuffle(rng);
  for (final el in rest) {
    if (result.length >= count) break;
    result.add(el);
  }
  return result;
}

/// Prova a creare un oggetto. Modifica [p]: consuma i materiali e,
/// se la combinazione è giusta, aggiunge l'oggetto e impara la ricetta.
CraftOutcome attemptCraft(
  PlayerCharacter p,
  Station station,
  Map<String, int> chosen,
  Random rng,
) {
  final clean = Map<String, int>.from(chosen)..removeWhere((_, q) => q <= 0);
  if (clean.isEmpty) {
    return const CraftOutcome(success: false, message: 'Metti almeno un materiale.');
  }
  for (final e in clean.entries) {
    if (p.materialCount(e.key) < e.value) {
      return const CraftOutcome(success: false, message: 'Non hai abbastanza materiali.');
    }
  }

  final recipe = matchRecipe(station, clean);
  clean.forEach((id, qty) => p.removeMaterial(id, qty));
  p.craftAttempts++;

  if (recipe == null) {
    return CraftOutcome(success: false, message: _failMessage(station, clean));
  }

  final template = itemTemplateFor(recipe);
  var lucky = false;
  Rarity rarity;
  List<Elemento> elements;
  final fixed = recipe.fixedRarity;
  if (fixed != null) {
    // Oggetto unico: rarità ed elementi sono sempre quelli.
    rarity = fixed;
    elements = recipe.fixedElements;
  } else {
    rarity = baseRarity(clean);
    if (rarity != Rarity.leggendario && rng.nextDouble() < 0.05) {
      rarity = rarity.next;
      lucky = true;
    }
    final race = raceById(p.raceId);
    if (station == Station.fucina &&
        rarity != Rarity.leggendario &&
        rng.nextDouble() < race.forgeBonus) {
      rarity = rarity.next;
      lucky = true;
    }
    elements = template.kind == ItemKind.arma
        ? _rollElements(rarity, clean, rng)
        : const <Elemento>[];
  }
  final item = GameItem(
    uid: newUid(),
    templateId: template.id,
    rarity: rarity,
    elements: elements,
  );
  p.addItem(item);
  p.craftSuccesses++;
  final isNew = p.knownRecipes.add(recipe.id);

  return CraftOutcome(
    success: true,
    recipe: recipe,
    item: item,
    newRecipe: isNew,
    luckyUpgrade: lucky,
    message: isNew
        ? 'Hai scoperto una nuova ricetta: ${template.name}!'
        : 'Hai creato: ${template.name}.',
  );
}

/// Messaggio di un tentativo fallito. Se i materiali erano vicini a una
/// ricetta unica, il fallimento lascia intendere che si era sulla buona strada.
String _failMessage(Station station, Map<String, int> chosen) {
  const lost = ' I materiali sono andati perduti.';
  final uniques = recipes.where((r) => r.station == station && r.isUnique);
  // Tutti i materiali preziosi giusti, ma il resto no.
  for (final r in uniques) {
    if (r.exact.entries.every((e) => (chosen[e.key] ?? 0) >= e.value)) {
      return 'I materiali preziosi vibrano all\'unisono: erano quelli giusti. '
          'È il resto a non tornare.$lost';
    }
  }
  // La stessa forma di una ricetta unica, ma con un materiale sbagliato.
  final counts = categoryCounts(chosen);
  for (final r in uniques) {
    final shape = <MaterialCategory, int>{...r.requirement};
    r.exact.forEach((id, q) {
      final c = materialById(id)?.category;
      if (c != null) shape[c] = (shape[c] ?? 0) + q;
    });
    if (_sameRequirement(shape, counts)) {
      return 'Per un attimo il metallo si piega come dovrebbe, poi si spezza: '
          'la forma era giusta, ma qualcosa non era all\'altezza.$lost';
    }
  }
  return 'Non succede niente di buono.$lost';
}

ItemTemplate itemTemplateFor(RecipeDef r) => templateById(r.outputId);

/// Proposta automatica di materiali per una ricetta conosciuta:
/// prima i materiali precisi, poi per i tipi usa i materiali meno rari,
/// per non sprecare quelli preziosi. Ritorna null se non bastano.
Map<String, int>? autoFill(PlayerCharacter p, RecipeDef r, {bool preferRare = false}) {
  final available = Map<String, int>.from(p.materials);
  final out = <String, int>{};
  for (final e in r.exact.entries) {
    final have = available[e.key] ?? 0;
    if (have < e.value) return null;
    available[e.key] = have - e.value;
    out[e.key] = e.value;
  }
  for (final req in r.requirement.entries) {
    final owned = available.entries
        .where((e) => materialById(e.key)?.category == req.key && e.value > 0)
        .toList()
      ..sort((a, b) {
        final ra = materialById(a.key)!.rarity.index;
        final rb = materialById(b.key)!.rarity.index;
        return preferRare ? rb.compareTo(ra) : ra.compareTo(rb);
      });
    var need = req.value;
    for (final e in owned) {
      if (need == 0) break;
      final take = min(need, e.value);
      out[e.key] = (out[e.key] ?? 0) + take;
      available[e.key] = e.value - take;
      need -= take;
    }
    if (need > 0) return null;
  }
  // Un autoFill generico non deve finire per creare per sbaglio un oggetto unico.
  final match = matchRecipe(r.station, out);
  if (match != null && match.id != r.id) return null;
  return out;
}
