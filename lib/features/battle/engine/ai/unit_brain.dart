import 'dart:math' as math;

import '../../domain/entities/combat_stats.dart';
import '../entities/combat_target.dart';

/// States from the design: idle (waiting behind an ally or nothing to
/// fight), findTarget, move, attack, dead; plus stunned (a skill froze it).
enum UnitState { idle, findTarget, move, attack, stunned, dead }

/// Per-unit state machine. Pure logic with no Flame or rendering, so it can
/// be unit-tested and reused by any visual representation.
///
/// Each frame the combat system calls [think] with what the unit perceives;
/// the decision is read back from [advance] and [attackTarget]. Results are
/// stored in fields rather than returned as objects so nothing is allocated
/// per unit per frame.
class UnitBrain {
  UnitBrain(this.stats);

  final CombatStats stats;

  UnitState _state = UnitState.findTarget;
  double _cooldown = 0;
  double _advance = 0;
  CombatTarget? _attackTarget;

  UnitState get state => _state;

  /// Seconds until the next attack is ready.
  double get attackCooldown => _cooldown;

  /// World units to walk forward this frame.
  double get advance => _advance;

  /// Target to hit this frame, or null.
  CombatTarget? get attackTarget => _attackTarget;

  void kill() {
    _state = UnitState.dead;
    _advance = 0;
    _attackTarget = null;
  }

  /// [target] is the nearest opposing unit, or the enemy base when none
  /// stands in between. [gapToTarget] is the forward distance between front
  /// edges; [freeSpaceAhead] is how far the unit can walk before bumping the
  /// ally in front. A [stunned] unit neither moves nor attacks, and its
  /// attack timer waits too. [speedMultiplier] comes from haste effects.
  void think(
    double dt, {
    required CombatTarget? target,
    required double gapToTarget,
    required double freeSpaceAhead,
    bool stunned = false,
    double speedMultiplier = 1,
    double attackSpeedMultiplier = 1,
  }) {
    _advance = 0;
    _attackTarget = null;
    if (_state == UnitState.dead) return;
    if (stunned) {
      _state = UnitState.stunned;
      return;
    }
    _cooldown = math.max(0, _cooldown - dt);

    _state = UnitState.findTarget;
    if (target == null || !target.isAlive) {
      _state = UnitState.idle;
      return;
    }

    if (gapToTarget <= stats.attackRange) {
      _state = UnitState.attack;
      if (_cooldown > 0) return;
      // Faster attacks never cut into the swing itself.
      _cooldown = attackSpeedMultiplier == 1
          ? stats.attackInterval
          : math.max(stats.attackInterval / attackSpeedMultiplier, stats.attackWindup + 0.05);
      _attackTarget = target;
      return;
    }

    final distanceToRange = gapToTarget - stats.attackRange;
    final step = math.min(stats.moveSpeed * speedMultiplier * dt, math.min(distanceToRange, freeSpaceAhead));
    if (step <= 0) {
      _state = UnitState.idle;
      return;
    }
    _state = UnitState.move;
    _advance = step;
  }
}
