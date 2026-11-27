import 'package:flutter/material.dart';

import '../../core/theme/game_palette.dart';

/// Typography for the game UI. Heavy weights plus an ink outline (built from
/// offset shadows) give the chunky cartoon look without a bundled font.
abstract final class AppTextStyles {
  static const List<Shadow> inkOutline = [
    Shadow(color: GamePalette.ink, offset: Offset(-2, -2)),
    Shadow(color: GamePalette.ink, offset: Offset(2, -2)),
    Shadow(color: GamePalette.ink, offset: Offset(-2, 2)),
    Shadow(color: GamePalette.ink, offset: Offset(2, 2)),
    Shadow(color: GamePalette.ink, offset: Offset(0, 4)),
  ];

  static const List<Shadow> softOutline = [
    Shadow(color: GamePalette.ink, offset: Offset(-1, -1)),
    Shadow(color: GamePalette.ink, offset: Offset(1, -1)),
    Shadow(color: GamePalette.ink, offset: Offset(-1, 1)),
    Shadow(color: GamePalette.ink, offset: Offset(1, 2)),
  ];

  static TextStyle display(double scale) => TextStyle(
    fontSize: 64 * scale,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    height: 1,
    color: GamePalette.amberLight,
    shadows: inkOutline,
  );

  static TextStyle eyebrow(double scale) => TextStyle(
    fontSize: 16 * scale,
    fontWeight: FontWeight.w800,
    letterSpacing: 8,
    color: GamePalette.textLight,
    shadows: softOutline,
  );

  static TextStyle screenTitle(double scale) => TextStyle(
    fontSize: 26 * scale,
    fontWeight: FontWeight.w900,
    color: GamePalette.textLight,
    shadows: inkOutline,
  );

  static TextStyle button(double scale) => TextStyle(
    fontSize: 18 * scale,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.2,
  );

  static TextStyle panelTitle(double scale) => TextStyle(
    fontSize: 18 * scale,
    fontWeight: FontWeight.w900,
    color: GamePalette.ink,
  );

  static TextStyle body(double scale) => TextStyle(
    fontSize: 14 * scale,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: GamePalette.ink,
  );

  static TextStyle label(double scale) => TextStyle(
    fontSize: 12 * scale,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: GamePalette.ink,
  );

  static TextStyle hud(double scale) => TextStyle(
    fontSize: 14 * scale,
    fontWeight: FontWeight.w800,
    color: GamePalette.textLight,
    shadows: softOutline,
  );
}
