import 'dart:math' as math;

import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/skill_config.dart';
import '../../../../data/config/models/unit_config.dart';
import 'status_effects.dart';

/// Runtime state of one skill on one unit.
class SkillState {
  SkillState(this.config) : timer = config.onSpawn ? 0 : config.interval;

  final SkillConfig config;

  /// Seconds until the next pulse or beam.
  double timer;

  /// Seconds until a last stand can start again.
  double cooldown = 0;

  /// Attacks counted by a strike skill.
  int attacks = 0;

  /// An opening strike fires once, unless it re-arms.
  bool spent = false;

  /// Seconds since this unit last attacked a unit, for re-arming.
  double sinceAttack = double.infinity;
}

/// What a unit's strike skills add to the attack it is starting. One
/// instance is reused for every attack, so nothing is allocated per hit.
class StrikeBonus {
  double damageMultiplier = 1;
  double stunSeconds = 0;
  int extraTargets = 0;
  double splashRadius = 0;
  double knockback = 0;
  UnitSizeClass? knockbackMaxSize;
  double burnDps = 0;
  double burnSeconds = 0;
  double suppress = 0;
  double suppressSeconds = 0;
  double expose = 0;
  double exposeSeconds = 0;
  double jamSeconds = 0;
  double lifesteal = 0;
  ProjectileStyle? projectile;

  /// The hit ignores the target's defense.
  bool armorPierce = false;

  /// True when some skill fired on this attack.
  bool triggered = false;

  void reset() {
    damageMultiplier = 1;
    stunSeconds = 0;
    extraTargets = 0;
    splashRadius = 0;
    knockback = 0;
    knockbackMaxSize = null;
    burnDps = 0;
    burnSeconds = 0;
    suppress = 0;
    suppressSeconds = 0;
    expose = 0;
    exposeSeconds = 0;
    jamSeconds = 0;
    lifesteal = 0;
    projectile = null;
    armorPierce = false;
    triggered = false;
  }

  void add(SkillConfig skill) {
    triggered = true;
    damageMultiplier *= skill.damageMultiplier;
    stunSeconds = math.max(stunSeconds, skill.stunSeconds);
    extraTargets = math.max(extraTargets, skill.extraTargets);
    splashRadius = math.max(splashRadius, skill.splashRadius);
    if (skill.knockback > knockback) {
      knockback = skill.knockback;
      knockbackMaxSize = skill.knockbackMaxSize;
    }
    burnDps = math.max(burnDps, skill.burnDps);
    burnSeconds = math.max(burnSeconds, skill.burnSeconds);
    suppress = math.max(suppress, skill.suppress);
    suppressSeconds = math.max(suppressSeconds, skill.suppressSeconds);
    expose = math.max(expose, skill.expose);
    exposeSeconds = math.max(exposeSeconds, skill.exposeSeconds);
    jamSeconds = math.max(jamSeconds, skill.jamSeconds);
    lifesteal = math.max(lifesteal, skill.lifesteal);
    projectile = skill.projectile ?? projectile;
    armorPierce = armorPierce || skill.armorPierce;
  }
}

/// The skills of one unit and their counters. Pure Dart; the skill system
/// and the combat system read and advance it.
class UnitSkills {
  UnitSkills(List<SkillConfig> skills) : states = List.unmodifiable([for (final skill in skills) SkillState(skill)]);

  static final UnitSkills none = UnitSkills(const []);

  final List<SkillState> states;

  bool get isEmpty => states.isEmpty;

  /// Passive defences from resilience, ranged block, plating and airborne
  /// skills.
  StatusEffects createStatus() {
    var ccImmune = false;
    var rangedReduction = 0.0;
    var plating = 0;
    var airborne = false;
    var meleeReduction = 0.0;
    double? blockInterval;
    for (final state in states) {
      final skill = state.config;
      switch (skill.kind) {
        case SkillKind.resilience:
          ccImmune = ccImmune || skill.ccImmune;
          rangedReduction = math.max(rangedReduction, skill.rangedDamageReduction);
        case SkillKind.rangedBlock:
          blockInterval = blockInterval == null ? skill.cooldown : math.min(blockInterval, skill.cooldown);
        case SkillKind.plating:
          plating = math.max(plating, skill.amount.round());
        case SkillKind.airborne:
          airborne = true;
          meleeReduction = math.max(meleeReduction, skill.damageReduction);
        default:
          break;
      }
    }
    return StatusEffects(
      ccImmune: ccImmune,
      rangedReduction: rangedReduction,
      blockInterval: blockInterval,
      plating: plating,
      airborne: airborne,
      meleeReduction: meleeReduction,
    );
  }

  /// Counts the attack the unit starts now and fills [bonus] with what its
  /// strike skills add: every Nth attack, or the opening one (again after
  /// rearmSeconds without attacking, when the skill re-arms).
  void nextAttack(StrikeBonus bonus) {
    bonus.reset();
    for (final state in states) {
      final skill = state.config;
      if (skill.kind != SkillKind.strike) continue;
      state.attacks += 1;
      final fires = switch (skill.trigger) {
        StrikeTrigger.every => skill.every > 0 && state.attacks % skill.every == 0,
        StrikeTrigger.opening => !state.spent || (skill.rearmSeconds > 0 && state.sinceAttack >= skill.rearmSeconds),
      };
      if (skill.trigger == StrikeTrigger.opening) state.spent = true;
      state.sinceAttack = 0;
      if (fires) bonus.add(skill);
    }
  }

  /// Share of melee damage reflected to the attacker (0 for most units).
  double get thornsReflect {
    var reflect = 0.0;
    for (final state in states) {
      if (state.config.kind == SkillKind.thorns) reflect = math.max(reflect, state.config.reflect);
    }
    return reflect;
  }

  /// Share of shot damage deflected back to the shooter (0 for most units).
  double get rangedReflect {
    var reflect = 0.0;
    for (final state in states) {
      if (state.config.kind == SkillKind.deflect) reflect = math.max(reflect, state.config.reflect);
    }
    return reflect;
  }

  /// Damage factor for blows at a base (1 for most units).
  double get baseDamageMultiplier {
    var factor = 1.0;
    for (final state in states) {
      if (state.config.kind == SkillKind.siege) factor *= state.config.baseDamageMultiplier;
    }
    return factor;
  }

  /// A reassemble skill not used yet, now used up; null when the unit has
  /// none left, so this fall is its last.
  SkillConfig? takeReassemble() {
    for (final state in states) {
      if (state.config.kind != SkillKind.reassemble || state.spent) continue;
      state.spent = true;
      return state.config;
    }
    return null;
  }

  /// The speed boost a kill grants, if any skill gives one.
  SkillConfig? get killHasteSkill {
    for (final state in states) {
      if (state.config.killHaste > 0) return state.config;
    }
    return null;
  }
}
