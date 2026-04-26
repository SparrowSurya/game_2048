import 'package:flutter/material.dart';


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
