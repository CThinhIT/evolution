import 'package:flame/components.dart';

import '../../domain/entities/battle_side.dart';

/// Anything that can be attacked: units and bases.
abstract interface class CombatTarget {
  BattleSide get side;

  bool get isAlive;

  /// X of the edge that faces the opposing side, in world units.
  double get frontX;

  /// Height (world Y) that shots aim at.
  double get aimY;

  int get defense;

  /// K in the defense formula for this target (see DamageCalculator).
  double get defenseScaling;

  /// Applies [amount] damage (already reduced by defense) and returns how
  /// much HP was actually lost. [ranged] marks projectile hits, which some
  /// unit skills block or reduce.
  int receiveDamage(int amount, {bool ranged = false});
}

/// Anything that fires shots: ranged units and turrets.
abstract interface class ShotOrigin {
  bool get isAlive;

  /// World position where a projectile leaves.
  Vector2 get muzzlePosition;
}

/// A spot on the ground that area attacks aim at (falling rocks). It never
/// takes damage itself; splash damage finds the units around it.
class GroundPoint implements CombatTarget {
  GroundPoint({required this.side, required this.frontX, required this.aimY});

  @override
  final BattleSide side;

  @override
  final double frontX;

  @override
  final double aimY;

  @override
  bool get isAlive => true;

  @override
  int get defense => 0;

  @override
  double get defenseScaling => 1;

  @override
  int receiveDamage(int amount, {bool ranged = false}) => 0;
}

/// A fixed launch point, e.g. the sky a meteor falls from.
class FixedOrigin implements ShotOrigin {
  FixedOrigin(this.muzzlePosition);

  @override
  final Vector2 muzzlePosition;

  @override
  bool get isAlive => true;
}

/// Distance from an attacker's front edge to a target's front edge, measured
/// in the attacker's forward direction. Negative means they overlap.
double forwardGap(BattleSide attackerSide, double attackerFrontX, double targetX) =>
    attackerSide == BattleSide.player ? targetX - attackerFrontX : attackerFrontX - targetX;
