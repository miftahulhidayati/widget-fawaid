import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

/// Immutable description of the gradient/blur recipe so it can be reused
/// across the app UI, widget rendering, and background workers.
class GenerativeBackgroundStyle {
  const GenerativeBackgroundStyle({
    required this.primaryColors,
    required this.secondaryColors,
    required this.linearBegin,
    required this.linearEnd,
    required this.blurSigma,
  });

  final List<Color> primaryColors;
  final List<Color> secondaryColors;
  final Alignment linearBegin;
  final Alignment linearEnd;
  final double blurSigma;

  BoxDecoration toDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: linearBegin,
        end: linearEnd,
        colors: primaryColors,
        stops: _buildStops(primaryColors.length),
      ),
    );
  }

  /// Builds a layered widget tree to mimic a lightweight gradient mesh.
  Widget build({Widget? child}) {
    return DecoratedBox(
      decoration: toDecoration(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: secondaryColors,
                center: linearEnd,
                radius: 1.2,
              ),
            ),
          ),
          if (blurSigma > 0)
            BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: blurSigma,
                sigmaY: blurSigma,
              ),
              child: const SizedBox.expand(),
            ),
          if (child != null) child,
        ],
      ),
    );
  }

  List<double> _buildStops(int length) {
    final gap = 1.0 / max(1, length - 1);
    return List<double>.generate(length, (index) => gap * index);
  }
}

class GenerativeBackgroundGenerator {
  GenerativeBackgroundGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  GenerativeBackgroundStyle next() {
    final palette = _palettes[_random.nextInt(_palettes.length)];
    final secondary = _shiftPalette(palette);

    return GenerativeBackgroundStyle(
      primaryColors: palette,
      secondaryColors: secondary,
      linearBegin: _randomAlignment(),
      linearEnd: _randomAlignment(opposite: true),
      blurSigma: _random.nextDouble() * 8 + 8,
    );
  }

  Alignment _randomAlignment({bool opposite = false}) {
    final dx = _random.nextDouble() * 2 - 1;
    final dy = _random.nextDouble() * 2 - 1;
    if (!opposite) {
      return Alignment(dx, dy);
    }
    return Alignment(-dx, -dy);
  }

  List<Color> _shiftPalette(List<Color> colors) {
    final shift = _random.nextInt(colors.length);
    return List<Color>.generate(
      colors.length,
      (index) {
        final base = colors[(index + shift) % colors.length];
        final factor = (0.85 + _random.nextDouble() * 0.3).clamp(0.0, 1.0);
        return base.withValues(alpha: factor);
      },
    );
  }
}

const List<List<Color>> _palettes = [
  [
    Color(0xFF0C7C59),
    Color(0xFF23B5D3),
    Color(0xFFF2BB05),
    Color(0xFFF27405),
  ],
  [
    Color(0xFF240046),
    Color(0xFF5A189A),
    Color(0xFF9D4EDD),
    Color(0xFFC77DFF),
  ],
  [
    Color(0xFF0B3954),
    Color(0xFF087E8B),
    Color(0xFFBFD7EA),
    Color(0xFFFF5A5F),
  ],
  [
    Color(0xFF14213D),
    Color(0xFFFCA311),
    Color(0xFFE5E5E5),
    Color(0xFF6E44FF),
  ],
  [
    Color(0xFF114B5F),
    Color(0xFF028090),
    Color(0xFFF45B69),
    Color(0xFFE4FDE1),
  ],
];
