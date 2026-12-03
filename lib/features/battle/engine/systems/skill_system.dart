import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/skill_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../ai/unit_brain.dart';
import '../effects/projectile_effect.dart';
import '../effects/skill_effects.dart';
import '../entities/combat_target.dart';
import '../entities/unit_component.dart';
import '../game/battlefield_layout.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Runs unit skills. Strike skills change attacks as they start
/// ([prepareAttack]) and land ([applyHit]); everything else ticks here once
/// per frame: status timers and burns, pulses (heal, shield, war cry,
/// cleansing), last stands, formations, beams, volleys, artillery calls and
/// smoke screens. Thorns answer melee hits as they land. Skills only ever
/// touch units; the one exception is a siege skill, which makes blows at a
/// base hit harder.
class SkillSystem {
  SkillSystem({
    required UnitRegistry registry,
    required StrikeQueue Function() strikes,
    required BattlefieldLayout layout,
    required this.spawn,
  }) : _registry = registry,
       _strikes = strikes,
       _layout = layout;

  final UnitRegistry _registry;

  /// Late-bound: the strike queue reports hits back to this system.
  final StrikeQueue Function() _strikes;
  final BattlefieldLayout _layout;
  final void Function(Component component) spawn;

  final StrikeBonus _bonus = StrikeBonus();

  /// A dug-in unit keeps its guard this long after it sets off again.
  static const double _entrenchHold = 0.2;

  /// Artillery shells fall from this high, coming in from the caller's
  /// side, a beat apart.
  static const double _shellStartY = -80;
  static const double _shellLead = 260;
  static const double _shellGap = 0.18;

  /// Enemies within this many blast radii of each other count as one group
  /// when an artillery call picks its spot.
  static const double _groupReach = 1.5;

  /// A soul drain shows a wisp flying back to the attacker only when it
  /// heals at least this much, so small heals do not fill the screen.
  static const int _drainMoteMin = 3;

  /// Counts the attack [unit] starts now and returns what its strike skills
  /// add to it. Blows at a base are plain (they neither count towards an
  /// every-Nth skill nor spend an opening strike), except for a siege
  /// skill's damage factor. The returned object is reused: read it before
  /// the next call.
  StrikeBonus prepareAttack(UnitComponent unit, {required bool atUnit}) {
    // A jammed unit swings plainly and its counters stand still.
    if (atUnit && !unit.status.jammed) {
      unit.skills.nextAttack(_bonus);
    } else {
      _bonus
        ..reset()
        ..damageMultiplier = unit.skills.baseDamageMultiplier;
    }
    return _bonus;
  }

  /// A strike hit [victim] for [taken] HP: stun, burn, suppression, target
  /// lock, EMP and knockback for a unit still standing; soul drain healing
  /// the attacker by a share of [taken]; then thorns hitting a melee
  /// attacker back, or a deflector sending part of a shot back to its
  /// shooter.
  void applyHit(Strike strike, UnitComponent victim, int taken) {
    if (strike.hasEffects && victim.isAlive) {
      victim.status
        ..stun(strike.stunSeconds)
        ..burn(strike.burnDps, strike.burnSeconds)
        ..suppress(strike.suppress, strike.suppressSeconds)
        ..expose(strike.expose, strike.exposeSeconds)
        ..jam(strike.jamSeconds);
      final maxSize = strike.knockbackMaxSize;
      if (strike.knockback > 0 && (maxSize == null || victim.config.sizeClass.index <= maxSize.index)) {
        victim.knockBack(strike.knockback, _gateLimit(victim));
      }
    }
    final attacker = strike.attacker;
    if (taken <= 0 || attacker == null || !attacker.isAlive) return;
    final drain = math.max(strike.lifesteal, attacker.status.drainShare);
    if (drain > 0) {
      final healed = attacker.heal((taken * drain).round());
      if (healed >= _drainMoteMin) {
        spawn(SoulDrainEffect(from: Vector2(victim.x, victim.aimY), to: Vector2(attacker.x, attacker.aimY)));
      }
    }
    final reflect = strike.ranged
        ? (victim.status.jammed ? 0.0 : victim.skills.rangedReflect)
        : victim.skills.thornsReflect;
    if (reflect <= 0) return;
    final back = (taken * reflect).round();
    if (back <= 0) return;
    if (strike.ranged) victim.flashDeflect();
    // Straight through hitNow: reflected damage never bounces back again.
    _strikes().hitNow(victim.side, attacker, back, trueDamage: true, by: victim);
  }

