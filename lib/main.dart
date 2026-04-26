import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:game_2048/storage/prefs.dart';
import 'root.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Preferences.init();

  runApp(const AppRoot());
}
