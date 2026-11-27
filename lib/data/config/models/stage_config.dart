import '../json_reader.dart';

enum AiProfile { defensive, balanced, aggressive, rusher }

/// One playable match: a realm, an AI style and special conditions.
class StageConfig {
  const StageConfig({
    required this.id,
    required this.realmId,
    required this.order,
    required this.name,
    required this.description,
    required this.aiProfile,
    required this.playerStartEra,
    required this.enemyStartEra,
    required this.battlefieldWidth,
  });

  factory StageConfig.fromJson(JsonReader json) => StageConfig(
    id: json.string('id'),
    realmId: json.string('realmId'),
    order: json.integer('order'),
    name: json.string('name'),
    description: json.string('description'),
    aiProfile: json.enumByName('aiProfile', AiProfile.values),
    playerStartEra: json.integer('playerStartEra'),
    enemyStartEra: json.integer('enemyStartEra'),
    battlefieldWidth: json.number('battlefieldWidth'),
  );

  final String id;
  final String realmId;
  final int order;
  final String name;
  final String description;
  final AiProfile aiProfile;

  /// 1-based eras each side starts in.
  final int playerStartEra;
  final int enemyStartEra;

  /// World pixels.
  final double battlefieldWidth;
}