  /// A unit just landed a killing blow.
  void onKill(UnitComponent? killer) {
    if (killer == null || !killer.isAlive) return;
    final skill = killer.skills.killHasteSkill;
    if (skill != null) killer.status.hasten(skill.killHaste, skill.killHasteSeconds);
  }

  void update(double dt) {
    for (final side in BattleSide.values) {
      _tickStatus(side, dt);
    }
    for (final side in BattleSide.values) {
      final units = _registry.aliveOf(side);
      for (var i = 0; i < units.length; i++) {
        final unit = units[i];
        // An EMP shuts every skill down while it lasts.
        if (unit.skills.isEmpty || unit.status.jammed) continue;
        for (final state in unit.skills.states) {
          _tickSkill(unit, state, dt);
        }
      }
    }
  }

  /// Advances every unit's effects; burns deal their damage here, credited
  /// to the side that set the fire.
  void _tickStatus(BattleSide side, double dt) {
    final units = _registry.aliveOf(side);
    // Walk backwards: a burn kill removes that unit from this very list.
    for (var i = units.length - 1; i >= 0; i--) {
      final unit = units[i];
      final burn = unit.status.tick(dt);
      if (burn > 0) _strikes().hitNow(side.opponent, unit, burn, trueDamage: true);
      final healing = unit.status.takeHealing();
      if (healing > 0) unit.heal(healing);
    }
  }

  void _tickSkill(UnitComponent unit, SkillState state, double dt) {
    final skill = state.config;
    switch (skill.kind) {
      case SkillKind.pulse:
        if (unit.status.stunned) return;
        state.timer -= dt;
        if (state.timer > 0) return;
        state.timer += skill.interval;
        _pulse(unit, skill);
      case SkillKind.beam:
      case SkillKind.vent:
        if (unit.status.stunned) return;
        if (state.timer > 0) state.timer -= dt;
        if (state.timer <= 0 && _fireLine(unit, skill)) state.timer = skill.interval;
      case SkillKind.entrench:
        // Standing still (waiting in line, fighting, stunned) digs the unit in.
        if (unit.brain.state == UnitState.move) {
          state.timer = 0;
        } else {
          state.timer += dt;
          if (state.timer >= skill.delay) unit.status.guard(skill.damageReduction, _entrenchHold);
        }
      case SkillKind.lastStand:
        if (state.cooldown > 0) state.cooldown -= dt;
        if (state.cooldown <= 0 && unit.hp < unit.stats.maxHp * skill.hpThreshold) {
          unit.status.guard(skill.damageReduction, skill.duration);
          state.cooldown = skill.cooldown;
        }
      case SkillKind.formation:
        unit.status.formationDefense = _formationBonus(unit, skill);
      case SkillKind.volley:
        if (unit.status.stunned) return;
        if (state.timer > 0) state.timer -= dt;
        if (state.timer <= 0 && _fireVolley(unit, skill)) state.timer = skill.interval;
      case SkillKind.frenzy:
        unit.status.frenzyBonus = unit.hp < unit.stats.maxHp * skill.hpThreshold ? skill.amount : 0;
      case SkillKind.artillery:
        if (unit.status.stunned) return;
        if (state.timer > 0) state.timer -= dt;
        if (state.timer <= 0 && _callArtillery(unit, skill)) state.timer = skill.interval;
      case SkillKind.smokeScreen:
        if (state.cooldown > 0) state.cooldown -= dt;
        if (state.cooldown <= 0 && unit.hp < unit.stats.maxHp * skill.hpThreshold) {
          _smokeScreen(unit, skill);
          state.cooldown = skill.cooldown;
        }
      case SkillKind.barrier:
        // Full on arrival, then refilled after a spell without being hit.
        final full = skill.amount.round();
        if (state.spent && unit.status.sinceHit < skill.delay) return;
        if (unit.status.shield < full) {
          if (state.spent) _ring(unit, unit.halfBody + 24, GamePalette.ward);
          unit.status.addShield(full);
        }
        state.spent = true;
      case SkillKind.strike:
        if (skill.rearmSeconds > 0) state.sinceAttack += dt;
      case SkillKind.rangedBlock:
      case SkillKind.resilience:
      case SkillKind.thorns:
      case SkillKind.siege:
      case SkillKind.plating:
      case SkillKind.airborne:
      case SkillKind.deflect:
      case SkillKind.reassemble:
        break;
    }
  }

