import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';


void main() {
  runApp(const My2048Game());
}

/// 2048 game board interface.
abstract interface class BoardState {

  // TODO: dimensions for NxN grid

  /// Get the value at given position.
  int entry(int r, int c);

  /// Know if there are no moves left.
  bool get isTerminal;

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
  final int? _seed;
  final math.Random _random;
  final double _chance;

  // TODO: support for NxN grid

  Board.initial({
    math.Random? random,
    int? seed,
    double? chance,
  })
    : _exponents = Uint8List(16),
      _random = random ?? math.Random(seed),
      _seed = seed,
      _chance = chance ?? 0.1 {
    populate(2);
  }

  factory Board.copy(Board other) => Board.initial()..setFrom(other);

  /// Return index in storage.
  int index(int r, int c) => r * 4 + c;

  @override
  int entry(int r, int c) => _exponents[index(r, c)];

  @override
  int get score {
    int exponent = _exponents[0];
    for (int i=1; i<16; i++) {
      if (exponent < _exponents[i]) exponent = _exponents[i];
    }
    return math.pow(2, exponent).toInt();
  }

  @override
  bool get isTerminal => score == 2048 ? true : !hasMove();

  @override
  Board mergeLeft() {
    final r0 = Uint8List.fromList([ arg0,  arg1,  arg2,  arg3]);
    final r1 = Uint8List.fromList([ arg4,  arg5,  arg6,  arg7]);
    final r2 = Uint8List.fromList([ arg8,  arg9, arg10, arg11]);
    final r3 = Uint8List.fromList([arg12, arg13, arg14, arg15]);

    final nr0 = _merge(r0);
    final nr1 = _merge(r1);
    final nr2 = _merge(r2);
    final nr3 = _merge(r3);

    final isSame = (
         listEquals(r0, nr0)
      && listEquals(r1, nr1)
      && listEquals(r2, nr2)
      && listEquals(r3, nr3)
    );

    return Board.copy(this)
      ..setRow(0, nr0)
      ..setRow(1, nr1)
      ..setRow(2, nr2)
      ..setRow(3, nr3)
      ..populate(isSame ? 0 : 1);
  }

  @override
  Board mergeRight() {
    final r0 = Uint8List.fromList([ arg3,  arg2,  arg1,  arg0]);
    final r1 = Uint8List.fromList([ arg7,  arg6,  arg5,  arg4]);
    final r2 = Uint8List.fromList([arg11, arg10,  arg9,  arg8]);
    final r3 = Uint8List.fromList([arg15, arg14, arg13, arg12]);

    final nr0 = _merge(r0);
    final nr1 = _merge(r1);
    final nr2 = _merge(r2);
    final nr3 = _merge(r3);

    final isSame = (
         listEquals(r0, nr0)
      && listEquals(r1, nr1)
      && listEquals(r2, nr2)
      && listEquals(r3, nr3)
    );

    return Board.copy(this)
      ..setRow(0, nr0.reversed.toList())
      ..setRow(1, nr1.reversed.toList())
      ..setRow(2, nr2.reversed.toList())
      ..setRow(3, nr3.reversed.toList())
      ..populate(isSame ? 0 : 1);
  }

  @override
  Board mergeTop() {
    final c0 = Uint8List.fromList([arg0, arg4,  arg8, arg12]);
    final c1 = Uint8List.fromList([arg1, arg5,  arg9, arg13]);
    final c2 = Uint8List.fromList([arg2, arg6, arg10, arg14]);
    final c3 = Uint8List.fromList([arg3, arg7, arg11, arg15]);

    final nc0 = _merge(c0);
    final nc1 = _merge(c1);
    final nc2 = _merge(c2);
    final nc3 = _merge(c3);

    final isSame = (
         listEquals(c0, nc0)
      && listEquals(c1, nc1)
      && listEquals(c2, nc2)
      && listEquals(c3, nc3)
    );

    return Board.copy(this)
      ..setCol(0, nc0)
      ..setCol(1, nc1)
      ..setCol(2, nc2)
      ..setCol(3, nc3)
      ..populate(isSame ? 0 : 1);
  }

  @override
  Board mergeBottom() {
    final c0 = Uint8List.fromList([arg12,  arg8, arg4, arg0]);
    final c1 = Uint8List.fromList([arg13,  arg9, arg5, arg1]);
    final c2 = Uint8List.fromList([arg14, arg10, arg6, arg2]);
    final c3 = Uint8List.fromList([arg15, arg11, arg7, arg3]);

    final nc0 = _merge(c0);
    final nc1 = _merge(c1);
    final nc2 = _merge(c2);
    final nc3 = _merge(c3);

    final isSame = (
         listEquals(c0, nc0)
      && listEquals(c1, nc1)
      && listEquals(c2, nc2)
      && listEquals(c3, nc3)
    );

    return Board.copy(this)
      ..setCol(0, nc0.reversed.toList())
      ..setCol(1, nc1.reversed.toList())
      ..setCol(2, nc2.reversed.toList())
      ..setCol(3, nc3.reversed.toList())
      ..populate(isSame ? 0 : 1);
  }

