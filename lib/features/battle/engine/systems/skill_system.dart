import 'dart:ui';

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/skill_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../effects/skill_effects.dart';
import '../entities/combat_target.dart';
import '../entities/unit_component.dart';
import '../game/battlefield_layout.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Runs unit skills. Strike skills change attacks as they start
/// ([prepareAttack]) and land ([applyHit]); everything else ticks here once
/// per frame: status timers and burns, pulses (heal, shield, war cry,
/// cleansing), last stands, formations, beams and volleys. Thorns answer
/// melee hits as they land. Skills only ever touch units; the one exception
/// is a siege skill, which makes blows at a base hit harder.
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

  /// Counts the attack [unit] starts now and returns what its strike skills
  /// add to it. Blows at a base are plain (they neither count towards an
  /// every-Nth skill nor spend an opening strike), except for a siege
  /// skill's damage factor. The returned object is reused: read it before
  /// the next call.
  StrikeBonus prepareAttack(UnitComponent unit, {required bool atUnit}) {
    if (atUnit) {
      unit.skills.nextAttack(_bonus);
    } else {
      _bonus
        ..reset()
        ..damageMultiplier = unit.skills.baseDamageMultiplier;
    }
    return _bonus;
  }

  /// A strike hit [victim] for [taken] HP: stun, burn and knockback for a
  /// unit still standing, and thorns hitting a melee attacker back.
  void applyHit(Strike strike, UnitComponent victim, int taken) {
    if (strike.hasEffects && victim.isAlive) {
      victim.status
        ..stun(strike.stunSeconds)
        ..burn(strike.burnDps, strike.burnSeconds);
      final maxSize = strike.knockbackMaxSize;
      if (strike.knockback > 0 && (maxSize == null || victim.config.sizeClass.index <= maxSize.index)) {
        victim.knockBack(strike.knockback, _gateLimit(victim));
      }
    }
    final attacker = strike.attacker;
    if (taken <= 0 || strike.ranged || attacker == null || !attacker.isAlive) return;
    final reflect = victim.skills.thornsReflect;
    if (reflect <= 0) return;
    final back = (taken * reflect).round();
    // Straight through hitNow: reflected damage never triggers thorns again.
    if (back > 0) _strikes().hitNow(victim.side, attacker, back, trueDamage: true, by: victim);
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
        if (unit.skills.isEmpty) continue;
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
        if (unit.status.stunned) return;
        if (state.timer > 0) state.timer -= dt;
        if (state.timer <= 0 && _fireBeam(unit, skill)) state.timer = skill.interval;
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
      case SkillKind.strike:
        if (skill.rearmSeconds > 0) state.sinceAttack += dt;
      case SkillKind.rangedBlock:
      case SkillKind.resilience:
      case SkillKind.thorns:
      case SkillKind.siege:
        break;
    }
  }

  void _pulse(UnitComponent caster, SkillConfig skill) {
    final allies = _registry.aliveOf(caster.side);
    final color = switch (skill.effect) {
      PulseEffect.heal => GamePalette.heal,
      PulseEffect.shield => GamePalette.ward,
      PulseEffect.damageBuff => GamePalette.amber,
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

  /// Fires when an enemy unit stands on the beam's path; every enemy unit
  /// along it is hit once. Returns whether it fired.
  bool _fireBeam(UnitComponent unit, SkillConfig skill) {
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
      _strikes().hitNow(unit.side, enemy, skill.damage, ranged: true, by: unit);
    }
    spawn(
      BeamFlashEffect(
        from: Vector2(unit.x + direction * unit.halfBody * 0.2, unit.y - unit.height * 0.55),
        to: Vector2(to, BattlefieldLayout.groundY - 30),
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
      );
      shots++;
    }
    return shots > 0;
  }

  /// Knockbacks stop at the victim's own gate.
  double _gateLimit(UnitComponent unit) {
    final direction = unit.side == BattleSide.player ? 1 : -1;
    return _layout.spawnX(unit.side) - direction * unit.halfBody;
  }

  void _ring(UnitComponent at, double radius, Color color) =>
      spawn(SkillRingEffect(at: Vector2(at.x, at.y - 10), radius: radius, color: color));
}