  void _pulse(UnitComponent caster, SkillConfig skill) {
    final allies = _registry.aliveOf(caster.side);
    final color = switch (skill.effect) {
      PulseEffect.heal => GamePalette.heal,
      PulseEffect.shield => GamePalette.ward,
      PulseEffect.damageBuff => GamePalette.amber,
      PulseEffect.rally => GamePalette.ember,
      PulseEffect.regen => GamePalette.heal,
      PulseEffect.drain => GamePalette.soul,
    };
    switch (skill.target) {
      case PulseTarget.all:
        var touched = false;
        for (final ally in allies) {
          if (_reaches(caster, ally, skill.radius) && _apply(ally, skill)) touched = true;
        }
        if (touched) _ring(caster, skill.radius, color);
      case PulseTarget.lowestHp:
        UnitComponent? weakest;
        var lowest = double.infinity;
        for (final ally in allies) {
          if (!_reaches(caster, ally, skill.radius)) continue;
          final share = ally.hp / ally.stats.maxHp;
          if (share < lowest) {
            lowest = share;
            weakest = ally;
          }
        }
        if (weakest != null && _apply(weakest, skill)) _ring(weakest, weakest.halfBody + 30, color);
    }
  }

  /// Returns whether the effect changed anything.
  bool _apply(UnitComponent ally, SkillConfig skill) {
    switch (skill.effect) {
      case PulseEffect.heal:
        final healed = ally.heal(skill.amount.round()) > 0;
        final cleansed = skill.cleanse && ally.status.cleanse();
        return healed || cleansed;
      case PulseEffect.shield:
        ally.status.addShield(skill.amount.round());
        return true;
      case PulseEffect.damageBuff:
        ally.status.boostDamage(skill.amount, skill.duration);
        return true;
      case PulseEffect.rally:
        ally.status.rally(skill.amount, skill.duration);
        return true;
      case PulseEffect.regen:
        // Nothing to mend on a unit at full HP.
        if (ally.hp >= ally.stats.maxHp) return false;
        ally.status.regen(skill.amount, skill.duration);
        return true;
      case PulseEffect.drain:
        ally.status.drain(skill.amount, skill.duration);
        return true;
    }
  }

  bool _reaches(UnitComponent caster, UnitComponent ally, double radius) =>
      (ally.x - caster.x).abs() <= radius + ally.halfBody;

  int _formationBonus(UnitComponent unit, SkillConfig skill) {
    var bonus = 0;
    for (final ally in _registry.aliveOf(unit.side)) {
      if (identical(ally, unit) || ally.config.id != unit.config.id) continue;
      final gap = (ally.x - unit.x).abs() - ally.halfBody - unit.halfBody;
      if (gap <= skill.radius) bonus += skill.defensePerAlly;
    }
    return bonus > skill.maxBonus ? skill.maxBonus : bonus;
  }

  /// A beam (light, a ranged hit) or a vent (scalding steam that burns):
  /// fires when an enemy unit stands on its path, and every enemy unit along
  /// it is hit once. Returns whether it fired.
  bool _fireLine(UnitComponent unit, SkillConfig skill) {
    final steam = skill.kind == SkillKind.vent;
    final direction = unit.side == BattleSide.player ? 1.0 : -1.0;
    final from = unit.x;
    final to = unit.frontX + direction * skill.length;
    final low = from < to ? from : to;
    final high = from < to ? to : from;
    final enemies = _registry.aliveOf(unit.side.opponent);
    var anyone = false;
    for (final enemy in enemies) {
      if (enemy.x + enemy.halfBody >= low && enemy.x - enemy.halfBody <= high) {
        anyone = true;
        break;
      }
    }
    if (!anyone) return false;
    // Walk backwards: a kill removes that unit from this very list.
    for (var i = enemies.length - 1; i >= 0; i--) {
      final enemy = enemies[i];
      if (enemy.x + enemy.halfBody < low || enemy.x - enemy.halfBody > high) continue;
      _strikes().hitNow(unit.side, enemy, skill.damage, ranged: !steam, by: unit);
      if (steam && enemy.isAlive) enemy.status.burn(skill.burnDps, skill.burnSeconds);
    }
    spawn(
      steam
          ? SteamBlastEffect(
              at: Vector2(unit.frontX, unit.y - unit.height * 0.32),
              length: skill.length,
              direction: direction,
            )
          : BeamFlashEffect(
              from: Vector2(unit.x + direction * unit.halfBody * 0.2, unit.y - unit.height * 0.55),
              to: Vector2(to, BattlefieldLayout.groundY - 30),
              energy: isEnergy(skill.projectile),
            ),
    );
    return true;
  }

