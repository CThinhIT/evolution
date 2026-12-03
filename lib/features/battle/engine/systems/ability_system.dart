import 'dart:math' as math;

import 'package:flame/components.dart';

import '../../../../data/config/models/ability_config.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../animation/rig_animator.dart';
import '../effects/skill_effects.dart';
import '../entities/charge_rider.dart';
import '../entities/combat_target.dart';
import '../entities/tide_wave.dart';
import '../game/battle_colors.dart';
import '../game/battlefield_layout.dart';
import 'battle_side_state.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Why an era ability cannot be used; [none] means it can. [notEnoughXp]:
/// the side has less XP than one use costs. [armyFull]: an airdrop has no
/// room left for its units.
enum AbilityBlock { none, noAbility, locked, coolingDown, notEnoughXp, armyFull, unavailable }

/// Era abilities. Locked for the first [unlockSeconds] of a match, then
/// usable once per cooldown, each use spending part of the XP towards the
/// next era ([BattleSideState.abilityXpCost]). Abilities only ever hit
/// units, never bases. The enemy's abilities hit as hard as its units do on
/// the difficulty ([enemyDamageMultiplier]).
class AbilitySystem {
  AbilitySystem({
    required this.unlockSeconds,
    this.enemyDamageMultiplier = 1,
    required BattlefieldLayout layout,
    required UnitRegistry registry,
    required StrikeQueue strikes,
    required math.Random random,
    required this.spawn,
    required this.riderAnimator,
    required this.deploy,
    required this.armyFull,
  }) : _layout = layout,
       _registry = registry,
       _strikes = strikes,
       _random = random;

  /// Meteors start this high above the battlefield and this far behind
  /// their landing spot, so they fall at an angle towards the enemy.
  static const double _meteorStartY = -80;
  static const double _meteorLead = 160;

  final double unlockSeconds;

  /// The difficulty's damage multiplier for the enemy, applied to its
  /// abilities like to its units.
  final double enemyDamageMultiplier;
  final BattlefieldLayout _layout;
  final UnitRegistry _registry;
  final StrikeQueue _strikes;
  final math.Random _random;
  final void Function(Component component) spawn;

  /// Ghost art for a charge rider of [side], or null for a placeholder.
  final RigAnimator? Function(BattleSide side, AbilityConfig ability) riderAnimator;

  final List<({double delay, BattleSide side, AbilityConfig ability})> _queuedRiders = [];

  /// Lands one [unitId] unit of [side] at [x] by parachute; returns whether
  /// there was room for it.
  final bool Function(BattleSide side, String unitId, double x) deploy;

  /// Whether [side] already fields as many units as it may.
  final bool Function(BattleSide side) armyFull;

  final List<({double delay, BattleSide side, String unitId, double x})> _queuedDrops = [];

  /// Paratroopers land this far behind their side's front unit, this far
  /// apart, and never closer than [_dropClearance] to the enemy's front
  /// unit. With no unit of their own on the field they land [_dropReach]
  /// of the field out from their gate.
  static const double _dropBehind = 24;
  static const double _dropSpacing = 56;
  static const double _dropClearance = 90;
  static const double _dropReach = 0.3;

  /// The transport plane flies this high, starts this far behind the
  /// rearmost landing spot and leaves this far past the front one.
  static const double planeY = 150;
  static const double _planeLead = 700;
  static const double _planeTail = 900;

  /// Carries an ability's stun onto its strikes; copied when scheduled.
  final StrikeBonus _diveBonus = StrikeBonus();

  /// Falcons start this high above the field and this far behind their
  /// target, so they stoop down at an angle.
  static const double _falconStartY = -60;
  static const double _falconLead = 240;

  /// Broadside shells come in from the side the caster stands on.
  static const double _broadsideLead = 420;

