import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';


void main() {
  runApp(const My2048Game());
}

/// 2048 game board interface.
abstract interface class BoardState {

  /// Provides the size of the board.
  int get size;

  /// Get the value at given position.
  int entry(int r, int c);

  /// Provides the score.
  int get score;

  /// Merge tiles towards left.
  BoardState mergeLeft();

  /// Merge tiles towards right.
  BoardState mergeRight();

  /// Merge tiles towards top.
  BoardState mergeTop();

  /// Merge tiles towards bottom.
  BoardState mergeBottom();

  /// Reset the board state.
  BoardState reset();
}

/// 2048 Board stored as list(row major) of integers as exponenets of 2
class Board implements BoardState {
  final Uint8List _exponents;
  final int _size;
  final int? _seed;
  final math.Random _random;
  final double _chance;

  Board.initial({
    int size = 4,
    int? seed,
    math.Random? random,
    double? chance,
  })
    : assert(size >= 4),
      _size = size,
      _exponents = Uint8List(size*size),
      _seed = seed,
      _random = random ?? math.Random(seed),
      _chance = chance ?? 0.1 {
    populate(2);
  }

  factory Board.copy(Board other) => Board.initial(
    size: other.size,
    seed: other._seed,
    random: other._random,
    chance: other._chance,
  )..setFrom(other);

  /// Return index in storage.
  int index(int r, int c) => r * size + c;

  @override
  int get size => _size;

  @override
  int entry(int r, int c) => _exponents[index(r, c)];

  /// Provides the argument at given [index].
  int arg(int index) => _exponents[index];

  @override
  int get score {
    int exponent = _exponents[0];
    for (int i=1; i<size*size; i++) {
      if (exponent < _exponents[i]) exponent = _exponents[i];
    }
    return math.pow(2, exponent).toInt();
  }

  @override
  Board mergeLeft() {
    final newBoard = Board.copy(this);
    bool isSame = true;

    for (int r=0; r<size; r++) {
      final row = _exponents.sublist(r*size, (r+1)*size);
      final newRow = _merge(row);
      isSame &= listEquals(row, newRow);
      newBoard.setRow(r, newRow);
    }

    if (!isSame) newBoard.populate();
    return newBoard;
  }

  @override
  Board mergeRight() {
    final newBoard = Board.copy(this);
    bool isSame = true;

    for (int r=0; r<size; r++) {
      final row = Uint8List.fromList(
        _exponents
          .sublist(r*size, (r+1)*size)
          .reversed
          .toList(growable: false)
      );
      final newRow = _merge(row);
      isSame &= listEquals(row, newRow);
      newBoard.setRow(r, newRow.reversed.toList(growable: false));
    }

    if (!isSame) newBoard.populate();
    return newBoard;
  }

  @override
  Board mergeTop() {
    final newBoard = Board.copy(this);
    bool isSame = true;

    for (int c=0; c<size; c++) {
      final col = Uint8List.fromList(
        List
          .generate(size, (i) => i*size + c)
          .map(arg)
          .toList(growable: false)
      );
      final newCol = _merge(col);
      isSame &= listEquals(col, newCol);
      newBoard.setCol(c, newCol);
    }

    if (!isSame) newBoard.populate();
    return newBoard;
  }

  @override
  Board mergeBottom() {
    final newBoard = Board.copy(this);
    bool isSame = true;

    for (int c=0; c<size; c++) {
      final col = Uint8List.fromList(
        List
          .generate(size, (i) => i*size + c)
          .reversed
          .map(arg)
          .toList(growable: false)
      );
      final newCol = _merge(col);
      isSame &= listEquals(col, newCol);
      newBoard.setCol(c, newCol.reversed.toList(growable: false));
    }

    if (!isSame) newBoard.populate();
    return newBoard;
  }

  @override
  Board reset() => Board.initial(
    size: size,
    random: _random,
    seed: _seed,
    chance: _chance,
  );

  /// Merges similar exponents to front.
  Uint8List _merge(Uint8List exponents) {
    final nonZeros = exponents.where((v) => v != 0).toList();
    for (int i=0; i<nonZeros.length; i++) {
      if (i+1 >= nonZeros.length) break;
      if (nonZeros[i] == nonZeros[i+1] && nonZeros[i] != 0) {
        nonZeros[i]++;
        nonZeros.removeAt(i + 1);
      }
    }
    final merged = nonZeros.where((v) => v != 0).toList();
    final extra = List.generate(exponents.length-merged.length, (_) => 0);
    return Uint8List.fromList([...merged, ...extra]);
  }

  /// Returns indicies where exponent is zero.
  List<int> _zeroExponents() => List
    .generate(size*size, (i) => i)
    .where((i) => _exponents[i] == 0)
    .toList(growable: false);

