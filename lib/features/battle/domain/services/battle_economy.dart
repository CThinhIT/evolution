import '../../../../data/config/models/battle_rules_config.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/unit_config.dart';

/// Battle Gold rules. [multiplier] is 1 for the player and the difficulty's
/// AI income multiplier for the enemy.
class BattleEconomy {
  const BattleEconomy(this._rules);

  final BattleRulesConfig _rules;

  /// Passive gold over [seconds] for a side in [era].
  double passiveIncome(EraConfig era, double seconds, {double multiplier = 1}) =>
      era.passiveGoldPerSecond * multiplier * seconds;

  double killReward(UnitConfig victim, {double multiplier = 1}) =>
      (victim.summonCost * _rules.killGoldRatio).floorToDouble() * multiplier;

  /// XP for killing [victim].
  double killXp(UnitConfig victim) => victim.summonCost * _rules.killXpRatio;

  /// XP for [damage] dealt to the enemy base.
  double baseDamageXp(int damage) => damage * _rules.baseDamageXpRatio;
}
