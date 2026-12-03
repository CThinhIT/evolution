import '../json_reader.dart';

/// Match-wide economy and structure numbers from `battle_rules.json`.
class BattleRulesConfig {
  const BattleRulesConfig({
    required this.regularUnitsPerEra,
    required this.startingGold,
    required this.killGoldRatio,
    required this.minimumDamage,
    required this.maxUnitsPerSide,
    required this.killXpRatio,
    required this.baseDamageXpRatio,
    required this.turretSlotCosts,
    required this.turretSellRefundRatio,
    required this.eraAbilityUnlockSeconds,
    required this.realmGoldScoreDivisor,
  });

  factory BattleRulesConfig.fromJson(JsonReader json) => BattleRulesConfig(
    regularUnitsPerEra: json.integer('regularUnitsPerEra'),
    startingGold: json.integer('startingGold'),
    killGoldRatio: json.number('killGoldRatio'),
    minimumDamage: json.integer('minimumDamage'),
    maxUnitsPerSide: json.integer('maxUnitsPerSide'),
    killXpRatio: json.number('killXpRatio'),
    baseDamageXpRatio: json.number('baseDamageXpRatio'),
    turretSlotCosts: json.integerList('turretSlotCosts'),
    turretSellRefundRatio: json.number('turretSellRefundRatio'),
    eraAbilityUnlockSeconds: json.number('eraAbilityUnlockSeconds'),
    realmGoldScoreDivisor: json.number('realmGoldScoreDivisor'),
  );

  final int regularUnitsPerEra;
  final int startingGold;

  /// Gold earned for a kill, as a fraction of the victim's summon cost.
  final double killGoldRatio;

  /// Every hit deals at least this much.
  final int minimumDamage;

  /// Cap on living units per side, protects frame rate on low-end phones.
  final int maxUnitsPerSide;

  /// XP earned for a kill, as a multiple of the victim's summon cost.
  final double killXpRatio;

  /// XP per point of damage dealt to the enemy base.
  final double baseDamageXpRatio;

  /// Cost of each turret slot, first slot first.
  final List<int> turretSlotCosts;
  final double turretSellRefundRatio;
  final double eraAbilityUnlockSeconds;
  final double realmGoldScoreDivisor;
}
