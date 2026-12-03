import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/entities/unit_skills.dart';
import 'package:project_evolution/features/battle/domain/services/combat_stats_resolver.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

const frame = 1 / 30;

/// Advances the simulation by [seconds] of game time.
void simulate(EvolutionBattleGame game, double seconds, {bool Function()? until}) {
  for (var t = 0.0; t < seconds; t += frame) {
    game.update(frame);
    if (until != null && until()) return;
  }
}

/// Gives a side plenty of gold so a test can focus on one rule.
void fund(EvolutionBattleGame game, BattleSide side, [int gold = 5000]) =>
    (side == BattleSide.player ? game.playerState : game.enemyState).wallet.earn(gold.toDouble());

/// Summons a unit for [side], waits out its summon cooldown, then pins it at
/// [x]. Frozen units (brain stopped) stay put but can still be hit.
UnitComponent place(EvolutionBattleGame game, BattleSide side, UnitConfig unit, double x, {bool freeze = true}) {
  fund(game, side);
  game.summon(side, unit);
  final placed = game.registry.aliveOf(side).last;
  if (freeze) placed.brain.kill();
  simulate(game, unit.summonCooldown + frame);
  placed.x = x;
  return placed;
}

/// Puts a unit straight onto the field at [x], with its stats and skills
/// but without gold, cooldowns or roster checks, so a test can line up
/// several copies of any unit at once. [freeze] stops its brain.
UnitComponent spawnUnit(EvolutionBattleGame game, BattleSide side, UnitConfig unit, double x, {bool freeze = false}) {
  final component = UnitComponent(
    config: unit,
    side: side,
    stats: CombatStatsResolver(game.setup.difficulty, game.setup.eras).resolve(unit, side),
    animator: null,
    x: x,
    skills: UnitSkills(game.setup.skillsOf(unit)),
  );
  game.registry.add(component);
  game.world.add(component);
  if (freeze) component.brain.kill();
  return component;
}
