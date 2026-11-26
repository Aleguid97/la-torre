// Le cinque statistiche del gioco: Vita, Forza, Difesa, Agilità, Magia.

enum StatType { vita, forza, difesa, agilita, magia }

extension StatTypeInfo on StatType {
  String get label => switch (this) {
        StatType.vita => 'Vita',
        StatType.forza => 'Forza',
        StatType.difesa => 'Difesa',
        StatType.agilita => 'Agilità',
        StatType.magia => 'Magia',
      };

  String get short => switch (this) {
        StatType.vita => 'VIT',
        StatType.forza => 'FOR',
        StatType.difesa => 'DIF',
        StatType.agilita => 'AGI',
        StatType.magia => 'MAG',
      };
}

class Stats {
  final double vita;
  final double forza;
  final double difesa;
  final double agilita;
  final double magia;

  const Stats({
    this.vita = 0,
    this.forza = 0,
    this.difesa = 0,
    this.agilita = 0,
    this.magia = 0,
  });

  static const zero = Stats();

  double get(StatType t) => switch (t) {
        StatType.vita => vita,
        StatType.forza => forza,
        StatType.difesa => difesa,
        StatType.agilita => agilita,
        StatType.magia => magia,
      };

  Stats operator +(Stats o) => Stats(
        vita: vita + o.vita,
        forza: forza + o.forza,
        difesa: difesa + o.difesa,
        agilita: agilita + o.agilita,
        magia: magia + o.magia,
      );

  Stats operator *(double k) => Stats(
        vita: vita * k,
        forza: forza * k,
        difesa: difesa * k,
        agilita: agilita * k,
        magia: magia * k,
      );

  bool get isZero =>
      vita == 0 && forza == 0 && difesa == 0 && agilita == 0 && magia == 0;

  /// Descrizione compatta dei soli valori non nulli, es. "+3 FOR, +10 VIT".
  String describe() {
    final parts = <String>[];
    for (final t in StatType.values) {
      final v = get(t).round();
      if (v != 0) parts.add('${v > 0 ? '+' : ''}$v ${t.short}');
    }
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
        'vita': vita,
        'forza': forza,
        'difesa': difesa,
        'agilita': agilita,
        'magia': magia,
      };

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        vita: (j['vita'] as num? ?? 0).toDouble(),
        forza: (j['forza'] as num? ?? 0).toDouble(),
        difesa: (j['difesa'] as num? ?? 0).toDouble(),
        agilita: (j['agilita'] as num? ?? 0).toDouble(),
        magia: (j['magia'] as num? ?? 0).toDouble(),
      );
}
