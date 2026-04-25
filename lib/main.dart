import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Preferences.init();

  runApp(const AppRoot());
}


/// Font Families collection.
abstract class FontFamily {
  static const clearSans = 'ClearSans';
}

/// Custom theme extension for app.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {

  /// name of the theme.
  final String name;

  /// Color of the board.
  final Color board;

  /// Color for empty tile.
  final Color tile;

  /// Color for non-empty tile. 0 key is used a fallback for missing key.
  final Map<int, Color> tiles;

  /// Color for non-empty tile text. 0 key is used a fallback for missing key.
  final Map<int, Color> tilesText;

  const AppThemeExtension({
    required this.name,
    required this.board,
    required this.tile,
    required this.tiles,
    required this.tilesText,
  });

  @override
  AppThemeExtension copyWith({
    String? name,
    Color? board,
    Color? tile,
    Map<int, Color>? tiles,
    Map<int, Color>? tilesText,
  }) {
    return AppThemeExtension(
      name: name ?? this.name,
      board: board ?? this.board,
      tile: tile ?? this.tile,
      tiles: { ...this.tiles, ...?tiles },
      tilesText: { ...this.tilesText, ...?tilesText },
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      name: 'Lerp $name -> ${other.name}',
      board: Color.lerp(board, other.board, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      tiles: Map.fromEntries(tiles.map((key, value) {
        final newValue = Color.lerp(value, other.tiles[key]!, t)!;
        return MapEntry(key, newValue);
      }).entries),
      tilesText: Map.fromEntries(tiles.map((key, value) {
        final newValue = Color.lerp(value, other.tilesText[key]!, t)!;
        return MapEntry(key, newValue);
      }).entries),
    );
  }

  /// Provides the tile color with [exponent].
  Color getTileColor(int exponent) => exponent == 0 ? tile : tiles[exponent] ?? tiles[0]!;

  /// Provides the tile text color with [exponent].
  Color getTileTextColor(int exponent) =>  tilesText[exponent] ?? tilesText[0]!;
}


/// Collection of themes in app.
class AppThemes {

  // Theme names
  static const defaultTheme = 'Default';
  static const catppuccinLatteTheme = 'Catppuccin Latte';
  static const catppuccinMochaTheme = 'Catppuccin Mocha';

  /// Provides list of themes with its data.
  static final Map<String, ThemeData> themes = {
    defaultTheme: defaultThemeData,
    catppuccinLatteTheme: catppuccinLatteThemeData,
    catppuccinMochaTheme: catppuccinMochaThemeData,
  };

  /// Make sure theme is present.
  static ThemeData get(String name) => themes[name]!;

  static final ThemeData defaultThemeData = ThemeData(
    brightness: Brightness.light,
    fontFamily: FontFamily.clearSans,
    colorScheme: ColorScheme.light(
      surface: Color(0xFFFAF8EF),
      surfaceContainer: Color(0xFFEDE0C8),
      surfaceContainerHigh: Color(0xFFCDC1B4),
      primary: Color(0xFF8F7A66),
      onPrimary: Color(0xFFF9F6F2),
      onSurface: Color(0xFF776E65),
      inverseSurface: Color(0xFF3C3A32),
      onInverseSurface: Color(0xFFF9F6F2),
      scrim: Color(0xFF000000),
    ),
    scaffoldBackgroundColor: Color(0xFFFAF8EF),
    extensions: [
      AppThemeExtension(
        name: defaultTheme,
        board: Color(0xFFBBADA0),
        tile: Color(0xFFCDC1B4),
        tiles: {
          00: Color(0xFF3A3A3A),
          01: Color(0xFFEEE4DA),
          02: Color(0xFFEDE0C8),
          03: Color(0xFFF2B179),
          04: Color(0xFFF59563),
          05: Color(0xFFF67C5F),
          06: Color(0xFFF65E3B),
          07: Color(0xFFEDCF72),
          08: Color(0xFFEDCC61),
          09: Color(0xFFEDC850),
          10: Color(0xFFEDC53F),
          11: Color(0xFFEDC22E),
          12: Color(0xFF3C3A32),
        },
        tilesText: {
          00: Color(0xFFf9f6f2),
          01: Color(0xFF776e65),
          02: Color(0xFF776e65),
          03: Color(0xFF776e65),
          04: Color(0xFF776e65),
          05: Color(0xFFf9f6f2),
          06: Color(0xFFf9f6f2),
          07: Color(0xFFf9f6f2),
          08: Color(0xFFf9f6f2),
          09: Color(0xFFf9f6f2),
          10: Color(0xFFf9f6f2),
          11: Color(0xFFf9f6f2),
          12: Color(0xFFf9f6f2),
        },
      ),
    ],
  );

