import '../json_reader.dart';

enum AiProfile { defensive, balanced, aggressive, rusher }

/// match: the realm's main battle, from its first era to its last.
/// trial: the era-trial mode, starting straight in one chosen era.
enum StageMode { match, trial }

/// One playable match: a realm, a mode, an AI style and special conditions.
class StageConfig {
  const StageConfig({
    required this.id,
    required this.realmId,
    required this.mode,
    required this.order,
    required this.name,
    required this.description,
    required this.aiProfile,
    required this.playerStartEra,
    required this.enemyStartEra,
    required this.battlefieldWidth,
    this.startingGold,
  });

  factory StageConfig.fromJson(JsonReader json) => StageConfig(
    id: json.string('id'),
    realmId: json.string('realmId'),
    mode: json.enumByName('mode', StageMode.values),
    order: json.integer('order'),
    name: json.string('name'),
    description: json.string('description'),
    aiProfile: json.enumByName('aiProfile', AiProfile.values),
    playerStartEra: json.integer('playerStartEra'),
    enemyStartEra: json.integer('enemyStartEra'),
    battlefieldWidth: json.number('battlefieldWidth'),
    startingGold: json.optionalInteger('startingGold'),
  );

  final String id;
  final String realmId;

  /// Which play mode lists this stage.
  final StageMode mode;

  /// Position among the realm's stages of the same mode.
  final int order;
  final String name;
  final String description;
  final AiProfile aiProfile;

  /// 1-based eras each side starts in.
  final int playerStartEra;
  final int enemyStartEra;

  /// World pixels.
  final double battlefieldWidth;

  /// Gold each side starts with, when the stage overrides the battle rules:
  /// a stage that opens in a later era needs enough for that era's prices.
  final int? startingGold;
}
