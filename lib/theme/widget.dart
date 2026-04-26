import 'package:flutter/material.dart';
import 'controller.dart';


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
