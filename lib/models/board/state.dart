
/// Stores [Board] state.
class BoardState {
  final List<int> exponents;
  final int size;
  final int score;
  final double rareChance;
  final int? maxValue;

  BoardState({
    required this.exponents,
    required this.size,
    required this.score,
    required this.rareChance,
    required this.maxValue,
  });

  factory BoardState.fromJson(Map<String, dynamic> json) => BoardState(
    exponents: (json['exponents'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
    size: json['size'] as int,
    score: json['score'] as int,
    rareChance: (json['rareChance'] as num).toDouble(),
    maxValue: json['maxValue'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'exponents': exponents,
    'size': size,
    'score': score,
    'rareChance': rareChance,
    'maxValue': maxValue,
  };

  @override
  String toString() {
    return '$runtimeType($exponents, size-$size, score=$score, chance=$rareChance)';
  }
}
