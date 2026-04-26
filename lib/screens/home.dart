import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:game_2048/models/board/index.dart';
import 'package:game_2048/storage/prefs.dart';
import 'package:game_2048/theme/index.dart';
import 'package:game_2048/widgets/board.dart';
import 'package:game_2048/widgets/loader.dart';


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

      BoardState? model;
      if (boardState != null) {
        try {
          model = BoardState.fromJson(jsonDecode(boardState) as Map<String, dynamic>);
        } catch (_) {
          dev.log("Failed to create BoardState model from board state: $boardState");
        }
      }

      final board = model == null
        ? Board.initial()
        : Board.fromState(model);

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

  void _onSwipe(Axis axis, DragEndDetails details) {
    if (details.primaryVelocity == null || details.primaryVelocity!.abs() < 10.0) return;
    final isPos = details.primaryVelocity! > 0;
    _merge(axis, isPos);
  }

  void _merge(Axis axis, bool isPos) {
    if (_board.isEnd) return;
    final newBoard = (switch (axis) {
      Axis.horizontal => isPos ? _board.mergeRight() : _board.mergeLeft(),
      Axis.vertical => isPos ? _board.mergeBottom() : _board.mergeTop(),
    });

    if (newBoard.toString() != _board.toString()) {
      setState(() {
        _board = newBoard;
      });
      if (_board.isEnd) {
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
            ? const Center(child: LoaderWidget())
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

