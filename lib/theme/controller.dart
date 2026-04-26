import 'package:flutter/material.dart';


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