  static final ThemeData catppuccinLatteThemeData = ThemeData(
    brightness: Brightness.light,
    fontFamily: FontFamily.clearSans,
    colorScheme: const ColorScheme.light(
      surface: Color(0xFFEFF1F5),
      surfaceContainer: Color(0xFFE6E9EF),
      surfaceContainerHigh: Color(0xFFCCD0DA),
      primary: Color(0xFFBCC0CC),
      onPrimary: Color(0xFF4C4F69),
      onSurface: Color(0xFF4C4F69),
      onSurfaceVariant: Color(0xFF6C6F85),
      inverseSurface: Color(0xFF4C4F69),
      onInverseSurface: Color(0xFFEFF1F5),
      scrim: Color(0xFF000000),
    ),
    scaffoldBackgroundColor: const Color(0xFFEFF1F5),
    extensions: [
      AppThemeExtension(
        name: catppuccinLatteTheme,
        board: const Color(0xFFE6E9EF),
        tile: const Color(0xFFCCD0DA),
        tiles: {
          00: Color(0xFFBCC0CC),
          01: Color(0xFFBCC0CC),
          02: Color(0xFFACB0BE),
          03: Color(0xFF1E66F5),
          04: Color(0xFF209FB5),
          05: Color(0xFF179299),
          06: Color(0xFF40A02B),
          07: Color(0xFFDF8E1D),
          08: Color(0xFFFE640B),
          09: Color(0xFFD20F39),
          10: Color(0xFFE64553),
          11: Color(0xFF8839EF),
          12: Color(0xFFEA76CB),
        },
        tilesText: {
          00: Color(0xFF4C4F69),
          01: Color(0xFF4C4F69),
          02: Color(0xFF4C4F69),
          03: Color(0xFFEFF1F5),
          04: Color(0xFFEFF1F5),
          05: Color(0xFFEFF1F5),
          06: Color(0xFFEFF1F5),
          07: Color(0xFFEFF1F5),
          08: Color(0xFFEFF1F5),
          09: Color(0xFFEFF1F5),
          10: Color(0xFFEFF1F5),
          11: Color(0xFFEFF1F5),
          12: Color(0xFFEFF1F5),
        },
      ),
    ],
  );

  static final ThemeData catppuccinMochaThemeData = ThemeData(
    brightness: Brightness.dark,
    fontFamily: FontFamily.clearSans,
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF1E1E2E),
      surfaceContainer: Color(0xFF313244),
      surfaceContainerHigh: Color(0xFF45475A),
      primary: Color(0xFF585B70),
      onPrimary: Color(0xFFCDD6F4),
      onSurface: Color(0xFFCDD6F4),
      onSurfaceVariant: Color(0xFFBAC2DE),
      inverseSurface: Color(0xFF181825),
      onInverseSurface: Color(0xFFCDD6F4),
      scrim: Color(0xFF000000),
    ),
    scaffoldBackgroundColor: const Color(0xFF1E1E2E),
    extensions: [
      AppThemeExtension(
        name: catppuccinMochaTheme,
        board: const Color(0xFF313244),
        tile: const Color(0xFF45475A),
        tiles: {
          00: Color(0xFF585B70),
          01: Color(0xFF585B70),
          02: Color(0xFF6C7086),
          03: Color(0xFF89B4FA),
          04: Color(0xFF74C7EC),
          05: Color(0xFF94E2D5),
          06: Color(0xFFA6E3A1),
          07: Color(0xFFF9E2AF),
          08: Color(0xFFFAB387),
          09: Color(0xFFEBA0AC),
          10: Color(0xFFF38BA8),
          11: Color(0xFFCBA6F7),
          12: Color(0xFFF2CDCD),
        },
        tilesText: {
          00: Color(0xFFCDD6F4),
          01: Color(0xFFCDD6F4),
          02: Color(0xFFCDD6F4),
          03: Color(0xFF1E1E2E),
          04: Color(0xFF1E1E2E),
          05: Color(0xFF1E1E2E),
          06: Color(0xFF1E1E2E),
          07: Color(0xFF1E1E2E),
          08: Color(0xFF1E1E2E),
          09: Color(0xFF1E1E2E),
          10: Color(0xFF1E1E2E),
          11: Color(0xFF1E1E2E),
          12: Color(0xFF1E1E2E),
        },
      ),
    ],
  );
}