  /// Arrows at up to [SkillConfig.count] enemy units within
  /// [SkillConfig.range] in front, frontmost first, a beat apart. Returns
  /// whether anything was in reach.
  bool _fireVolley(UnitComponent unit, SkillConfig skill) {
    var shots = 0;
    for (final enemy in _registry.aliveOf(unit.side.opponent)) {
      if (shots >= skill.count) break;
      // Enemies are ordered frontmost first, so the first one out of range
      // means the rest are too.
      if (forwardGap(unit.side, unit.frontX, enemy.frontX) > skill.range) break;
      _strikes().schedule(
        side: unit.side,
        origin: unit,
        target: enemy,
        damage: skill.damage,
        windup: 0.12 * shots,
        projectile: skill.projectile ?? ProjectileStyle.arrow,
        mode: skill.splashRadius > 0 ? TurretMode.splash : TurretMode.single,
        splashRadius: skill.splashRadius,
      );
      shots++;
    }
    return shots > 0;
  }

  /// Marks the enemy unit within [SkillConfig.range] ahead that has the most
  /// enemies around it (the front one wins a tie) with red smoke, and calls
  /// [SkillConfig.count] shells down around it, the first landing about
  /// [SkillConfig.delay] seconds later. Shells already called still fall if
  /// the caller dies. Returns whether anyone was in reach.
  bool _callArtillery(UnitComponent unit, SkillConfig skill) {
    final enemies = _registry.aliveOf(unit.side.opponent);
    UnitComponent? mark;
    var crowd = 0;
    for (final enemy in enemies) {
      // Enemies are ordered frontmost first, so the first one out of range
      // means the rest are too.
      if (forwardGap(unit.side, unit.frontX, enemy.frontX) > skill.range) break;
      var near = 0;
      for (final other in enemies) {
        if ((other.x - enemy.x).abs() <= skill.radius * _groupReach) near++;
      }
      if (near > crowd) {
        crowd = near;
        mark = enemy;
      }
    }
    if (mark == null) return false;
    final direction = unit.side == BattleSide.player ? 1.0 : -1.0;
    final centre = mark.x;
    spawn(SmokeMarkerEffect(at: Vector2(centre, BattlefieldLayout.groundY), seconds: skill.delay + 0.5));
    final spread = skill.radius * 0.8;
    final speed = ProjectileEffect.speedOf(ProjectileStyle.shell);
    for (var i = 0; i < skill.count; i++) {
      final offset = (i - (skill.count - 1) / 2) * spread;
      final x = (centre + direction * offset).clamp(0.0, _layout.worldWidth);
      final from = Vector2(x - direction * _shellLead, _shellStartY);
      final to = Vector2(x, BattlefieldLayout.groundY - 6);
      final flight = from.distanceTo(to) / speed;
      _strikes().schedule(
        side: unit.side,
        origin: FixedOrigin(from),
        target: GroundPoint(side: unit.side.opponent, frontX: x, aimY: to.y),
        damage: skill.damage,
        windup: math.max(0, skill.delay - flight) + _shellGap * i,
        projectile: ProjectileStyle.shell,
        mode: TurretMode.splash,
        splashRadius: skill.radius,
      );
    }
    return true;
  }

  /// Smoke around [unit]: it and every ally within [SkillConfig.radius]
  /// take [SkillConfig.amount] less damage from shots for
  /// [SkillConfig.duration] seconds.
  void _smokeScreen(UnitComponent unit, SkillConfig skill) {
    for (final ally in _registry.aliveOf(unit.side)) {
      if (_reaches(unit, ally, skill.radius)) ally.status.cover(skill.amount, skill.duration);
    }
    spawn(
      SmokeScreenEffect(at: Vector2(unit.x, BattlefieldLayout.groundY), radius: skill.radius, seconds: skill.duration),
    );
  }

  /// Knockbacks stop at the victim's own gate.
  double _gateLimit(UnitComponent unit) {
    final direction = unit.side == BattleSide.player ? 1 : -1;
    return _layout.spawnX(unit.side) - direction * unit.halfBody;
  }

  void _ring(UnitComponent at, double radius, Color color) =>
      spawn(SkillRingEffect(at: Vector2(at.x, at.y - 10), radius: radius, color: color));
}
