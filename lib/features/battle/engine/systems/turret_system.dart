import 'dart:math' as math;

import 'package:flame/components.dart';

import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../components/base_component.dart';
import '../effects/skill_effects.dart';
import '../entities/combat_target.dart';
import '../entities/turret_component.dart';
import '../entities/unit_component.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Fires every built turret at the enemy frontline unit when it is in range.
/// Turrets never target bases. Shots go through the [StrikeQueue]; beams
/// deal their damage directly in small ticks that grow hotter while they
/// stay on the same unit; a salvo spreads its shots over the enemy line;
/// chain lightning strikes at once and jumps from unit to unit. Armor-piercing
/// turrets ignore defense.
class TurretSystem {
  TurretSystem({
    required UnitRegistry registry,
    required Map<BattleSide, BaseComponent> bases,
    required StrikeQueue strikes,
    required this.spawn,
  }) : _registry = registry,
       _bases = bases,
       _strikes = strikes;

  /// Turrets also cover enemies that already reached the wall below them.
  static const double _reachBehind = 120;

  /// Seconds between the shots of one salvo.
  static const double _salvoGap = 0.14;

  final UnitRegistry _registry;
  final Map<BattleSide, BaseComponent> _bases;
  final StrikeQueue _strikes;

  /// Adds effects (lightning) to the world.
  final void Function(Component component) spawn;

  /// Handed to the strike queue for armor-piercing shots.
  final StrikeBonus _armorPierce = StrikeBonus()
    ..armorPierce = true
    ..triggered = true;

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
    if (config.mode == TurretMode.salvo) {
      _fireSalvo(side, turret);
      return;
    }
    if (config.mode == TurretMode.chain) {
      _fireChain(side, turret, target);
      return;
    }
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
      bonus: config.armorPierce ? _armorPierce : null,
    );
  }

  /// One shot per enemy unit in range, from the front of the line
  /// backwards, going round again when there are fewer units than shots.
  /// Each shot is a splash.
  void _fireSalvo(BattleSide side, TurretComponent turret) {
    final config = turret.config;
    final enemies = _registry.aliveOf(side.opponent);
    var reach = 0;
    // Enemies are ordered frontmost first: the first one out of range means
    // the rest are too.
    while (reach < enemies.length && _inRange(side, turret, enemies[reach].frontX)) {
      reach++;
    }
    if (reach == 0) return;
    for (var i = 0; i < config.salvoCount; i++) {
      _strikes.schedule(
        side: side,
        origin: turret,
        target: enemies[i % reach],
        damage: config.damage,
        windup: config.windup + _salvoGap * i,
        projectile: config.projectile,
        mode: TurretMode.splash,
        splashRadius: config.splashRadius,
        bonus: config.armorPierce ? _armorPierce : null,
      );
    }
  }

  /// Lightning on [first], then on the nearest enemy not yet struck within
  /// [TurretConfig.chainRange] of the last one, up to
  /// [TurretConfig.chainCount] jumps, each keeping [TurretConfig.chainFalloff]
  /// of the damage before it.
  void _fireChain(BattleSide side, TurretComponent turret, UnitComponent first) {
    final config = turret.config;
    final enemies = _registry.aliveOf(side.opponent);
    final struck = <UnitComponent>[first];
    var last = first;
    while (struck.length <= config.chainCount) {
      UnitComponent? next;
      var nearest = double.infinity;
      for (final enemy in enemies) {
        if (struck.contains(enemy)) continue;
        final gap = (enemy.x - last.x).abs() - enemy.halfBody - last.halfBody;
        if (gap <= config.chainRange && gap < nearest) {
          nearest = gap;
          next = enemy;
        }
      }
      if (next == null) break;
      struck.add(next);
      last = next;
    }
    spawn(LightningEffect(points: [turret.muzzlePosition, for (final unit in struck) Vector2(unit.x, unit.aimY)]));
    var damage = config.damage.toDouble();
    // Every victim is chosen first: a kill on the way does not break the chain.
    for (final unit in struck) {
      _strikes.hitNow(side, unit, math.max(1, damage.round()), ranged: true, trueDamage: config.armorPierce);
      damage *= config.chainFalloff;
    }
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
