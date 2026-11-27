import 'package:flame/components.dart';

import '../../domain/entities/battle_side.dart';

/// World-space measurements of the battlefield.
///
/// The world is always [worldHeight] units tall and the camera zooms so that
/// height fills the screen; only the visible width changes with aspect ratio.
class BattlefieldLayout {
  const BattlefieldLayout({required this.worldWidth});

  static const double worldHeight = 720;

  /// Y of the walking line: unit feet and base bottoms sit here.
  static const double groundY = 560;
  static const double baseWidth = 240;
  static const double baseHeight = 200;
  static const double baseEdgePadding = 24;

  final double worldWidth;

  Vector2 get baseSize => Vector2(baseWidth, baseHeight);

  /// Top-left corner of a side's base.
  Vector2 basePosition(BattleSide side) => switch (side) {
    BattleSide.player => Vector2(baseEdgePadding, groundY - baseHeight),
    BattleSide.enemy => Vector2(worldWidth - baseEdgePadding - baseWidth, groundY - baseHeight),
  };

  /// X where newly summoned units appear, just in front of the base gate.
  double spawnX(BattleSide side) => switch (side) {
    BattleSide.player => baseEdgePadding + baseWidth,
    BattleSide.enemy => worldWidth - baseEdgePadding - baseWidth,
  };
}
