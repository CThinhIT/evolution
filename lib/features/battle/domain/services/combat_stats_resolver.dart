import '../../../../data/config/models/difficulty_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../entities/battle_side.dart';
import '../entities/combat_stats.dart';

/// Turns config stats into match stats. Difficulty scales enemy HP and
/// damage; permanent upgrades will plug in here later.
class CombatStatsResolver {
  const CombatStatsResolver(this._difficulty);

  final DifficultyConfig _difficulty;

  CombatStats resolve(UnitConfig unit, BattleSide side) {
    final isEnemy = side == BattleSide.enemy;
    final hpScale = isEnemy ? _difficulty.enemyHpMultiplier : 1.0;
    final damageScale = isEnemy ? _difficulty.enemyDamageMultiplier : 1.0;
    final stats = unit.stats;
    final interval = 1 / stats.attackSpeed;
    return CombatStats(
      maxHp: (stats.hp * hpScale).round(),
      damage: (stats.damage * damageScale).round(),
      defense: stats.defense,
      moveSpeed: stats.moveSpeed,
      attackInterval: interval,
      attackRange: stats.attackRange,
      // Config validation keeps windup below the interval; the cap only
      // guards against a future upgrade that speeds attacks up.
      attackWindup: unit.attackWindup.clamp(0.0, interval * 0.9),
    );
  }
}