  @override
  Board reset() => Board.initial(
    random: _random,
    seed: _seed,
    chance: _chance,
  );

  /// Merges similar values to front.
  Uint8List _merge(Uint8List exponents) {
    final nonZeros = exponents.where((v) => v != 0).toList();
    for (int i=0; i<nonZeros.length; i++) {
      if (i+1 >= nonZeros.length) break;
      if (nonZeros[i] == nonZeros[i+1] && nonZeros[i] != 0) {
        nonZeros[i] += 1;
        nonZeros[i+1] = 0;
      }
    }
    final merged = nonZeros.where((v) => v != 0).toList();
    final extra = List.generate(exponents.length-merged.length, (_) => 0);
    return Uint8List.fromList([...merged, ...extra]);
  }

  /// Returns indicies where exponent is zero.
  List<int> zeroExponents() => List
    .generate(16, (i) => i)
    .where((i) => _exponents[i] == 0)
    .toList(growable: false);

  /// Choses random empty index where expoenent is zero and returns index with its value.
  (int, int) spawn() {
    final zeros = zeroExponents();
    final idx = zeros[_random.nextInt(zeros.length)];
    final exponent = _random.nextDouble() < _chance ? 2 : 1;
    return (idx, exponent);
  }


  /// Spawns a random exponent at position given by [spawn]
  void populate([int count = 1]) {
    while (count > 0) {
      final (index, exponent) = spawn();
      _exponents[index] = exponent;
      count--;
    }
  }

  /// Assigns [row] of the board with [values]
  void setRow(int row, List<int> exponents) {
    _exponents[4 * row + 0] = exponents[0];
    _exponents[4 * row + 1] = exponents[1];
    _exponents[4 * row + 2] = exponents[2];
    _exponents[4 * row + 3] = exponents[3];
  }

  /// Assigns [col] of the board with [values]
  void setCol(int col, List<int> exponents) {
    _exponents[col +  0] = exponents[0];
    _exponents[col +  4] = exponents[1];
    _exponents[col +  8] = exponents[2];
    _exponents[col + 12] = exponents[3];
  }

  /// Assings value at given row & column.
  void setEntry(int r, int c, int exponent) {
    _exponents[index(r, c)] = exponent;
  }

  /// Assigns values from other board.
  void setFrom(Board other) {
    for (int i = 0; i < 16; i++) {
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
  bool isSimilar(Board other) => (
       arg0  == other.arg0
    && arg1  == other.arg1
    && arg2  == other.arg2
    && arg3  == other.arg3
    && arg4  == other.arg4
    && arg5  == other.arg5
    && arg6  == other.arg6
    && arg7  == other.arg7
    && arg8  == other.arg8
    && arg9  == other.arg9
    && arg10 == other.arg10
    && arg11 == other.arg11
    && arg12 == other.arg12
    && arg13 == other.arg13
    && arg14 == other.arg14
    && arg15 == other.arg15
  );


  int get arg0  => _exponents[0];
  int get arg1  => _exponents[1];
  int get arg2  => _exponents[2];
  int get arg3  => _exponents[3];
  int get arg4  => _exponents[4];
  int get arg5  => _exponents[5];
  int get arg6  => _exponents[6];
  int get arg7  => _exponents[7];
  int get arg8  => _exponents[8];
  int get arg9  => _exponents[9];
  int get arg10 => _exponents[10];
  int get arg11 => _exponents[11];
  int get arg12 => _exponents[12];
  int get arg13 => _exponents[13];
  int get arg14 => _exponents[14];
  int get arg15 => _exponents[15];

  @override
  String toString() {
    return "[$arg0, $arg1, $arg2, $arg3]\n[$arg4, $arg5, $arg6, $arg7]\n[$arg8, $arg9, $arg10, $arg11]\n[$arg12, $arg13, $arg14, $arg15]";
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

  bool _finished() {
    if (_board.isTerminal) return true;
    return _board.score == highscore;
  }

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
          itemCount: 16,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          padding: EdgeInsets.zero,
          itemBuilder: (_, i) {
            final r = i ~/ 4;
            final c = i % 4;
            final exp = _board.entry(r, c);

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
