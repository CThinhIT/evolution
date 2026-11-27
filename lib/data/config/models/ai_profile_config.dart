import '../json_reader.dart';
import 'stage_config.dart';
import 'unit_config.dart';

/// How an enemy plays, from `ai_profiles.json`. Stages pick one by id.
class AiProfileConfig {
  const AiProfileConfig({
    required this.profile,
    required this.buildChance,
    required this.superChance,
    required this.abilityMinThreats,
    required this.threatRange,
    required this.roleWeights,
  });

  factory AiProfileConfig.fromJson(JsonReader json) {
    final weights = json.object('roleWeights');
    return AiProfileConfig(
      profile: json.enumByName('id', AiProfile.values),
      buildChance: json.number('buildChance'),
      superChance: json.number('superChance'),
      abilityMinThreats: json.integer('abilityMinThreats'),
      threatRange: json.number('threatRange'),
      roleWeights: {
        for (final role in UnitRole.values)
          if (role != UnitRole.superUnit) role: weights.has(role.name) ? weights.number(role.name) : 0,
      },
    );
  }

  final AiProfile profile;

  /// Share of decisions spent considering a turret or floor.
  final double buildChance;

  /// Chance to summon the super unit when it is affordable and not on field.
  final double superChance;

  /// Player units near the AI base needed before it uses its era ability.
  final int abilityMinThreats;

  /// How far in front of its base the AI counts threats, world units.
  final double threatRange;

  /// Relative pick weight of each regular role.
  final Map<UnitRole, double> roleWeights;

  double weightOf(UnitRole role) => roleWeights[role] ?? 0;
}