  /// Mines land one after another, arm a moment after landing, and go off
  /// when an enemy unit's body comes this close.
  static const double _mineDropGap = 0.12;
  static const double _mineArmSeconds = 0.6;
  static const double _mineReach = 6;

  final List<_Mine> _mines = [];

  /// Damage of one hit of [ability] cast by [side].
  int _damage(BattleSide side, AbilityConfig ability, [double share = 1]) {
    final scale = side == BattleSide.enemy ? enemyDamageMultiplier : 1.0;
    return math.max(1, (ability.damage * share * scale).round());
  }

  /// An orbital beam burns what is under it in ticks this far apart.
  static const double _beamTick = 0.25;

  final List<_Sweep> _sweeps = [];

  /// Mines waiting on the field, for tests.
  int get minesLaid => _mines.length;

  AbilityBlock check(BattleSideState state, double elapsed) {
    if (state.ability == null) return AbilityBlock.noAbility;
    if (elapsed < unlockSeconds) return AbilityBlock.locked;
    if (state.abilityCooldown > 0) return AbilityBlock.coolingDown;
    if (state.xp < state.abilityXpCost) return AbilityBlock.notEnoughXp;
    if (state.ability!.kind == AbilityKind.airdrop && armyFull(state.side)) return AbilityBlock.armyFull;
    return AbilityBlock.none;
  }

  AbilityBlock use(BattleSideState state, double elapsed) {
    final block = check(state, elapsed);
    final ability = state.ability;
    if (block != AbilityBlock.none || ability == null) return block;
    state
      ..xp = math.max(0, state.xp - state.abilityXpCost)
      ..abilityCooldown = ability.cooldown;
    switch (ability.kind) {
      case AbilityKind.meteorShower:
        _meteorShower(state.side, ability);
      case AbilityKind.charge || AbilityKind.tide:
        for (var i = 0; i < ability.count; i++) {
          _queuedRiders.add((delay: ability.duration * i / ability.count, side: state.side, ability: ability));
        }
      case AbilityKind.falconDive:
        _falconDive(state.side, ability);
      case AbilityKind.broadside:
        _broadside(state.side, ability);
      case AbilityKind.minefield:
        _minefield(state.side, ability);
      case AbilityKind.airdrop:
        _airdrop(state.side, ability);
      case AbilityKind.orbitalBeam || AbilityKind.singularity:
        _orbitalBeam(state.side, ability);
      case AbilityKind.eruption:
        _eruption(state.side, ability);
    }
    return AbilityBlock.none;
  }

