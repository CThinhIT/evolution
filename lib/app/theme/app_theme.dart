import 'package:flutter/material.dart';

import '../../core/theme/game_palette.dart';

abstract final class AppTheme {
  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: GamePalette.amber,
      brightness: Brightness.dark,
      surface: GamePalette.night,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: GamePalette.night,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(color: GamePalette.ink, borderRadius: BorderRadius.all(Radius.circular(8))),
        textStyle: TextStyle(color: GamePalette.textLight, fontWeight: FontWeight.w700),
      ),
    );
  }
}
