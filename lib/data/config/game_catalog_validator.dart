import 'game_catalog.dart';
import 'models/ability_config.dart';
import 'models/skill_config.dart';
import 'models/stage_config.dart';
import 'models/turret_config.dart';
import 'models/unit_config.dart';

/// Clips every unit / turret animation set must provide.
const unitClips = ['idle', 'walk', 'attack', 'hurt', 'death'];
const turretClips = ['idle', 'attack'];

/// Units with a longer reach than this are ranged and need a projectile.
/// Long melee weapons (the Colossus spear, 70) stay under it.
const meleeRangeLimit = 100.0;

/// Cross-file consistency checks. Returns every problem found, so a broken
/// config can be fixed in one pass instead of one error at a time.
class GameCatalogValidator {
  const GameCatalogValidator();

  List<String> validate(GameCatalog catalog) {
    final errors = <String>[];
    _checkUniqueIds('realm', catalog.realms.map((r) => r.id), errors);
    _checkUniqueIds('era', catalog.eras.map((e) => e.id), errors);
    _checkUniqueIds('unit', catalog.units.map((u) => u.id), errors);
    _checkUniqueIds('difficulty', catalog.difficulties.map((d) => d.id), errors);
    _checkUniqueIds('stage', catalog.stages.map((s) => s.id), errors);
    _checkUniqueIds('turret', catalog.turrets.map((t) => t.id), errors);
    _checkUniqueIds('ability', catalog.abilities.map((a) => a.id), errors);
    _checkUniqueIds('AI profile', catalog.aiProfiles.map((p) => p.profile.name), errors);
    _checkUniqueIds('skill', catalog.skills.map((s) => s.id), errors);
    _checkRealms(catalog, errors);
    _checkEras(catalog, errors);
    _checkUnits(catalog, errors);
    _checkTurrets(catalog, errors);
    _checkAbilities(catalog, errors);
    _checkAiProfiles(catalog, errors);
    _checkSkills(catalog, errors);
    _checkDifficulties(catalog, errors);
    _checkStages(catalog, errors);
    _checkRules(catalog, errors);
    _checkSecondaryMotion(catalog, errors);
    return errors;
  }

  void _checkSecondaryMotion(GameCatalog catalog, List<String> errors) {
    final secondary = catalog.animations.secondary;
    if (secondary.sway < 0 || secondary.swayPeriod <= 0) {
      errors.add('animations.json secondary: sway must not be negative and swayPeriod must be positive');
    }
    for (final MapEntry(key: part, value: spring) in secondary.parts.entries) {
      if (spring.frequency <= 0 || spring.damping < 0 || spring.max < 0 || spring.follow < 0 || spring.follow > 1) {
        errors.add(
          'animations.json secondary part "$part" needs a positive frequency, a damping and max of at least 0, '
          'and a follow between 0 and 1',
        );
      }
    }
  }

