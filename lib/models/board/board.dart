import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'state.dart';
import 'tile.dart';


/// 2048 Board stored as row major list of integers as exponenets of 2
class Board {
  final List<BoardTile> tiles;
  final int size;
  final int? seed;
  final math.Random random;
  final double rareChance;
  final int? maxValue;
  int _score;

  int get score => _score;

  Board.initial({
    this.size = 4,
    int? score,
    this.seed,
    math.Random? random,
    this.rareChance = 0.1,
    this.maxValue,
  })
    : assert(size >= 4),
      tiles = List.generate(size*size, (_) => BoardTile.initial()),
      _score = score ?? 0,
      random = random ?? math.Random(seed)
  {
    populate(2);
  }

  factory Board.copy(Board other) => Board.initial(
    size: other.size,
    seed: other.seed,
    random: other.random,
    rareChance: other.rareChance,
    score: other.score
  )..setFrom(other);

  factory Board.fromState(BoardState model) => Board.initial(
    size: model.size,
    score: model.score,
    rareChance: model.rareChance,
  )..setValues(model.exponents);

  /// Returns index of tile.
  int indexOf(int r, int c) => r * size + c;

  /// Returns highest exponent value in [BoardTile].
  int get highest {
    int high = tile(0).exponent;
    for (int i=1; i<size*size; i++) {
      if (tile(i).exponent > high) high = tile(i).exponent;
    }
    return 1 << high;
  }

  /// Provides the [BoardTile] at position.
  BoardTile tile(int r, [int? c]) => c == null ? tiles[r] : tiles[indexOf(r, c)];

  Board mergeLeft() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int r=0; r<size; r++) {
      final row = tiles.sublist(r*size, (r+1)*size);
      final (newRow, score) = merge(row);
      newBoard.setRow(r, newRow);
      isSame &= listEquals(row, newRow);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  Board mergeRight() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int r=0; r<size; r++) {
      final row = tiles.sublist(r*size, (r+1)*size).reversed.toList(growable: false);
      final (newRow, score) = merge(row);
      newBoard.setRow(r, newRow.reversed.toList(growable: false));
      isSame &= listEquals(row, newRow);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  Board mergeTop() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int c=0; c<size; c++) {
      final col = List.generate(size, (i) => i*size + c).map(tile).toList(growable: false);
      final (newCol, score) = merge(col);
      newBoard.setCol(c, newCol);
      isSame &= listEquals(col, newCol);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  Board mergeBottom() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int c=0; c<size; c++) {
      final col = List.generate(size, (i) => i*size + c).reversed.map(tile).toList(growable: false);
      final (newCol, score) = merge(col);
      newBoard.setCol(c, newCol.reversed.toList(growable: false));
      isSame &= listEquals(col, newCol);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  Board reset() => Board.initial(
    size: size,
    random: random,
    seed: seed,
    rareChance: rareChance,
  );

  /// Merges [oldTiles] to front and returns new tiles with points gained.
  (List<BoardTile>, int) merge(List<BoardTile> oldTiles) {
    int points = 0;
    List<BoardTile> newTiles = [];
    for (int i=0; i<oldTiles.length; i++) {

      if (oldTiles[i].isEmpty) continue;

      if (newTiles.isEmpty) {
        newTiles.add(oldTiles[i].copyWith(
          withId: true,
          merged: false,
          spawned: false,
        ));
        continue;
      }

      final lastTile = newTiles.last;
      if (lastTile.exponent == oldTiles[i].exponent && !lastTile.merged) {
        newTiles.last = newTiles.last.copyWith(
          withId: true,
          exponent: newTiles.last.exponent + 1,
          merged: true,
          spawned: false,
        );
        points += 1 << newTiles.last.exponent;
        continue;
      }

      newTiles.add(oldTiles[i].copyWith(
        withId: true,
        merged: false,
        spawned: false,
      ));
    }

    for (int i=newTiles.length; i<oldTiles.length; i++) {
      newTiles.add(BoardTile.initial());
    }

    return (newTiles, points);
  }

  /// Returns indicies where exponent is zero.
  List<int> _zeroExponents() => List
    .generate(size*size, (i) => i)
    .where((i) => tile(i).exponent == 0)
    .toList(growable: false);

  /// Choses random empty index where expoenent is zero and returns index with its value.
  (int, int) _spawn() {
    final zeros = _zeroExponents();
    final idx = zeros[random.nextInt(zeros.length)];
    final exponent = random.nextDouble() < rareChance ? 2 : 1;
    return (idx, exponent);
  }

  /// Assigns a random index and exponent given by [_spawn]. This method is unsafe as it
  /// assumes that [_spawn] works correctly.
  void populate([int count = 1]) {
    while (count > 0) {
      final (index, exponent) = _spawn();
      tiles[index] = tiles[index].copyWith(
        withId: false,
        exponent: exponent,
        spawned: true,
      );
      count--;
    }
  }

  /// Assigns [row] of the board with [rowTiles].
  void setRow(int row, List<BoardTile> rowTiles) {
    for (int c=0; c<size; c++) {
      final idx = indexOf(row, c);
      tiles[idx] = rowTiles[c].copy(withId: true);
    }
  }

  /// Assigns [col] of the board with [colTiles].
  void setCol(int col, List<BoardTile> colTiles) {
    for (int r=0; r<size; r++) {
      final idx = indexOf(r, col);
      tiles[idx] = colTiles[r].copy(withId: true);
    }
  }

  /// Assigns values from other board.
  void setFrom(Board other) {
    assert(size == other.size);
    for (int i = 0; i < size*size; i++) {
      tiles[i] = other.tiles[i].copy(withId: true);
    }
  }

  /// Checks if there is move possible.
  bool hasMove() => (
    !isSimilar(mergeLeft())
    || !isSimilar(mergeRight())
    || !isSimilar(mergeTop())
    || !isSimilar(mergeBottom())
  );

  /// Chckes if [other] board is similar to current one.
  bool isSimilar(Board other) {
    if (size != other.size) return false;

    for (int i=0; i<size*size; i++) {
      if (tile(i) != other.tile(i)) return false;
    }

    return true;
  }

  /// Sets exponent of tile from [exponents].
  void setValues(List<int> exponents) {
    final limit = math.min(exponents.length, size*size);
    for (int i=0; i<limit; i++) {
      tiles[i] = tiles[i].copyWith(exponent: exponents[i]);
    }
  }

  BoardState getState() => BoardState(
    exponents: tiles.map((t) => t.exponent).toList(),
    size: size,
    score: score,
    rareChance: rareChance,
    maxValue: maxValue,
  );

  bool get isEnd => highest == maxValue || !hasMove();

  bool? get winner => maxValue == null ? null : highest == maxValue;

  @override
  String toString() {
    return [
      'Board[$size]',
      ...List.generate(size, (row) => tiles.toString()),
    ].join('\n');
  }
}
