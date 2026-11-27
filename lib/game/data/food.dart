import '../models/defs.dart';
import '../models/rarity.dart';

// Quanto cura il cibo, in percentuale della Vita massima.
// Cotto cura molto più del crudo; la carne più dei vegetali.
// La rarità aumenta la cura del 25% per ogni grado.

const Map<FoodOrigin, double> rawHeal = {
  FoodOrigin.animale: 0.10,
  FoodOrigin.vegetale: 0.06,
  FoodOrigin.misto: 0.08,
};

const Map<FoodOrigin, double> cookedHeal = {
  FoodOrigin.animale: 0.30,
  FoodOrigin.vegetale: 0.20,
  FoodOrigin.misto: 0.25,
};

double foodHealPercent({
  required bool cooked,
  required FoodOrigin origin,
  required Rarity rarity,
}) =>
    (cooked ? cookedHeal[origin]! : rawHeal[origin]!) * (1 + 0.25 * rarity.index);

/// Un materiale si può mangiare crudo se è carne o frutto.
FoodOrigin? rawFoodOrigin(MaterialDef m) => switch (m.category) {
      MaterialCategory.carne => FoodOrigin.animale,
      MaterialCategory.frutto => FoodOrigin.vegetale,
      _ => null,
    };

double? rawMaterialHeal(MaterialDef m) {
  final origin = rawFoodOrigin(m);
  if (origin == null) return null;
  return foodHealPercent(cooked: false, origin: origin, rarity: m.rarity);
}
