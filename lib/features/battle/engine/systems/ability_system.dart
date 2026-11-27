import 'dart:math' as math;

import 'package:flame/components.dart';

import '../../../../data/config/models/ability_config.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../animation/rig_animator.dart';
import '../entities/charge_rider.dart';
import '../entities/combat_target.dart';
import '../game/battlefield_layout.dart';
import 'battle_side_state.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Why an era ability cannot be used; [none] means it can.
enum AbilityBlock { none, noAbility, locked, coolingDown, unavailable }

/// Era abilities. Locked for the first [unlockSeconds] of a match, then
/// usable once per cooldown. Abilities only ever hit units, never bases.
class AbilitySystem {
  AbilitySystem({
    required this.unlockSeconds,
    required BattlefieldLayout layout,
    required UnitRegistry registry,
    required StrikeQueue strikes,
    required math.Random random,
    required this.spawn,
    required this.riderAnimator,
  }) : _layout = layout,
       _registry = registry,
       _strikes = strikes,
       _random = random;

  /// Meteors start this high above the battlefield and this far behind
  /// their landing spot, so they fall at an angle towards the enemy.
  static const double _meteorStartY = -80;
  static const double _meteorLead = 160;

  final double unlockSeconds;
  final BattlefieldLayout _layout;
  final UnitRegistry _registry;
  final StrikeQueue _strikes;
  final math.Random _random;
  final void Function(Component component) spawn;

  /// Ghost art for a charge rider of [side], or null for a placeholder.
  final RigAnimator? Function(BattleSide side, AbilityConfig ability) riderAnimator;

  final List<({double delay, BattleSide side, AbilityConfig ability})> _queuedRiders = [];

  /// Carries an ability's stun onto its strikes; copied when scheduled.
  final StrikeBonus _diveBonus = StrikeBonus();

  /// Falcons start this high above the field and this far behind their
  /// target, so they stoop down at an angle.
  static const double _falconStartY = -60;
  static const double _falconLead = 240;

  AbilityBlock check(BattleSideState state, double elapsed) {
    if (state.ability == null) return AbilityBlock.noAbility;
    if (elapsed < unlockSeconds) return AbilityBlock.locked;
    if (state.abilityCooldown > 0) return AbilityBlock.coolingDown;
    return AbilityBlock.none;
  }

  AbilityBlock use(BattleSideState state, double elapsed) {
    final block = check(state, elapsed);
    final ability = state.ability;
    if (block != AbilityBlock.none || ability == null) return block;
    state.abilityCooldown = ability.cooldown;
    switch (ability.kind) {
      case AbilityKind.meteorShower:
        _meteorShower(state.side, ability);
      case AbilityKind.charge:
        for (var i = 0; i < ability.count; i++) {
          _queuedRiders.add((delay: ability.duration * i / ability.count, side: state.side, ability: ability));
        }
      case AbilityKind.falconDive:
        _falconDive(state.side, ability);
    }
    return AbilityBlock.none;
  }

  void update(double dt) {
    for (var i = _queuedRiders.length - 1; i >= 0; i--) {
      final queued = _queuedRiders[i];
      final delay = queued.delay - dt;
      if (delay > 0) {
        _queuedRiders[i] = (delay: delay, side: queued.side, ability: queued.ability);
        continue;
      }
      _queuedRiders.removeAt(i);
      _launchRider(queued.side, queued.ability);
    }
  }

  void _meteorShower(BattleSide side, AbilityConfig ability) {
    final enemies = _registry.aliveOf(side.opponent);
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final middle = _layout.worldWidth / 2;
    final farGate = _layout.spawnX(side.opponent);
    for (var i = 0; i < ability.count; i++) {
      final delay = ability.count <= 1 ? 0.0 : ability.duration * i / (ability.count - 1);
      // Half the rocks aim near a living enemy, the rest scatter over the
      // enemy half, so the shower is useful without being a sure hit.
      final double x;
      if (enemies.isNotEmpty && _random.nextBool()) {
        x = enemies[_random.nextInt(enemies.length)].x + (_random.nextDouble() - 0.5) * 80;
      } else {
        x = middle + (farGate - middle) * _random.nextDouble();
      }
      final landing = x.clamp(0.0, _layout.worldWidth);
      _strikes.schedule(
        side: side,
        origin: FixedOrigin(Vector2(landing - direction * _meteorLead, _meteorStartY)),
        target: GroundPoint(side: side.opponent, frontX: landing, aimY: BattlefieldLayout.groundY - 6),
        damage: ability.damage,
        windup: delay,
        projectile: ProjectileStyle.meteor,
        mode: TurretMode.splash,
        splashRadius: ability.radius,
      );
    }
  }

  /// One falcon per enemy unit from the front of their line backwards; with
  /// fewer units than falcons the extra ones go round again. With no enemy
  /// unit at all, the falcons strike the ground in the enemy half.
  void _falconDive(BattleSide side, AbilityConfig ability) {
    final enemies = [..._registry.aliveOf(side.opponent)];
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    _diveBonus.reset();
    if (ability.stunSeconds > 0) {
      _diveBonus
        ..stunSeconds = ability.stunSeconds
        ..triggered = true;
    }
    final middle = _layout.worldWidth / 2;
    final farGate = _layout.spawnX(side.opponent);
    for (var i = 0; i < ability.count; i++) {
      final delay = ability.count <= 1 ? 0.0 : ability.duration * i / (ability.count - 1);
      final CombatTarget target = enemies.isEmpty
          ? GroundPoint(
              side: side.opponent,
              frontX: middle + (farGate - middle) * _random.nextDouble(),
              aimY: BattlefieldLayout.groundY - 20,
            )
          : enemies[i % enemies.length];
      _strikes.schedule(
        side: side,
        origin: FixedOrigin(Vector2(target.frontX - direction * _falconLead, _falconStartY)),
        target: target,
        damage: ability.damage,
        windup: delay,
        projectile: ProjectileStyle.falcon,
        bonus: _diveBonus.triggered ? _diveBonus : null,
      );
    }
  }

  void _launchRider(BattleSide side, AbilityConfig ability) {
    final start = _layout.spawnX(side);
    final end = _layout.spawnX(side.opponent);
    spawn(
      ChargeRider(
        side: side,
        speed: ability.speed,
        startX: start,
        endX: end,
        animator: riderAnimator(side, ability),
        onSweep: (rider, fromX, toX) => _sweep(rider, ability, fromX, toX),
      ),
    );
  }

  void _sweep(ChargeRider rider, AbilityConfig ability, double fromX, double toX) {
    final low = math.min(fromX, toX);
    final high = math.max(fromX, toX);
    final victims = _registry.aliveOf(rider.side.opponent);
    final gate = _layout.spawnX(rider.side.opponent);
    // Walk backwards: a kill removes that unit from this very list.
    for (var i = victims.length - 1; i >= 0; i--) {
      final unit = victims[i];
      if (rider.struck.contains(unit)) continue;
      if (unit.x + unit.halfBody < low || unit.x - unit.halfBody > high) continue;
      rider.struck.add(unit);
      _strikes.hitNow(rider.side, unit, ability.damage);
      if (unit.isAlive) {
        final direction = unit.side == BattleSide.player ? 1 : -1;
        unit.knockBack(ability.knockback, gate - direction * unit.halfBody);
      }
    }
  }
}
