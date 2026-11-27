import '../../core/errors/config_exception.dart';
import 'config_paths.dart';
import 'config_source.dart';
import 'game_catalog.dart';
import 'game_catalog_validator.dart';
import 'json_reader.dart';
import 'models/ability_config.dart';
import 'models/ai_profile_config.dart';
import 'models/animation_config.dart';
import 'models/battle_rules_config.dart';
import 'models/turret_config.dart';
import 'models/difficulty_config.dart';
import 'models/era_config.dart';
import 'models/skill_config.dart';
import 'models/realm_config.dart';
import 'models/stage_config.dart';
import 'models/unit_config.dart';

/// Loads every config file, parses it into typed models and validates the
/// result. Throws [ConfigException] when anything is missing or inconsistent.
class GameConfigRepository {
  const GameConfigRepository(this._source, {GameCatalogValidator validator = const GameCatalogValidator()})
    : _validator = validator;

  final ConfigSource _source;
  final GameCatalogValidator _validator;

  Future<GameCatalog> load() async {
    final files = await Future.wait([
      _read(ConfigPaths.realms),
      _read(ConfigPaths.eras),
      _read(ConfigPaths.units),
      _read(ConfigPaths.difficulties),
      _read(ConfigPaths.stages),
      _read(ConfigPaths.battleRules),
      _read(ConfigPaths.turrets),
      _read(ConfigPaths.animations),
      _read(ConfigPaths.abilities),
      _read(ConfigPaths.aiProfiles),
      _read(ConfigPaths.skills),
    ]);
    final [realms, eras, units, difficulties, stages, rules, turrets, animations, abilities, aiProfiles, skills] =
        files;

    final catalog = GameCatalog(
      realms: realms.objectList('realms').map(RealmConfig.fromJson).toList(),
      eras: eras.objectList('eras').map(EraConfig.fromJson).toList(),
      units: units.objectList('units').map(UnitConfig.fromJson).toList(),
      difficulties: difficulties.objectList('difficulties').map(DifficultyConfig.fromJson).toList(),
      defaultDifficultyId: difficulties.string('defaultDifficultyId'),
      stages: stages.objectList('stages').map(StageConfig.fromJson).toList(),
      turrets: turrets.objectList('turrets').map(TurretConfig.fromJson).toList(),
      animations: AnimationLibrary.fromJson(animations),
      abilities: abilities.objectList('abilities').map(AbilityConfig.fromJson).toList(),
      aiProfiles: aiProfiles.objectList('profiles').map(AiProfileConfig.fromJson).toList(),
      skills: skills.objectList('skills').map(SkillConfig.fromJson).toList(),
      rules: BattleRulesConfig.fromJson(rules),
    );

    final errors = _validator.validate(catalog);
    if (errors.isNotEmpty) {
      throw ConfigException('Game config is invalid', details: errors);
    }
    return catalog;
  }

  Future<JsonReader> _read(String path) async {
    final json = await _source.load(path);
    return JsonReader(json, path.split('/').last);
  }
}
