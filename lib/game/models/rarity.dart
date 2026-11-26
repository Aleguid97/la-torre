import 'package:flutter/material.dart';

/// Cinque rarità, valide per materiali e oggetti creati.
enum Rarity { comune, nonComune, raro, epico, leggendario }

extension RarityInfo on Rarity {
  String get label => switch (this) {
        Rarity.comune => 'Comune',
        Rarity.nonComune => 'Non comune',
        Rarity.raro => 'Raro',
        Rarity.epico => 'Epico',
        Rarity.leggendario => 'Leggendario',
      };

  Color get color => switch (this) {
        Rarity.comune => const Color(0xFFB8B2A7),
        Rarity.nonComune => const Color(0xFF6CC56F),
        Rarity.raro => const Color(0xFF4FA3E8),
        Rarity.epico => const Color(0xFFB26BE8),
        Rarity.leggendario => const Color(0xFFF2A93B),
      };

  /// Bonus all'attacco (armi) o alla difesa (armature e scudi).
  int get bonus => switch (this) {
        Rarity.comune => 1,
        Rarity.nonComune => 3,
        Rarity.raro => 3,
        Rarity.epico => 5,
        Rarity.leggendario => 10,
      };

  /// Quanti effetti elementali riceve un'arma di questa rarità.
  int get effectCount => switch (this) {
        Rarity.comune || Rarity.nonComune => 0,
        Rarity.raro || Rarity.epico => 1,
        Rarity.leggendario => 2,
      };

  /// Moltiplicatore sul valore di vendita.
  double get valueMultiplier => switch (this) {
        Rarity.comune => 1,
        Rarity.nonComune => 2.5,
        Rarity.raro => 6,
        Rarity.epico => 15,
        Rarity.leggendario => 40,
      };

  Rarity get next =>
      index + 1 < Rarity.values.length ? Rarity.values[index + 1] : this;
}

/// Effetti elementali delle armi.
enum Elemento { fuoco, gelo, veleno, fulmine, vampiro }

extension ElementoInfo on Elemento {
  String get label => switch (this) {
        Elemento.fuoco => 'Fuoco',
        Elemento.gelo => 'Gelo',
        Elemento.veleno => 'Veleno',
        Elemento.fulmine => 'Fulmine',
        Elemento.vampiro => 'Vampirismo',
      };

  String get description => switch (this) {
        Elemento.fuoco => 'Può bruciare il nemico per 3 turni.',
        Elemento.gelo => 'Può congelare il nemico, che salta un turno.',
        Elemento.veleno => 'Può avvelenare il nemico per 3 turni.',
        Elemento.fulmine => 'Può scaricare un secondo colpo.',
        Elemento.vampiro => 'Recupera Vita pari a parte del danno inflitto.',
      };

  Color get color => switch (this) {
        Elemento.fuoco => const Color(0xFFE8613B),
        Elemento.gelo => const Color(0xFF7FD3F0),
        Elemento.veleno => const Color(0xFF8BC34A),
        Elemento.fulmine => const Color(0xFFFFE066),
        Elemento.vampiro => const Color(0xFFC2185B),
      };

  IconData get icon => switch (this) {
        Elemento.fuoco => Icons.local_fire_department,
        Elemento.gelo => Icons.ac_unit,
        Elemento.veleno => Icons.science,
        Elemento.fulmine => Icons.bolt,
        Elemento.vampiro => Icons.water_drop,
      };

  /// Rarità minima a cui l'elemento può comparire.
  Rarity get minRarity => switch (this) {
        Elemento.fuoco || Elemento.gelo || Elemento.veleno => Rarity.raro,
        Elemento.fulmine || Elemento.vampiro => Rarity.epico,
      };
}
