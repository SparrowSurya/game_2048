import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:game_2048/models/board/index.dart';
import 'package:game_2048/theme/extension.dart';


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
                        for (int c=0; c<board.size; c++) Positioned(
                          top: (r + 1) * gap + r * tileSize,
                          left: (c + 1) * gap + c * tileSize,
                          height: tileSize,
                          width: tileSize,
                          child: _gridItemBuilder(
                            context: ctx,
                            gameScheme: gameScheme,
                          ),
                        ),
                      ],

                      for (int r=0; r<board.size; r++) ...[
                        for (int c=0; c<board.size; c++) ...[
                          AnimatedPositioned(
                            key: board.tile(r, c).isEmpty
                              ? null
                              : ValueKey('${board.tile(r, c).id}'),
                            duration: const Duration(milliseconds: 100),
                            curve: Curves.easeOut,
                            top: (r + 1) * gap + r * tileSize,
                            left: (c + 1) * gap + c * tileSize,
                            height: tileSize,
                            width: tileSize,
                            child: _tileBuilder(
                              context: ctx,
                              tile: board.tile(r, c),
                              gameScheme: gameScheme,
                            ),
                          ),
                        ],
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

  Widget _gridItemBuilder({
    required BuildContext context,
    required AppThemeExtension gameScheme,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: ColoredBox(color: gameScheme.tile),
    );
  }

  Widget _tileBuilder({
    required BuildContext context,
    required BoardTile tile,
    required AppThemeExtension gameScheme,
  }) {
    final exp = tile.exponent;
    final color = gameScheme.getTileTextColor(exp);
    final backgroundColor = gameScheme.getTileColor(exp);

    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:  backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        exp == 0 ? '' : '${1 << exp}',
        style: TextStyle(
          fontSize: exp >= 7 ? 20 : 24,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );

    if (tile.spawned) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        builder: (ctx, opacity, child) {
          return Opacity(opacity: opacity, child: child);
        },
        child: child,
      );
    }

    if (tile.merged) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.2, end: 1.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (ctx, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: child,
      );
    }

    return child;
  }
}