/// 2048 game board interface.
abstract interface class BoardState {

  /// Provides the size of the board.
  int get size;

  /// Provides the score.
  int get score;

  /// Provides the highest value in board.
  int get highest;

  /// Get the value at given position.
  int entry(int r, int c);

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


/// Stores the state of board.
class BoardStateModel {
  final List<int> exponents;
  final int size;
  final int score;
  final double chance;
  final int? maxValue;

  BoardStateModel({
    required this.exponents,
    required this.size,
    required this.score,
    required this.chance,
    required this.maxValue,
  });

  factory BoardStateModel.fromJson(Map<String, dynamic> json) => BoardStateModel(
    exponents: (json['exponents'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
    size: json['size'] as int,
    score: json['score'] as int,
    chance: json['chance'] as double,
    maxValue: json['maxValue'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'exponents': exponents,
    'size': size,
    'score': score,
    'chance': chance,
    'maxValue': maxValue,
  };

  @override
  String toString() {
    return '$runtimeType($exponents, size-$size, score=$score, chance=$chance)';
  }
}

/// 2048 Board stored as row major list of integers as exponenets of 2
class Board implements BoardState {
  final Uint8List _exponents;
  final int _size;
  final int? _seed;
  final math.Random _random;
  final double _chance;
  final int? _maxValue;
  int _score;

  Board.initial({
    int size = 4,
    int? score,
    int? seed,
    math.Random? random,
    double? chance,
    int? maxValue,
  })
    : assert(size >= 4),
      _size = size,
      _exponents = Uint8List(size*size),
      _maxValue = maxValue,
      _score = score ?? 0,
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
    score: other.score
  )..setFrom(other);

  factory Board.fromModel(BoardStateModel model) => Board.initial(
    size: model.size,
    score: model.score,
    chance: model.chance,
  )..setValues(model.exponents);

  /// Return index in storage.
  int index(int r, int c) => r * size + c;

  @override
  int get size => _size;

  int? get maxValue => _maxValue;

  @override
  int get score => _score;

  @override
  int get highest {
    int high = arg(0);
    for (int i=1; i<size*size; i++) {
      if (arg(i) > high) high = arg(i);
    }
    return 1 << high;
  }

  @override
  int entry(int r, int c) => _exponents[index(r, c)];

  /// Provides the argument at given [index].
  int arg(int index) => _exponents[index];

  @override
  Board mergeLeft() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int r=0; r<size; r++) {
      final row = _exponents.sublist(r*size, (r+1)*size);
      final (newRow, score) = _merge(row);
      newBoard.setRow(r, newRow);
      isSame &= listEquals(row, newRow);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  @override
  Board mergeRight() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int r=0; r<size; r++) {
      final row = Uint8List.fromList(
        _exponents
          .sublist(r*size, (r+1)*size)
          .reversed
          .toList(growable: false)
      );
      final (newRow, score) = _merge(row);
      newBoard.setRow(r, newRow.reversed.toList(growable: false));
      isSame &= listEquals(row, newRow);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  @override
  Board mergeTop() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int c=0; c<size; c++) {
      final col = Uint8List.fromList(
        List
          .generate(size, (i) => i*size + c)
          .map(arg)
          .toList(growable: false)
      );
      final (newCol, score) = _merge(col);
      newBoard.setCol(c, newCol);
      isSame &= listEquals(col, newCol);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  @override
  Board mergeBottom() {
    final newBoard = Board.copy(this);
    bool isSame = true;
    int totalScore = score;

    for (int c=0; c<size; c++) {
      final col = Uint8List.fromList(
        List
          .generate(size, (i) => i*size + c)
          .reversed
          .map(arg)
          .toList(growable: false)
      );
      final (newCol, score) = _merge(col);
      newBoard.setCol(c, newCol.reversed.toList(growable: false));
      isSame &= listEquals(col, newCol);
      totalScore += score;
    }

    if (!isSame) newBoard.populate();
    newBoard._score = totalScore;
    return newBoard;
  }

  @override
  Board reset() => Board.initial(
    size: size,
    random: _random,
    seed: _seed,
    chance: _chance,
  );

  /// Merges similar exponents to front and returns new list with points gained.
  (Uint8List, int) _merge(Uint8List exponents) {
    int points = 0;
    final nonZeros = exponents.where((v) => v != 0).toList();
    for (int i=0; i<nonZeros.length; i++) {
      if (i+1 >= nonZeros.length) break;
      if (nonZeros[i] == nonZeros[i+1] && nonZeros[i] != 0) {
        nonZeros[i]++;
        points += 1 << nonZeros[i];
        nonZeros.removeAt(i + 1);
      }
    }
    final merged = nonZeros.where((v) => v != 0).toList();
    final extra = List.generate(exponents.length-merged.length, (_) => 0);
    return (Uint8List.fromList([...merged, ...extra]), points);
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

  void setValues(List<int> exponents) {
    final limit = math.min(exponents.length, size*size);
    for (int i=0; i<limit; i++) {
      _exponents[i] = exponents[i];
    }
  }

  BoardStateModel getState() => BoardStateModel(
    exponents: _exponents.toList(),
    size: size,
    score: score,
    chance: _chance,
    maxValue: maxValue,
  );

  bool get isEnd => highest == maxValue || !hasMove();

  bool? get winner => maxValue == null ? null : highest == maxValue;

  @override
  String toString() {
    return "Board[$size](${_exponents.toString()})";
  }
}

/// A controller to update the app theme.
class ThemeController extends ChangeNotifier {

  ThemeData _themeData;

  ThemeController(this._themeData);

  /// provides active theme data.
  ThemeData get theme => _themeData;

  /// Updates the material theme data.
  void updateTheme(ThemeData themeData) {
    _themeData = themeData;
    notifyListeners();
  }
}


/// Helper widget that allows to update theme by any child widget.
class AppThemeNotifier extends InheritedNotifier<ThemeController> {
  const AppThemeNotifier({
    super.key,
    required ThemeController super.notifier,
    required super.child,
  });

  static ThemeController of(BuildContext context) {
    final widget = context.dependOnInheritedWidgetOfExactType<AppThemeNotifier>();
    assert(widget != null && widget.notifier != null);
    return widget!.notifier!;
  }
}


/// Collection of app assets in one place.
abstract class AppAssets {
  static const _images = 'assets/images';

  static const appIcon = '$_images/appIcon.png';
}


class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  ThemeController? _themeController;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final themeName = Preferences.getString(Pref.theme) ?? AppThemes.defaultTheme;
    final controller = ThemeController(AppThemes.get(themeName));

    if (!mounted) {
      controller.dispose();
      return;
    }

    setState(() {
      _themeController = controller;
    });

    controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _themeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _themeController;

    final color = switch (MediaQuery.of(context).platformBrightness) {
      Brightness.light => Colors.white,
      Brightness.dark => Colors.black,
    };

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: controller?.theme,
      home: controller == null
        ? ColoredBox(
            color: color,
            child: Center(
              child: Image.asset(
                AppAssets.appIcon,
                height: 120,
                width: 120,
              ),
            ),
          )
        : AppThemeNotifier(
            notifier: controller,
            child: const My2048Game(),
          ),
    );
  }
}


/// Collection of app preferences.
enum Pref {
  theme,
  best,
  boardState,
}

/// Manages preferences storage.
class Preferences {
  static late final SharedPreferences _instance;

