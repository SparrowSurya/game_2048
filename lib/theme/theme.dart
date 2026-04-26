import 'package:flutter/material.dart';
import 'package:game_2048/assets.dart';
import 'extension.dart';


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
