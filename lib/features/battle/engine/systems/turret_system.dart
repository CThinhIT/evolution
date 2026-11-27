import 'dart:math' as math;

import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../components/base_component.dart';
import '../entities/combat_target.dart';
import '../entities/turret_component.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Fires every built turret at the enemy frontline unit when it is in range.
/// Turrets never target bases. Shots go through the [StrikeQueue]; beams
/// deal their damage directly in small ticks that grow hotter while they
/// stay on the same unit.
class TurretSystem {
  TurretSystem({
    required UnitRegistry registry,
    required Map<BattleSide, BaseComponent> bases,
    required StrikeQueue strikes,
  }) : _registry = registry,
       _bases = bases,
       _strikes = strikes;

  /// Turrets also cover enemies that already reached the wall below them.
  static const double _reachBehind = 120;

  final UnitRegistry _registry;
  final Map<BattleSide, BaseComponent> _bases;
  final StrikeQueue _strikes;

  void update(double dt) {
    for (final side in BattleSide.values) {
      final base = _bases[side]!;
      for (final turret in base.turrets) {
        if (turret != null) _updateTurret(side, turret, dt);
      }
    }
  }

  void _updateTurret(BattleSide side, TurretComponent turret, double dt) {
    final config = turret.config;
    turret.cooldown = math.max(0, turret.cooldown - dt);
    final target = _registry.frontline(side.opponent);
    final inRange = target != null && _inRange(side, turret, target.frontX);

    if (config.mode == TurretMode.beam) {
      _updateBeam(side, turret, inRange ? target : null, dt);
      return;
    }
    if (target == null || !inRange || turret.cooldown > 0) return;
    turret
      ..cooldown = config.fireInterval
      ..playFire();
    _strikes.schedule(
      side: side,
      origin: turret,
      target: target,
      damage: config.damage,
      windup: config.windup,
      projectile: config.projectile,
      mode: config.mode,
      splashRadius: config.splashRadius,
      pierceCount: config.pierceCount,
    );
  }

  bool _inRange(BattleSide side, TurretComponent turret, double targetFrontX) {
    final gap = forwardGap(side, turret.x, targetFrontX);
    return gap <= turret.config.range && gap >= -_reachBehind;
  }

  void _updateBeam(BattleSide side, TurretComponent turret, CombatTarget? target, double dt) {
    final config = turret.config;
    if (target == null) {
      turret
        ..beamTarget = null
        ..beamSeconds = 0;
      return;
    }
    if (!identical(target, turret.beamTarget)) {
      turret
        ..beamTarget = target
        ..beamSeconds = 0
        ..playFire();
    }
    turret.beamSeconds += dt;
    if (turret.cooldown > 0) return;
    turret.cooldown = config.fireInterval;
    final heat = 1 + math.min(config.rampMax, config.rampPerSecond * turret.beamSeconds);
    final damage = (config.damage * config.fireInterval * heat).round();
    _strikes.hitNow(side, target, math.max(1, damage), ranged: true);
  }
}
