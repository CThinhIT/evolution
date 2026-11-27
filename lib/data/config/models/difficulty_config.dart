import '../json_reader.dart';

class DifficultyConfig {
  const DifficultyConfig({
    required this.id,
    required this.name,
    required this.order,
    required this.enemyHpMultiplier,
    required this.enemyDamageMultiplier,
    required this.rewardMultiplier,
    required this.aiIncomeMultiplier,
    required this.aiEvolveXpMultiplier,
    required this.aiDecisionInterval,
    required this.aiEvolveLeadAt,
  });

  factory DifficultyConfig.fromJson(JsonReader json) => DifficultyConfig(
    id: json.string('id'),
    name: json.string('name'),
    order: json.integer('order'),
    enemyHpMultiplier: json.number('enemyHpMultiplier'),
    enemyDamageMultiplier: json.number('enemyDamageMultiplier'),
    rewardMultiplier: json.number('rewardMultiplier'),
    aiIncomeMultiplier: json.number('aiIncomeMultiplier'),
    aiEvolveXpMultiplier: json.number('aiEvolveXpMultiplier'),
    aiDecisionInterval: json.number('aiDecisionInterval'),
    aiEvolveLeadAt: json.number('aiEvolveLeadAt'),
  );

  final String id;
  final String name;
  final int order;
  final double enemyHpMultiplier;
  final double enemyDamageMultiplier;
  final double rewardMultiplier;
  final double aiIncomeMultiplier;

  /// Below 1 means the AI evolves with less XP than the player needs.
  final double aiEvolveXpMultiplier;

  /// Seconds between two AI decisions.
  final double aiDecisionInterval;

  /// The AI always reaches an era before the player does. Once the player's
  /// XP bar is this full (0..1) and the AI is not ahead, the AI evolves at
  /// once, whatever its own XP. Lower means the AI jumps ahead earlier.
  final double aiEvolveLeadAt;

  List<double> get multipliers => [
    enemyHpMultiplier,
    enemyDamageMultiplier,
    rewardMultiplier,
    aiIncomeMultiplier,
    aiEvolveXpMultiplier,
    aiDecisionInterval,
  ];
}
