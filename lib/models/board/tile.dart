import 'package:game_2048/utils/sequence.dart';


/// Represents single tile in [Board].
class BoardTile {
  final int id;
  final int exponent;
  final bool merged;
  final bool spawned;

  static final seq = intGenerator();

  BoardTile({
    int? id,
    required this.exponent,
    required this.merged,
    required this.spawned,
  }): id = id ?? BoardTile.seq();

  bool get isEmpty => exponent == 0;

  factory BoardTile.initial() => BoardTile(
    exponent: 0,
    merged: false,
    spawned: false,
  );

  factory BoardTile.copy(BoardTile other, {bool withId = false}) => BoardTile(
    id: withId ? other.id : null,
    exponent: other.exponent,
    merged: other.merged,
    spawned: other.spawned,
  );

  BoardTile copy({bool withId = false}) => BoardTile.copy(this, withId: withId);

  BoardTile copyWith({
    bool withId = false,
    int? exponent,
    bool? merged,
    bool? spawned,
  }) => BoardTile(
    id: withId ? id : null,
    exponent: exponent ?? this.exponent,
    merged: merged ?? this.merged,
    spawned: spawned ?? this.spawned,
  );

  @override
  bool operator ==(Object other) {
    if (other is! BoardTile) return false;
    if (identical(this, other)) return true;
    return exponent == other.exponent;
  }

  @override
  String toString() {
    final exponent = this.exponent.toString().padLeft(2, ' ');
    return 'BoardTile($exponent, merged=$merged, spawned=$spawned)';
  }

  @override
  int get hashCode => exponent.hashCode;
}
