import '../../../../data/config/models/skill_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../../domain/services/combat_stats_resolver.dart';
import '../../domain/services/summon_policy.dart';
import '../animation/rig_animator.dart';
import '../entities/unit_component.dart';
import '../game/battlefield_layout.dart';
import '../game/unit_metrics.dart';
import 'battle_side_state.dart';
import 'unit_registry.dart';

/// Validates a summon against [SummonPolicy], charges the gold, starts the
/// cooldown and spawns the unit at its base gate. Used by both the player
/// (through the HUD) and the enemy AI, so both follow the same rules.
/// [deploy] lands a free unit by parachute instead (airdrops), held only to
/// the army size cap.
class SummonSystem {
  SummonSystem({
    required UnitRegistry registry,
    required SummonPolicy policy,
    required BattlefieldLayout layout,
    required CombatStatsResolver statsResolver,
    required this.createAnimator,
    required this.skillsOf,
    required this.spawn,
  }) : _registry = registry,
       _policy = policy,
       _layout = layout,
       _statsResolver = statsResolver;

  final UnitRegistry _registry;
  final SummonPolicy _policy;
  final BattlefieldLayout _layout;
  final CombatStatsResolver _statsResolver;

  /// Animator for a new unit, or null when its art is not loaded.
  final RigAnimator? Function(UnitConfig unit, BattleSide side) createAnimator;

  /// The unit's skills, resolved from config.
  final List<SkillConfig> Function(UnitConfig unit) skillsOf;

  /// Adds the new unit to the game world.
  final void Function(UnitComponent unit) spawn;

  SummonBlock check(BattleSideState state, UnitConfig unit) => _policy.check(
    unit: unit,
    gold: state.wallet.gold,
    cooldownRemaining: state.cooldownOf(unit.id),
    aliveOfUnit: _registry.countOf(state.side, unit.id),
    aliveTotal: _registry.count(state.side),
  );

  SummonBlock summon(BattleSideState state, UnitConfig unit) {
    final block = check(state, unit);
    if (block != SummonBlock.none) return block;
    if (!state.wallet.trySpend(unit.summonCost)) return SummonBlock.notEnoughGold;

    state
      ..startCooldown(unit)
      ..unitsSummoned += 1;
    final side = state.side;
    final halfBody = unit.sizeClass.bodyWidth / 2;
    final direction = side == BattleSide.player ? 1 : -1;
    final component = UnitComponent(
      config: unit,
      side: side,
      stats: _statsResolver.resolve(unit, side),
      animator: createAnimator(unit, side),
      x: _layout.spawnX(side) - direction * halfBody,
      skills: UnitSkills(skillsOf(unit)),
    );
    _registry.add(component);
    spawn(component);
    return SummonBlock.none;
  }

  /// Whether [side] fields as many units as it may.
  bool armyFull(BattleSide side) => _registry.count(side) >= _policy.maxUnitsPerSide;

  /// A free unit for [side] that floats down from [dropHeight] onto [x]: no
  /// gold, no cooldown, not counted as summoned. Returns false when the
  /// army is already full.
  bool deploy(BattleSide side, UnitConfig unit, double x, {required double dropHeight}) {
    if (armyFull(side)) return false;
    final component = UnitComponent(
      config: unit,
      side: side,
      stats: _statsResolver.resolve(unit, side),
      animator: createAnimator(unit, side),
      x: x,
      skills: UnitSkills(skillsOf(unit)),
      dropHeight: dropHeight,
    );
    _registry.add(component);
    spawn(component);
    return true;
  }
}
