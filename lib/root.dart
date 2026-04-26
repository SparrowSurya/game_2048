import 'package:flutter/material.dart';
import 'package:game_2048/assets.dart';
import 'package:game_2048/screens/home.dart';
import 'package:game_2048/storage/prefs.dart';
import 'package:game_2048/theme/index.dart';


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


