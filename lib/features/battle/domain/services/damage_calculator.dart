import 'dart:math' as math;

import '../../../../data/config/models/battle_rules_config.dart';

/// Damage after defense: `attack × K / (K + defense)`, rounded, never below
/// the configured minimum. K (`defenseScaling`) belongs to the target: it is
/// its era's value from eras.json, so defense keeps the same weight in
/// every era instead of making late-era units nearly immune.
///
/// With K = 50: defense 10 removes 17%, defense 25 removes 33%, defense 50
/// removes half. Defense never makes a unit immune.
class DamageCalculator {
  const DamageCalculator({required this.minimumDamage});

  factory DamageCalculator.fromRules(BattleRulesConfig rules) => DamageCalculator(minimumDamage: rules.minimumDamage);

  final int minimumDamage;

  int compute({required int attack, required int defense, required double defenseScaling}) {
    if (attack <= 0) return 0;
    final reduced = attack * defenseScaling / (defenseScaling + math.max(0, defense));
    return math.max(minimumDamage, reduced.round());
  }
}
