import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:game_2048/theme/extension.dart';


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