  /// Choses random empty index where expoenent is zero and returns index with its value.
  (int, int) _spawn() {
    final zeros = _zeroExponents();
    final idx = zeros[_random.nextInt(zeros.length)];
    final exponent = _random.nextDouble() < _chance ? 2 : 1;
    return (idx, exponent);
  }


  /// Assigns a random index and exponent given by [_spawn]. This method is unsafe as it
  /// assumes that [_spawn] works correctly
  void populate([int count = 1]) {
    while (count > 0) {
      final (index, exponent) = _spawn();
      _exponents[index] = exponent;
      count--;
    }
  }

  /// Assigns [row] of the board with [exponents]
  void setRow(int row, List<int> exponents) {
    for (int c=0; c<size; c++) {
      _exponents[size * row + c] = exponents[c];
    }
  }

  /// Assigns [col] of the board with [exponents]
  void setCol(int col, List<int> exponents) {
    for (int r=0; r<size; r++) {
      _exponents[size * r + col] = exponents[r];
    }
  }

  /// Assings value at given row & column.
  void setEntry(int r, int c, int exponent) {
    _exponents[index(r, c)] = exponent;
  }

  /// Assigns values from other board.
  void setFrom(Board other) {
    assert(size == other.size);
    for (int i = 0; i < size*size; i++) {
      _exponents[i] = other._exponents[i];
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
      if (arg(i) != other.arg(i)) return false;
    }

    return true;
  }

  @override
  String toString() {
    return "Board[$size](${_exponents.toString()})";
  }
}


class My2048Game extends StatefulWidget {
  const My2048Game({
    super.key,
    this.highestValue = 11,
  });

  final int highestValue;

  @override
  State<My2048Game> createState() => _My2048GameState();
}

class _My2048GameState extends State<My2048Game> {
  late Board _board;
  late int? highscore;

  @override
  void initState() {
    super.initState();
    _board = Board.initial();
    highscore = 1 << widget.highestValue;
  }

  bool _finished() => _board.score == highscore || !_board.hasMove();

  bool? winner() => highscore == null ? null : _board.score == highscore;

  void _swipe(Axis axis, DragEndDetails details) {
    if (details.primaryVelocity == null || details.primaryVelocity!.abs() < 10.0) return;
    final isPos = details.primaryVelocity! > 0;
    _merge(axis, isPos);
  }

  void _merge(Axis axis, bool isPos) {
    if (_finished()) return;
    final newBoard = (switch (axis) {
      Axis.horizontal => isPos ? _board.mergeRight() : _board.mergeLeft(),
      Axis.vertical => isPos ? _board.mergeBottom() : _board.mergeTop(),
    });

    if (newBoard.toString() != _board.toString()) {
      setState(() => _board = newBoard);
    }
  }

  void _reset() {
    setState(() {
      _board = _board.reset();
    });
  }

  Color _tileColor(int exp) => (switch (exp) {
     0 => const Color(0xFFCDC1B4),
     1 => const Color(0xFFE8E5DB),
     2 => const Color(0xFFEADFC8),
     3 => const Color(0xFFF2B07D),
     4 => const Color(0xFFED9B67),
     5 => const Color(0xFFEE7F63),
     6 => const Color(0xFFF26243),
     7 => const Color(0xFFEBD079),
     8 => const Color(0xFFF0CC6B),
     9 => const Color(0xFFEAC75A),
    10 => const Color(0xFFE4C557),
    11 => const Color(0xFFE8BE4D),
    _  => const Color(0xFF3C3A32),
  });

  String _label(int exp) => exp == 0 ? '' : '${1 << exp}';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFFAF8EF),
        body: Center(
          child: GestureDetector(
            onVerticalDragEnd: (details) => _swipe(Axis.vertical, details),
            onHorizontalDragEnd: (details) => _swipe(Axis.horizontal, details),
            child: Stack(
              children: [
                _buildBoard(),
                if (_finished()) _buildGameOver(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoard() {
    final size = _board.size;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFBBADA0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        width: 320,
        height: 320,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: size*size,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: size,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          padding: EdgeInsets.zero,
          itemBuilder: (_, index) {
            final exp = _board.arg(index);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _tileColor(exp),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _label(exp),
                style: TextStyle(
                  fontSize: exp >= 7 ? 18 : 24,
                  fontWeight: FontWeight.bold,
                  color: exp <= 2
                      ? const Color(0xFF776E65)
                      : Colors.white,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGameOver() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (switch(winner()) {
                    true => "You Won!",
                    false => "You Lost!",
                    _ => "Game Over",
                  }),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _reset,
                  child: const Text("Play Again"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
