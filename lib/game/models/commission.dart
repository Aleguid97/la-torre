enum CommissionType { caccia, consegna, boss }

extension CommissionTypeInfo on CommissionType {
  String get label => switch (this) {
        CommissionType.caccia => 'Caccia',
        CommissionType.consegna => 'Consegna',
        CommissionType.boss => 'Boss',
      };
}

/// Una commissione dell'ufficio. Le fisse vengono dai dati,
/// le giornaliere vengono generate ogni giorno e salvate col personaggio.
class Commission {
  final String id;
  final String title;
  final String description;
  final CommissionType type;

  /// Id del mostro (caccia), del materiale (consegna) o numero del piano (boss).
  final String targetId;
  final int amount;
  final int rewardCoins;
  final Map<String, int> rewardMaterials;
  final String? rewardRecipeId;
  final int minFloor;
  final bool isDaily;

  const Commission({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetId,
    required this.amount,
    required this.rewardCoins,
    required this.minFloor,
    this.rewardMaterials = const {},
    this.rewardRecipeId,
    this.isDaily = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.name,
        'targetId': targetId,
        'amount': amount,
        'rewardCoins': rewardCoins,
        'rewardMaterials': rewardMaterials,
        'rewardRecipeId': rewardRecipeId,
        'minFloor': minFloor,
        'isDaily': isDaily,
      };

  factory Commission.fromJson(Map<String, dynamic> j) => Commission(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        type: CommissionType.values.byName(j['type'] as String),
        targetId: j['targetId'] as String,
        amount: j['amount'] as int,
        rewardCoins: j['rewardCoins'] as int,
        rewardMaterials: (j['rewardMaterials'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, v as int)),
        rewardRecipeId: j['rewardRecipeId'] as String?,
        minFloor: j['minFloor'] as int? ?? 1,
        isDaily: j['isDaily'] as bool? ?? false,
      );
}
