import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../components/base_component.dart';
import '../entities/combat_target.dart';
import '../entities/unit_component.dart';
import 'skill_system.dart';
import 'strike_queue.dart';
import 'unit_registry.dart';

/// Runs every living unit's brain once per frame: works out what it sees
/// (nearest enemy, ally in front), moves it, and turns attack decisions into
/// timed strikes on the [StrikeQueue].
///
/// Targeting rule for a single lane: every unit faces the enemy's frontline
/// unit, or the enemy base once no enemy unit is left. Units queue behind
/// the ally in front of them instead of overlapping, except that a super
/// unit never blocks the allies behind it. Strike skills (every
/// Nth hit, opening blows) are folded into the attack as it starts.
class CombatSystem {
  CombatSystem({
    required UnitRegistry registry,
    required Map<BattleSide, BaseComponent> bases,
    required StrikeQueue strikes,
    required SkillSystem skills,
    this.spacing = 12,
  }) : _registry = registry,
       _bases = bases,
       _strikes = strikes,
       _skills = skills;

  final UnitRegistry _registry;
  final Map<BattleSide, BaseComponent> _bases;
  final StrikeQueue _strikes;
  final SkillSystem _skills;

  /// World units kept between a unit and the ally in front.
  final double spacing;

  /// The side processed first moves first, so the other side may step into
  /// range and strike in the same frame. Alternating each frame keeps that
  /// edge from always favouring one side.
  BattleSide _first = BattleSide.player;

  void update(double dt) {
    _registry.sortByProgress();
    _updateSide(_first, dt);
    _updateSide(_first.opponent, dt);
    _first = _first.opponent;
  }

  void _updateSide(BattleSide side, double dt) {
    final allies = _registry.aliveOf(side);
    final enemyBase = _bases[side.opponent]!;
    UnitComponent? ahead;
    for (final unit in allies) {
      final target = _targetFor(side, enemyBase);
      unit.brain.think(
        dt,
        target: target,
        gapToTarget: target == null ? double.infinity : forwardGap(side, unit.frontX, target.frontX),
        freeSpaceAhead: ahead == null ? double.infinity : forwardGap(side, unit.frontX, ahead.backX) - spacing,
        // A paratrooper still floating down cannot act yet.
        stunned: unit.status.stunned || unit.landing,
        speedMultiplier: unit.status.speedMultiplier,
        attackSpeedMultiplier: unit.status.attackSpeedMultiplier,
      );
      final step = unit.brain.advance;
      if (step > 0) unit.moveForward(step);
      final victim = unit.brain.attackTarget;
      if (victim != null) {
        unit.playAttack(unit.stats.attackWindup);
        final bonus = _skills.prepareAttack(unit, atUnit: victim is UnitComponent);
        final splash = bonus.splashRadius > 0;
        final pierce = !splash && bonus.extraTargets > 0;
        _strikes.schedule(
          side: side,
          origin: unit,
          target: victim,
          damage: (unit.stats.damage * unit.status.damageMultiplier * bonus.damageMultiplier).round(),
          windup: unit.stats.attackWindup,
          projectile: bonus.projectile ?? unit.config.projectile,
          mode: splash
              ? TurretMode.splash
              : pierce
              ? TurretMode.pierce
              : TurretMode.single,
          splashRadius: bonus.splashRadius,
          pierceCount: 1 + bonus.extraTargets,
          bonus: bonus.triggered ? bonus : null,
        );
      }
      // A super unit towers over the line: smaller allies walk on between
      // its legs instead of queueing behind it, so a giant holding the
      // front never strands the whole army (and its ranged units) out of
      // reach. Behind other units it still queues like anyone else.
      if (!unit.config.isSuper) ahead = unit;
    }
  }

  CombatTarget? _targetFor(BattleSide side, BaseComponent enemyBase) {
    final frontline = _registry.frontline(side.opponent);
    if (frontline != null) return frontline;
    return enemyBase.isAlive ? enemyBase : null;
  }
}