  void _checkUniqueIds(String kind, Iterable<String> ids, List<String> errors) {
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) errors.add('Duplicate $kind id "$id"');
    }
  }

  void _checkRealms(GameCatalog catalog, List<String> errors) {
    if (catalog.firstPlayableRealm == null) {
      errors.add('No playable realm');
    }
    for (final realm in catalog.realms) {
      if (realm.playable && realm.eraIds.isEmpty) {
        errors.add('Realm "${realm.id}" is playable but has no eras');
      }
      final matches = catalog.stagesOf(realm, mode: StageMode.match).length;
      if (realm.playable && matches != 1) {
        errors.add('Playable realm "${realm.id}" needs exactly one main battle (stage mode "match"), found $matches');
      }
      for (final eraId in realm.eraIds) {
        final era = catalog.findEra(eraId);
        if (era == null) {
          errors.add('Realm "${realm.id}" lists unknown era "$eraId"');
        } else if (era.realmId != realm.id) {
          errors.add('Era "$eraId" is listed by realm "${realm.id}" but belongs to "${era.realmId}"');
        }
      }
      final eras = catalog.erasOf(realm);
      for (var i = 0; i < eras.length; i++) {
        final era = eras[i];
        final isLast = i == eras.length - 1;
        if (era.order != i + 1) {
          errors.add('Era "${era.id}" has order ${era.order}, expected ${i + 1}');
        }
        if (isLast && era.xpToEvolve != null) {
          errors.add('Era "${era.id}" is the last era of "${realm.id}", so xpToEvolve must be null');
        }
        final xp = era.xpToEvolve;
        if (!isLast && (xp == null || xp <= 0)) {
          errors.add('Era "${era.id}" needs a positive xpToEvolve');
        }
      }
      if (realm.playable && eras.isNotEmpty && !eras.first.designed) {
        errors.add('The first era of playable realm "${realm.id}" must be designed');
      }
    }
  }

  void _checkEras(GameCatalog catalog, List<String> errors) {
    final expectedRegular = catalog.rules.regularUnitsPerEra;
    for (final era in catalog.eras) {
      if (catalog.findRealm(era.realmId) == null) {
        errors.add('Era "${era.id}" references unknown realm "${era.realmId}"');
      }
      if (era.baseMaxHp <= 0) {
        errors.add('Era "${era.id}" needs a positive baseMaxHp');
      }
      if (era.passiveGoldPerSecond < 0) {
        errors.add('Era "${era.id}" must not have a negative passiveGoldPerSecond');
      }
      if (era.defenseScaling <= 0) {
        errors.add('Era "${era.id}" needs a positive defenseScaling');
      }
      for (final unitId in era.unitIds) {
        final unit = catalog.findUnit(unitId);
        if (unit == null) {
          errors.add('Era "${era.id}" lists unknown unit "$unitId"');
        } else {
          if (unit.eraId != era.id) {
            errors.add('Unit "$unitId" is listed by era "${era.id}" but belongs to "${unit.eraId}"');
          }
          if (unit.isSuper) {
            errors.add('Unit "$unitId" is a super unit and must be set as superUnitId, not in unitIds');
          }
        }
      }
      final superId = era.superUnitId;
      if (superId != null) {
        final unit = catalog.findUnit(superId);
        if (unit == null) {
          errors.add('Era "${era.id}" has unknown super unit "$superId"');
        } else if (!unit.isSuper || unit.eraId != era.id) {
          errors.add('Unit "$superId" must be a super unit of era "${era.id}"');
        }
      }
      for (final turretId in era.turretIds) {
        final turret = catalog.findTurret(turretId);
        if (turret == null) {
          errors.add('Era "${era.id}" lists unknown turret "$turretId"');
        } else if (turret.eraId != era.id) {
          errors.add('Turret "$turretId" is listed by era "${era.id}" but belongs to "${turret.eraId}"');
        }
      }
      if (era.designed) {
        if (era.unitIds.length != expectedRegular) {
          errors.add('Era "${era.id}" has ${era.unitIds.length} regular units, expected $expectedRegular');
        }
        if (superId == null) {
          errors.add('Era "${era.id}" is designed but has no super unit');
        }
        if (era.turretIds.isEmpty) {
          errors.add('Era "${era.id}" is designed but has no turrets');
        }
        if (era.abilityId == null) {
          errors.add('Era "${era.id}" is designed but has no era ability');
        }
      }
      final abilityId = era.abilityId;
      if (abilityId != null) {
        final ability = catalog.findAbility(abilityId);
        if (ability == null) {
          errors.add('Era "${era.id}" has unknown ability "$abilityId"');
        } else if (ability.eraId != era.id) {
          errors.add('Ability "$abilityId" is used by era "${era.id}" but belongs to "${ability.eraId}"');
        }
      }
    }
  }

  void _checkUnits(GameCatalog catalog, List<String> errors) {
    for (final unit in catalog.units) {
      final where = 'Unit "${unit.id}"';
      if (catalog.findEra(unit.eraId) == null) {
        errors.add('$where references unknown era "${unit.eraId}"');
      }
      if (unit.isSuper != (unit.role == UnitRole.superUnit)) {
        errors.add('$where: isSuper and role "superUnit" must agree');
      }
      if (unit.isSuper && unit.maxOnField == null) {
        errors.add('$where is a super unit and needs maxOnField');
      }
      if (unit.summonCost <= 0) errors.add('$where needs a positive summonCost');
      if (unit.summonCooldown < 0) errors.add('$where has a negative summonCooldown');
      final stats = unit.stats;
      if (stats.hp <= 0) errors.add('$where needs positive hp');
      if (stats.damage < 0 || stats.defense < 0) errors.add('$where has negative damage or defense');
      if (stats.moveSpeed <= 0 || stats.attackSpeed <= 0 || stats.attackRange <= 0) {
        errors.add('$where needs positive moveSpeed, attackSpeed and attackRange');
      } else if (unit.attackWindup <= 0 || unit.attackWindup >= 1 / stats.attackSpeed) {
        errors.add('$where: attackWindup must be above 0 and below the time between attacks');
      }
      if (stats.attackRange > meleeRangeLimit && unit.projectile == null) {
        errors.add('$where is ranged and needs a projectile');
      }
      _checkAnimationSet(catalog, where, unit.animationSet, unitClips, errors);
      final seenSkills = <String>{};
      for (final skillId in unit.skillIds) {
        if (catalog.findSkill(skillId) == null) errors.add('$where has unknown skill "$skillId"');
        if (!seenSkills.add(skillId)) errors.add('$where lists skill "$skillId" twice');
      }
    }
  }

  void _checkTurrets(GameCatalog catalog, List<String> errors) {
    for (final turret in catalog.turrets) {
      final where = 'Turret "${turret.id}"';
      if (catalog.findEra(turret.eraId) == null) {
        errors.add('$where references unknown era "${turret.eraId}"');
      }
      if (turret.cost <= 0 || turret.damage <= 0 || turret.fireInterval <= 0 || turret.range <= 0) {
        errors.add('$where needs positive cost, damage, fireInterval and range');
      }
      if (turret.windup < 0 || (turret.mode != TurretMode.beam && turret.windup >= turret.fireInterval)) {
        errors.add('$where: windup must be at least 0 and below fireInterval');
      }
      switch (turret.mode) {
        case TurretMode.splash when turret.splashRadius <= 0:
          errors.add('$where uses splash mode and needs a positive splashRadius');
        case TurretMode.pierce when turret.pierceCount < 2:
          errors.add('$where uses pierce mode and needs pierceCount of at least 2');
        case TurretMode.beam when turret.rampPerSecond < 0 || turret.rampMax < 0:
          errors.add('$where: beam ramp values must not be negative');
        case TurretMode.salvo when turret.salvoCount < 2 || turret.splashRadius <= 0:
          errors.add('$where uses salvo mode and needs salvoCount of at least 2 and a positive splashRadius');
        case TurretMode.chain
            when turret.chainCount < 1 || turret.chainRange <= 0 || turret.chainFalloff <= 0 || turret.chainFalloff > 1:
          errors.add(
            '$where uses chain mode and needs chainCount of at least 1, a positive chainRange and a chainFalloff in (0, 1]',
          );
        default:
          break;
      }
      _checkAnimationSet(catalog, where, turret.animationSet, turretClips, errors);
    }
  }

  void _checkAbilities(GameCatalog catalog, List<String> errors) {
    for (final ability in catalog.abilities) {
      final where = 'Ability "${ability.id}"';
      final era = catalog.findEra(ability.eraId);
      if (era == null) {
        errors.add('$where references unknown era "${ability.eraId}"');
      }
      final xpToEvolve = era?.xpToEvolve;
      if (ability.xpCost < 0) {
        errors.add('$where must not have a negative xpCost');
      } else if (xpToEvolve != null && ability.xpCost >= xpToEvolve) {
        errors.add('$where costs ${ability.xpCost} XP, which must be below the $xpToEvolve XP its era needs to evolve');
      }
      // An airdrop lands units instead of dealing damage itself.
      final dealsDamage = ability.kind != AbilityKind.airdrop;
      if (ability.cooldown <= 0 ||
          (dealsDamage ? ability.damage <= 0 : ability.damage < 0) ||
          ability.count <= 0 ||
          ability.duration < 0) {
        errors.add('$where needs positive cooldown, damage and count, and a duration of at least 0');
      }
      if (ability.kind == AbilityKind.airdrop) _checkAirdrop(catalog, ability, where, errors);
      switch (ability.kind) {
        case AbilityKind.singularity when ability.radius <= 0 || ability.length <= 0 || ability.duration <= 0:
          errors.add('$where is a singularity and needs a positive radius, length and duration');
        case AbilityKind.meteorShower when ability.radius <= 0:
          errors.add('$where is a meteor shower and needs a positive radius');
        case AbilityKind.charge when ability.speed <= 0 || ability.knockback < 0:
          errors.add('$where is a charge and needs a positive speed and a knockback of at least 0');
        case AbilityKind.tide
            when ability.speed <= 0 || ability.count < 1 || ability.knockback < 0 || ability.stunSeconds < 0:
          errors.add(
            '$where is a tide and needs a positive speed, at least one wave, and a knockback and stunSeconds '
            'of at least 0',
          );
        case AbilityKind.broadside when ability.radius <= 0 || ability.length <= 0 || ability.knockback < 0:
          errors.add('$where is a broadside and needs a positive radius and length, and a knockback of at least 0');
        case AbilityKind.minefield
            when ability.radius <= 0 || ability.length <= 0 || ability.duration <= 0 || ability.knockback < 0:
          errors.add(
            '$where is a minefield and needs a positive radius, length and duration, and a knockback of at least 0',
          );
        case AbilityKind.orbitalBeam when ability.radius <= 0 || ability.length <= 0 || ability.duration <= 0:
          errors.add('$where is an orbital beam and needs a positive radius, length and duration');
        case AbilityKind.falconDive when ability.stunSeconds < 0:
          errors.add('$where is a falcon dive and must not have a negative stunSeconds');
        case AbilityKind.eruption
            when ability.radius <= 0 ||
                ability.length <= 0 ||
                ability.knockback < 0 ||
                ability.burnDps < 0 ||
                ability.burnSeconds < 0 ||
                (ability.burnDps > 0) != (ability.burnSeconds > 0):
          errors.add(
            '$where is an eruption and needs a positive radius and length, a knockback of at least 0, '
            'and burnDps and burnSeconds both positive or both 0',
          );
        default:
          break;
      }
    }
  }

  /// An airdrop's plane needs a speed, and the units it lands must be
  /// regular units of the ability's own era.
  void _checkAirdrop(GameCatalog catalog, AbilityConfig ability, String where, List<String> errors) {
    if (ability.speed <= 0) errors.add('$where is an airdrop and needs a positive speed');
    final unitId = ability.unitId;
    final unit = unitId == null ? null : catalog.findUnit(unitId);
    if (unit == null) {
      errors.add('$where is an airdrop and needs the unitId of an existing unit');
    } else if (unit.eraId != ability.eraId || unit.isSuper) {
      errors.add('$where drops "${unit.id}", which must be a regular unit of era "${ability.eraId}"');
    }
  }

  void _checkAiProfiles(GameCatalog catalog, List<String> errors) {
    for (final profile in AiProfile.values) {
      final config = catalog.aiProfile(profile);
      if (config == null) {
        errors.add('ai_profiles.json has no "${profile.name}" profile');
        continue;
      }
      final where = 'AI profile "${profile.name}"';
      for (final (label, chance) in [
        ('buildChance', config.buildChance),
        ('superChance', config.superChance),
        ('superSaveChance', config.superSaveChance),
      ]) {
        if (chance < 0 || chance > 1) errors.add('$where: $label must be between 0 and 1');
      }
      if (config.saveMinArmy < 0) errors.add('$where: saveMinArmy must not be negative');
      if (config.abilityMinThreats < 1 || config.threatRange <= 0) {
        errors.add('$where needs abilityMinThreats of at least 1 and a positive threatRange');
      }
      if (config.roleWeights.values.any((w) => w < 0) || !config.roleWeights.values.any((w) => w > 0)) {
        errors.add('$where: role weights must not be negative and at least one must be positive');
      }
    }
  }

  void _checkSkills(GameCatalog catalog, List<String> errors) {
    for (final skill in catalog.skills) {
      final where = 'Skill "${skill.id}"';
      void need(bool ok, String message) {
        if (!ok) errors.add('$where $message');
      }

      bool fraction(double value) => value > 0 && value <= 1;
      switch (skill.kind) {
        case SkillKind.strike:
          need(
            skill.trigger != StrikeTrigger.every || skill.every >= 1,
            'fires on every Nth attack and needs every of at least 1',
          );
          need(skill.damageMultiplier > 0, 'needs a positive damageMultiplier');
          need(
            skill.stunSeconds >= 0 && skill.extraTargets >= 0 && skill.splashRadius >= 0 && skill.knockback >= 0,
            'must not have negative stunSeconds, extraTargets, splashRadius or knockback',
          );
          need((skill.burnDps > 0) == (skill.burnSeconds > 0), 'needs both burnDps and burnSeconds, or neither');
          need(
            (skill.killHaste > 0) == (skill.killHasteSeconds > 0),
            'needs both killHaste and killHasteSeconds, or neither',
          );
          need(skill.rearmSeconds >= 0, 'must not have a negative rearmSeconds');
          need(
            skill.rearmSeconds == 0 || skill.trigger == StrikeTrigger.opening,
            'uses rearmSeconds, which only applies to opening strikes',
          );
          need(
            skill.suppress >= 0 && skill.suppress < 1 && (skill.suppress > 0) == (skill.suppressSeconds > 0),
            'needs a suppress in [0, 1), with suppressSeconds exactly when suppress is set',
          );
          need(
            skill.expose >= 0 && (skill.expose > 0) == (skill.exposeSeconds > 0) && skill.jamSeconds >= 0,
            'needs exposeSeconds exactly when expose is set, and no negative jamSeconds',
          );
        case SkillKind.pulse:
          need(
            skill.interval > 0 && skill.radius > 0 && skill.amount > 0,
            'is a pulse and needs a positive interval, radius and amount',
          );
          need(
            (skill.effect != PulseEffect.damageBuff &&
                    skill.effect != PulseEffect.rally &&
                    skill.effect != PulseEffect.regen &&
                    skill.effect != PulseEffect.drain) ||
                skill.duration > 0,
            'is a timed buff and needs a positive duration',
          );
          need(
            skill.effect != PulseEffect.drain || skill.amount <= 1,
            'is a soul drain and needs an amount of at most 1',
          );
        case SkillKind.lastStand:
          need(
            fraction(skill.hpThreshold) && fraction(skill.damageReduction) && skill.duration > 0 && skill.cooldown >= 0,
            'is a last stand and needs hpThreshold and damageReduction in (0, 1], a positive duration and a cooldown of at least 0',
          );
        case SkillKind.formation:
          need(
            skill.radius > 0 && skill.defensePerAlly > 0 && skill.maxBonus >= skill.defensePerAlly,
            'is a formation and needs a positive radius and defensePerAlly, and maxBonus of at least defensePerAlly',
          );
        case SkillKind.rangedBlock:
          need(skill.cooldown > 0, 'is a ranged block and needs a positive cooldown');
        case SkillKind.beam:
          need(
            skill.interval > 0 && skill.length > 0 && skill.damage > 0,
            'is a beam and needs a positive interval, length and damage',
          );
        case SkillKind.thorns:
          need(fraction(skill.reflect), 'is thorns and needs a reflect in (0, 1]');
        case SkillKind.volley:
          need(
            skill.interval > 0 && skill.count >= 1 && skill.range > 0 && skill.damage > 0,
            'is a volley and needs a positive interval, range and damage, and a count of at least 1',
          );
          need(skill.splashRadius >= 0, 'must not have a negative splashRadius');
        case SkillKind.frenzy:
          need(
            fraction(skill.hpThreshold) && skill.amount > 0,
            'is a frenzy and needs hpThreshold in (0, 1] and a positive amount',
          );
        case SkillKind.entrench:
          need(
            skill.delay > 0 && fraction(skill.damageReduction),
            'is an entrench and needs a positive delay and damageReduction in (0, 1]',
          );
        case SkillKind.plating:
          need(skill.amount > 0, 'is plating and needs a positive amount');
        case SkillKind.vent:
          need(
            skill.interval > 0 && skill.length > 0 && skill.damage > 0,
            'is a vent and needs a positive interval, length and damage',
          );
          need((skill.burnDps > 0) == (skill.burnSeconds > 0), 'needs both burnDps and burnSeconds, or neither');
        case SkillKind.siege:
          need(skill.baseDamageMultiplier > 0, 'is a siege skill and needs a positive baseDamageMultiplier');
        case SkillKind.resilience:
          need(
            skill.rangedDamageReduction >= 0 && skill.rangedDamageReduction < 1,
            'needs a rangedDamageReduction in [0, 1)',
          );
        case SkillKind.artillery:
          need(
            skill.interval > 0 &&
                skill.range > 0 &&
                skill.count >= 1 &&
                skill.damage > 0 &&
                skill.radius > 0 &&
                skill.delay >= 0,
            'is artillery and needs a positive interval, range, damage and radius, a count of at least 1 '
            'and a delay of at least 0',
          );
        case SkillKind.smokeScreen:
          need(
            fraction(skill.hpThreshold) &&
                skill.radius > 0 &&
                skill.amount > 0 &&
                skill.amount < 1 &&
                skill.duration > 0 &&
                skill.cooldown >= 0,
            'is a smoke screen and needs hpThreshold in (0, 1], a positive radius and duration, '
            'an amount in (0, 1) and a cooldown of at least 0',
          );
        case SkillKind.airborne:
          need(
            skill.damageReduction >= 0 && skill.damageReduction < 1,
            'is airborne and needs a damageReduction in [0, 1)',
          );
        case SkillKind.barrier:
          need(skill.amount > 0 && skill.delay > 0, 'is a barrier and needs a positive amount and delay');
        case SkillKind.deflect:
          need(fraction(skill.reflect), 'is a deflector and needs a reflect in (0, 1]');
        case SkillKind.reassemble:
          need(
            skill.delay > 0 && fraction(skill.amount),
            'is a reassemble and needs a positive delay and an amount in (0, 1]',
          );
      }
      need(skill.lifesteal >= 0 && skill.lifesteal <= 1, 'needs a lifesteal in [0, 1]');
    }
  }

  void _checkAnimationSet(
    GameCatalog catalog,
    String where,
    String setName,
    List<String> requiredClips,
    List<String> errors,
  ) {
    final set = catalog.animations[setName];
    if (set == null) {
      errors.add('$where uses unknown animation set "$setName"');
      return;
    }
    for (final clip in requiredClips) {
      if (set[clip] == null) errors.add('Animation set "$setName" ($where) has no "$clip" clip');
    }
    final attack = set['attack'];
    if (attack != null && attack.impact == null) {
      errors.add('Animation set "$setName" needs an impact time on its attack clip');
    }
  }

  void _checkDifficulties(GameCatalog catalog, List<String> errors) {
    if (catalog.difficulties.isEmpty) {
      errors.add('No difficulties defined');
    }
    if (catalog.findDifficulty(catalog.defaultDifficultyId) == null) {
      errors.add('defaultDifficultyId "${catalog.defaultDifficultyId}" is not a known difficulty');
    }
    for (final difficulty in catalog.difficulties) {
      if (difficulty.multipliers.any((value) => value <= 0)) {
        errors.add('Difficulty "${difficulty.id}" has a multiplier or interval that is not positive');
      }
      if (difficulty.aiEvolveLeadAt <= 0 || difficulty.aiEvolveLeadAt > 1) {
        errors.add('Difficulty "${difficulty.id}": aiEvolveLeadAt must be above 0 and at most 1');
      }
      if (difficulty.aiMaxEraLead < 1) {
        errors.add('Difficulty "${difficulty.id}": aiMaxEraLead must be at least 1, the AI always evolves first');
      }
    }
  }

  void _checkStages(GameCatalog catalog, List<String> errors) {
    for (final stage in catalog.stages) {
      final realm = catalog.findRealm(stage.realmId);
      if (realm == null) {
        errors.add('Stage "${stage.id}" references unknown realm "${stage.realmId}"');
        continue;
      }
      if (!realm.playable) {
        errors.add('Stage "${stage.id}" uses realm "${realm.id}", which is not playable');
      }
      final eras = catalog.erasOf(realm);
      for (final (label, start) in [('playerStartEra', stage.playerStartEra), ('enemyStartEra', stage.enemyStartEra)]) {
        if (start < 1 || start > eras.length) {
          errors.add('Stage "${stage.id}": $label must be between 1 and ${eras.length}');
        } else if (!eras[start - 1].designed) {
          errors.add('Stage "${stage.id}": $label points at era "${eras[start - 1].id}", which is not designed yet');
        }
      }
      if ((stage.startingGold ?? 0) < 0) {
        errors.add('Stage "${stage.id}": startingGold must not be negative');
      }
      if (stage.mode == StageMode.match && (stage.playerStartEra != 1 || stage.enemyStartEra != 1)) {
        errors.add('Stage "${stage.id}" is a main battle, so both sides must start in era 1');
      }
      if (stage.battlefieldWidth <= 0) {
        errors.add('Stage "${stage.id}" needs a positive battlefieldWidth');
      }
    }
  }

  void _checkRules(GameCatalog catalog, List<String> errors) {
    final rules = catalog.rules;
    if (rules.regularUnitsPerEra <= 0) errors.add('regularUnitsPerEra must be positive');
    if (rules.startingGold < 0) errors.add('startingGold must not be negative');
    if (rules.turretSlotCosts.isEmpty) errors.add('turretSlotCosts needs at least one slot');
    if (rules.realmGoldScoreDivisor <= 0) errors.add('realmGoldScoreDivisor must be positive');
    if (rules.minimumDamage < 0) errors.add('minimumDamage must not be negative');
    if (rules.maxUnitsPerSide <= 0) errors.add('maxUnitsPerSide must be positive');
  }
}