  void update(double dt) {
    _updateMines(dt);
    _updateSweeps(dt);
    for (var i = _queuedDrops.length - 1; i >= 0; i--) {
      final queued = _queuedDrops[i];
      final delay = queued.delay - dt;
      if (delay > 0) {
        _queuedDrops[i] = (delay: delay, side: queued.side, unitId: queued.unitId, x: queued.x);
        continue;
      }
      _queuedDrops.removeAt(i);
      deploy(queued.side, queued.unitId, queued.x);
    }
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
        damage: _damage(side, ability),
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
        damage: _damage(side, ability),
        windup: delay,
        projectile: ability.projectile ?? ProjectileStyle.falcon,
        bonus: _diveBonus.triggered ? _diveBonus : null,
      );
    }
  }

  /// Cannonballs from ships offshore land one after another in a line that
  /// starts at the enemy's front unit (or mid-field when there is none)
  /// and walks back towards the enemy base.
  void _broadside(BattleSide side, AbilityConfig ability) {
    final enemies = _registry.aliveOf(side.opponent);
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final start = enemies.isEmpty ? _layout.worldWidth / 2 : enemies.first.frontX;
    _diveBonus.reset();
    if (ability.knockback > 0) {
      _diveBonus
        ..knockback = ability.knockback
        ..triggered = true;
    }
    for (var i = 0; i < ability.count; i++) {
      final share = ability.count <= 1 ? 0.0 : i / (ability.count - 1);
      final x = (start + direction * ability.length * share).clamp(0.0, _layout.worldWidth);
      _strikes.schedule(
        side: side,
        origin: FixedOrigin(Vector2(x - direction * _broadsideLead, _meteorStartY)),
        target: GroundPoint(side: side.opponent, frontX: x, aimY: BattlefieldLayout.groundY - 6),
        damage: _damage(side, ability),
        windup: ability.duration * share,
        projectile: ability.projectile ?? ProjectileStyle.cannonball,
        mode: TurretMode.splash,
        splashRadius: ability.radius,
        bonus: _diveBonus.triggered ? _diveBonus : null,
      );
    }
  }

  /// The ground splits and spouts columns of lava one after another in a
  /// line that starts at the enemy's front unit (or mid-field) and runs back
  /// towards the enemy base. Each column blasts the units around it, may
  /// knock them back, and sets them burning.
  void _eruption(BattleSide side, AbilityConfig ability) {
    final enemies = _registry.aliveOf(side.opponent);
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final start = enemies.isEmpty ? _layout.worldWidth / 2 : enemies.first.frontX;
    _diveBonus.reset();
    if (ability.knockback > 0) {
      _diveBonus
        ..knockback = ability.knockback
        ..triggered = true;
    }
    if (ability.burnDps > 0) {
      _diveBonus
        ..burnDps = ability.burnDps
        ..burnSeconds = ability.burnSeconds
        ..triggered = true;
    }
    for (var i = 0; i < ability.count; i++) {
      final share = ability.count <= 1 ? 0.0 : i / (ability.count - 1);
      final x = (start + direction * ability.length * share).clamp(0.0, _layout.worldWidth);
      final delay = ability.duration * share;
      spawn(GeyserEffect(at: Vector2(x, BattlefieldLayout.groundY), delay: delay, radius: ability.radius));
      _strikes.schedule(
        side: side,
        origin: FixedOrigin(Vector2(x, BattlefieldLayout.groundY - 4)),
        target: GroundPoint(side: side.opponent, frontX: x, aimY: BattlefieldLayout.groundY - 8),
        damage: _damage(side, ability),
        windup: delay + GeyserEffect.riseSeconds,
        mode: TurretMode.splash,
        splashRadius: ability.radius,
        bonus: _diveBonus.triggered ? _diveBonus : null,
      );
    }
  }

  /// Mines in a line from the enemy's front unit (or mid-field) back
  /// towards the enemy base; units already standing on one set it off as
  /// soon as it arms, the rest wait for whoever walks over them.
  void _minefield(BattleSide side, AbilityConfig ability) {
    final enemies = _registry.aliveOf(side.opponent);
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final start = enemies.isEmpty ? _layout.worldWidth / 2 : enemies.first.frontX;
    for (var i = 0; i < ability.count; i++) {
      final share = ability.count <= 1 ? 0.0 : i / (ability.count - 1);
      final x = (start + direction * ability.length * share).clamp(0.0, _layout.worldWidth);
      final drop = _mineDropGap * i;
      final effect = MineEffect(
        at: Vector2(x, BattlefieldLayout.groundY),
        delay: drop,
        snare: ability.projectile == ProjectileStyle.chain,
      );
      spawn(effect);
      _mines.add(
        _Mine(
          side: side,
          ability: ability,
          x: x,
          armIn: drop + _mineArmSeconds,
          lifeLeft: drop + ability.duration,
          effect: effect,
        ),
      );
    }
  }

  /// A transport plane crosses from the caster's side and drops
  /// [AbilityConfig.count] paratroopers as it passes over each landing spot:
  /// in a line just behind the caster's front unit (or out from its gate
  /// when it has none), never past the enemy's front unit nor behind the
  /// caster's own gate. Each one lands only if the army still has room.
  void _airdrop(BattleSide side, AbilityConfig ability) {
    final unitId = ability.unitId;
    if (unitId == null) return;
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final gate = _layout.spawnX(side);
    final own = _registry.frontline(side);
    final foe = _registry.frontline(side.opponent);
    var front = own != null ? own.backX - direction * _dropBehind : gate + direction * _layout.worldWidth * _dropReach;
    if (foe != null) {
      final limit = foe.frontX - direction * _dropClearance;
      front = direction > 0 ? math.min(front, limit) : math.max(front, limit);
    }
    final spots = <double>[];
    for (var i = 0; i < ability.count; i++) {
      final spot = front - direction * _dropSpacing * i;
      spots.add(direction > 0 ? math.max(spot, gate) : math.min(spot, gate));
    }
    final startX = spots.last - direction * _planeLead;
    spawn(
      TransportPlaneEffect(
        fromX: startX,
        toX: spots.first + direction * _planeTail,
        y: planeY,
        speed: ability.speed,
        teamColor: side.teamColor,
      ),
    );
    for (final spot in spots) {
      _queuedDrops.add((delay: (spot - startX).abs() / ability.speed, side: side, unitId: unitId, x: spot));
    }
  }

  /// A beam from orbit lands on the enemy's front unit (or mid-field) and
  /// sweeps [AbilityConfig.length] back towards the enemy base over
  /// [AbilityConfig.duration], burning every enemy unit within
  /// [AbilityConfig.radius] of it for [AbilityConfig.damage] per second.
  void _orbitalBeam(BattleSide side, AbilityConfig ability) {
    final enemies = _registry.aliveOf(side.opponent);
    final direction = side == BattleSide.player ? 1.0 : -1.0;
    final start = enemies.isEmpty ? _layout.worldWidth / 2 : enemies.first.frontX;
    final end = (start + direction * ability.length).clamp(0.0, _layout.worldWidth);
    _sweeps.add(_Sweep(side: side, ability: ability, fromX: start, toX: end));
    spawn(
      ability.kind == AbilityKind.singularity
          ? SingularityEffect(fromX: start, toX: end, seconds: ability.duration, radius: ability.radius)
          : OrbitalBeamEffect(fromX: start, toX: end, seconds: ability.duration, radius: ability.radius),
    );
  }

  void _updateSweeps(double dt) {
    for (var i = _sweeps.length - 1; i >= 0; i--) {
      final sweep = _sweeps[i]
        ..elapsed += dt
        ..untilTick -= dt;
      final duration = sweep.ability.duration;
      while (sweep.untilTick <= 0 && sweep.ticked * _beamTick <= duration) {
        sweep
          ..untilTick += _beamTick
          ..ticked += 1;
        _burnUnder(sweep);
      }
      if (sweep.elapsed >= duration) _sweeps.removeAt(i);
    }
  }

  void _burnUnder(_Sweep sweep) {
    final ability = sweep.ability;
    final share = ability.duration <= 0 ? 1.0 : math.min(1.0, sweep.elapsed / ability.duration);
    final x = sweep.fromX + (sweep.toX - sweep.fromX) * share;
    final damage = _damage(sweep.side, ability, _beamTick);
    final victims = _registry.aliveOf(sweep.side.opponent);
    // Walk backwards: a kill removes that unit from this very list.
    for (var i = victims.length - 1; i >= 0; i--) {
      final unit = victims[i];
      if ((unit.x - x).abs() > ability.radius + unit.halfBody) continue;
      _strikes.hitNow(sweep.side, unit, damage, ranged: true);
    }
  }

  void _updateMines(double dt) {
    for (var i = _mines.length - 1; i >= 0; i--) {
      final mine = _mines[i]
        ..armIn -= dt
        ..lifeLeft -= dt;
      if (mine.lifeLeft <= 0) {
        mine.effect.fizzle();
        _mines.removeAt(i);
        continue;
      }
      if (mine.armIn > 0 || !_steppedOn(mine)) continue;
      _detonate(mine);
      _mines.removeAt(i);
    }
  }

  /// Units in the air (hovering, or still under a parachute) pass over
  /// mines without setting them off.
  bool _steppedOn(_Mine mine) {
    for (final unit in _registry.aliveOf(mine.side.opponent)) {
      if (unit.status.airborne || unit.landing) continue;
      if ((unit.x - mine.x).abs() <= unit.halfBody + _mineReach) return true;
    }
    return false;
  }

  void _detonate(_Mine mine) {
    final ability = mine.ability;
    _diveBonus.reset();
    if (ability.knockback > 0) {
      _diveBonus
        ..knockback = ability.knockback
        ..triggered = true;
    }
    _strikes.schedule(
      side: mine.side,
      origin: FixedOrigin(Vector2(mine.x, BattlefieldLayout.groundY - 4)),
      target: GroundPoint(side: mine.side.opponent, frontX: mine.x, aimY: BattlefieldLayout.groundY - 8),
      damage: _damage(mine.side, ability),
      windup: 0,
      mode: TurretMode.splash,
      splashRadius: ability.radius,
      bonus: _diveBonus.triggered ? _diveBonus : null,
    );
    mine.effect.detonate();
  }

  /// A charge rider, or a wave for a tide, from [side]'s base to the far
  /// edge.
  void _launchRider(BattleSide side, AbilityConfig ability) {
    final start = _layout.spawnX(side);
    final end = _layout.spawnX(side.opponent);
    if (ability.kind == AbilityKind.tide) {
      spawn(
        TideWave(
          side: side,
          speed: ability.speed,
          startX: start,
          endX: end,
          onSweep: (wave, fromX, toX) => _sweep(side, wave.struck, ability, fromX, toX),
        ),
      );
      return;
    }
    spawn(
      ChargeRider(
        side: side,
        speed: ability.speed,
        startX: start,
        endX: end,
        animator: riderAnimator(side, ability),
        onSweep: (rider, fromX, toX) => _sweep(side, rider.struck, ability, fromX, toX),
      ),
    );
  }

  /// Hits every enemy unit of [side] between [fromX] and [toX] that this
  /// rider or wave has not hit yet ([struck]): damage, a push back towards
  /// its own gate and the ability's stun.
  void _sweep(BattleSide side, Set<Object> struck, AbilityConfig ability, double fromX, double toX) {
    final low = math.min(fromX, toX);
    final high = math.max(fromX, toX);
    final victims = _registry.aliveOf(side.opponent);
    final gate = _layout.spawnX(side.opponent);
    // Walk backwards: a kill removes that unit from this very list.
    for (var i = victims.length - 1; i >= 0; i--) {
      final unit = victims[i];
      if (struck.contains(unit)) continue;
      if (unit.x + unit.halfBody < low || unit.x - unit.halfBody > high) continue;
      struck.add(unit);
      _strikes.hitNow(side, unit, _damage(side, ability));
      if (unit.isAlive) {
        final direction = unit.side == BattleSide.player ? 1 : -1;
        unit.knockBack(ability.knockback, gate - direction * unit.halfBody);
        unit.status.stun(ability.stunSeconds);
      }
    }
  }
}

/// An orbital beam on its way across the field.
class _Sweep {
  _Sweep({required this.side, required this.ability, required this.fromX, required this.toX});

  final BattleSide side;
  final AbilityConfig ability;
  final double fromX;
  final double toX;
  double elapsed = 0;
  double untilTick = 0;
  int ticked = 0;
}

/// One mine of a minefield, waiting on the ground.
class _Mine {
  _Mine({
    required this.side,
    required this.ability,
    required this.x,
    required this.armIn,
    required this.lifeLeft,
    required this.effect,
  });

  /// The side that laid it; it goes off under the other side's units.
  final BattleSide side;
  final AbilityConfig ability;
  final double x;
  double armIn;
  double lifeLeft;
  final MineEffect effect;
}