  static Future<void> init() async {
    _instance = await SharedPreferences.getInstance();
  }

  static String? getString(Pref key) {
    return _instance.getString(key.name);
  }

  static int? getInt(Pref key) {
    return _instance.getInt(key.name);
  }

  static double? getDouble(Pref key) {
    return _instance.getDouble(key.name);
  }

  static bool? getBool(Pref key) {
    return _instance.getBool(key.name);
  }

  static Future<bool> setString(Pref key, String? value) async {
    if (value == null) {
      return _instance.remove(key.name);
    }
    return _instance.setString(key.name, value);
  }

  static Future<bool> setDouble(Pref key, double? value) async {
    if (value == null) {
      return _instance.remove(key.name);
    }
    return _instance.setDouble(key.name, value);
  }

  static Future<bool> setInt(Pref key, int? value) async {
    if (value == null) {
      return _instance.remove(key.name);
    }
    return _instance.setInt(key.name, value);
  }

  static Future<bool> setBool(Pref key, bool? value) async {
    if (value == null) {
      return _instance.remove(key.name);
    }
    return _instance.setBool(key.name, value);
  }
}


class LoaderWidget extends StatefulWidget {
  const LoaderWidget({
    super.key,
    this.colors,
    this.size = 16,
  });

  final List<Color>? colors;
  final double size;

