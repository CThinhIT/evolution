import '../../../../data/config/models/difficulty_config.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../entities/battle_side.dart';
import '../entities/combat_stats.dart';

/// Turns config stats into match stats. Difficulty scales enemy HP and
/// damage; the unit's era gives the defense scaling; permanent upgrades will
/// plug in here later.
class CombatStatsResolver {
  CombatStatsResolver(this._difficulty, Iterable<EraConfig> eras)
    : _defenseScaling = {for (final era in eras) era.id: era.defenseScaling};

  final DifficultyConfig _difficulty;
  final Map<String, double> _defenseScaling;

  CombatStats resolve(UnitConfig unit, BattleSide side) {
    final isEnemy = side == BattleSide.enemy;
    final hpScale = isEnemy ? _difficulty.enemyHpMultiplier : 1.0;
    final damageScale = isEnemy ? _difficulty.enemyDamageMultiplier : 1.0;
    final stats = unit.stats;
    final interval = 1 / stats.attackSpeed;
    final defenseScaling = _defenseScaling[unit.eraId];
    if (defenseScaling == null) throw StateError('Unit "${unit.id}" belongs to unknown era "${unit.eraId}"');
    return CombatStats(
      maxHp: (stats.hp * hpScale).round(),
      damage: (stats.damage * damageScale).round(),
      defense: stats.defense,
      defenseScaling: defenseScaling,
      moveSpeed: stats.moveSpeed,
      attackInterval: interval,
      attackRange: stats.attackRange,
      // Config validation keeps windup below the interval; the cap only
      // guards against a future upgrade that speeds attacks up.
      attackWindup: unit.attackWindup.clamp(0.0, interval * 0.9),
    );
  }
}