  @override
  State<LoaderWidget> createState() => _LoaderWidgetState();
}

class _LoaderWidgetState extends State<LoaderWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _bounceValue(double t) {
    return math.sin(t * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>()!;
    final colors = widget.colors ?? [
      themeExt.getTileColor(1),
      themeExt.getTileColor(0),
      themeExt.getTileColor(2),
      themeExt.getTileColor(3),
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (ctx, _) {
        return Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(colors.length, (i) {
              final delay = i * 0.2;
              double t = (_controller.value - delay) % 1.0;

              if (t < 0) t += 1.0;

              final value = _bounceValue(t);
              final translateY = -20 * value;

              return Transform.translate(
                offset: Offset(0, translateY),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: colors[i],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}


class My2048Game extends StatefulWidget {
  const My2048Game({super.key});


  @override
  State<My2048Game> createState() => _My2048GameState();
}

class _My2048GameState extends State<My2048Game> {
  final int? highscore = 1 << 11;
  late Board _board;
  int _best = 0;
  bool _initialised = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () async {
      if (!mounted) return;
      final best = Preferences.getInt(Pref.best) ?? 0;
      final boardState = Preferences.getString(Pref.boardState);
      final model = boardState == null
        ? null
        : BoardStateModel.fromJson(jsonDecode(boardState) as Map<String, dynamic>);

      final board = model == null
        ? Board.initial()
        : Board.fromModel(model);

      setState(() {
        _board = board;
        _best = best;
        _initialised = true;
      });
      _saveState();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _finished() => _board.highest == highscore || !_board.hasMove();

  bool? winner() => highscore == null ? null : _board.highest == highscore;

  void _onSwipe(Axis axis, DragEndDetails details) {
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
      setState(() {
        _board = newBoard;
      });
      if (_finished()) {
        _updateBest();
      }
      _saveState();
    }
  }

  void _reset() {
    setState(() {
      _board = _board.reset();
    });
    _saveState();
  }

  Future<void> _updateBest() async {
    if (_board.score > _best) {
      setState(() => _best = _board.score);
      await Preferences.setInt(Pref.best, _best);
    }
  }

  Future<void> _applyTheme(String themeName) async {
    final themeData = AppThemes.get(themeName);
    AppThemeNotifier.of(context).updateTheme(themeData);
    await Preferences.setString(Pref.theme, themeName);
  }

  Future<void> _openSettings() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return _buildSettingsDialog(ctx);
      },
    );
  }

  Future<void> _saveState() async {
    final state = _board.getState();
    final json = jsonEncode(state.toJson());
    await Preferences.setString(Pref.boardState, json);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: scheme.surface,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 16,
                children: [
                  const Spacer(),
                  GestureDetector(
                    onTap: _openSettings,
                    child: Icon(Icons.settings, size: 28, color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),
          body: !_initialised
          ? Center(
            child: CupertinoActivityIndicator(
              radius: 16,
              color: scheme.primary,
            )
          )
          : Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 24,
                children: [
                  SizedBox(
                    width: 320,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        SizedBox(
                          height: 120,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 16,
                            children: [
                              Align(
                                alignment: Alignment.bottomLeft,
                                child: Text(
                                  '2048',
                                  style: TextStyle(
                                    color: scheme.onSurface,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 16,
                                  children: [
                                    ('SCORE\n', _board.score.toString()),
                                    ('BEST\n', _best.toString()),
                                  ].map((value) => Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHigh,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: RichText(
                                        softWrap: true,
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: value.$1,
                                              style: TextStyle(
                                                color: scheme.onSurface,
                                                fontSize: 12,
                                              ),
                                            ),
                                            TextSpan(
                                              text: value.$2,
                                              style: TextStyle(
                                                color: scheme.onSurface,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          spacing: 16,
                          children: [
                            Expanded(
                              child: RichText(
                                softWrap: true,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: scheme.onSurface,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Join the numbers and get to the',
                                    ),
                                    TextSpan(
                                      text: ' 2048 ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      )
                                    ),
                                    TextSpan(
                                      text: 'tile!',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _reset,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'New Game',
                                  style: TextStyle(
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BoardWidget(
                      board: _board,
                      onSwipe: _onSwipe,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsDialog(BuildContext context) {
    final themes = AppThemes.themes.keys.toList();
    final selectedTheme = Theme.of(context).extension<AppThemeExtension>()!.name;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 24,
          horizontal: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Theme',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 16),
            ...List.generate(themes.length, (index) {
              final themeName = themes[index];

              return Padding(
                padding: EdgeInsets.only(
                  top: index == 0 ? 0 : 8,
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _applyTheme(themeName);
                  },
                  child: Text(
                    themeName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: themeName == selectedTheme
                        ? FontWeight.w500
                        : FontWeight.w300
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}


class BoardWidget extends StatelessWidget {
  const BoardWidget({
    super.key,
    required this.board,
    this.onSwipe,
  });

  final Board board;
  final void Function(Axis, DragEndDetails details)? onSwipe;


  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gameScheme = Theme.of(context).extension<AppThemeExtension>()!;

    return Stack(
      fit: StackFit.loose,
      children: [
        GestureDetector(
          onVerticalDragEnd: (x) => onSwipe?.call(Axis.vertical, x),
          onHorizontalDragEnd: (x) => onSwipe?.call(Axis.horizontal, x),
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final size = math.min(constraints.maxWidth, constraints.maxHeight);
              final gap = 8;
              final tileSize = (size - (board.size + 1) * gap) / board.size;

              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
            child: Container(
              height: size,
                  width: size,
                color: gameScheme.board,
                child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (int r=0; r<board.size; r++) ...[
                        for (int c=0; c<board.size; c++) AnimatedPositioned(
                          key: ValueKey(''),
                      duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          top: (r + 1) * gap + r * tileSize,
                          left: (c + 1) * gap + c * tileSize,
                          height: tileSize,
                          width: tileSize,
                          child: _tileBuilder(
                            context: ctx,
                            exponent: board.arg(board.index(r, c)),
                            gameScheme: gameScheme,
                          ),
                        ),
                      ],
                    ],
                        ),
                      ),
                    );
                  },
                          ),
        ),
        if (board.isEnd) ...[
          Positioned.fill(
            child: ColoredBox(
              color: scheme.scrim.withValues(alpha: 0.6),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (switch(board.winner) {
                      true => "You Won!",
                      false => "You Lost!",
                      _ => "Game Over!",
                    }),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: scheme.onInverseSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tileBuilder({
    required BuildContext context,
    required int exponent,
    required AppThemeExtension gameScheme,
  }) {
    final color = gameScheme.getTileTextColor(exponent);
    final backgroundColor = gameScheme.getTileColor(exponent);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:  backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        exponent == 0 ? '' : '${1 << exponent}',
        style: TextStyle(
          fontSize: exponent >= 7 ? 20 : 24,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
