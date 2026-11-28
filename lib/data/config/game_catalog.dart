import 'models/ability_config.dart';
import 'models/ai_profile_config.dart';
import 'models/animation_config.dart';
import 'models/battle_rules_config.dart';
import 'models/difficulty_config.dart';
import 'models/era_config.dart';
import 'models/realm_config.dart';
import 'models/skill_config.dart';
import 'models/stage_config.dart';
import 'models/turret_config.dart';
import 'models/unit_config.dart';

/// All static game content, loaded once at startup. Read-only.
class GameCatalog {
  GameCatalog({
    required List<RealmConfig> realms,
    required List<EraConfig> eras,
    required List<UnitConfig> units,
    required List<DifficultyConfig> difficulties,
    required this.defaultDifficultyId,
    required List<StageConfig> stages,
    required List<TurretConfig> turrets,
    required this.animations,
    required List<AbilityConfig> abilities,
    required List<AiProfileConfig> aiProfiles,
    required List<SkillConfig> skills,
    required this.rules,
  }) : turrets = List.unmodifiable(turrets),
       _turretsById = {for (final turret in turrets) turret.id: turret},
       abilities = List.unmodifiable(abilities),
       _abilitiesById = {for (final ability in abilities) ability.id: ability},
       aiProfiles = List.unmodifiable(aiProfiles),
       _aiProfiles = {for (final profile in aiProfiles) profile.profile: profile},
       skills = List.unmodifiable(skills),
       _skillsById = {for (final skill in skills) skill.id: skill},
       realms = List.unmodifiable([...realms]..sort((a, b) => a.order.compareTo(b.order))),
       eras = List.unmodifiable(eras),
       units = List.unmodifiable(units),
       difficulties = List.unmodifiable([...difficulties]..sort((a, b) => a.order.compareTo(b.order))),
       stages = List.unmodifiable([...stages]..sort((a, b) => a.order.compareTo(b.order))),
       _realmsById = {for (final realm in realms) realm.id: realm},
       _erasById = {for (final era in eras) era.id: era},
       _unitsById = {for (final unit in units) unit.id: unit},
       _difficultiesById = {for (final difficulty in difficulties) difficulty.id: difficulty},
       _stagesById = {for (final stage in stages) stage.id: stage};

  final List<RealmConfig> realms;
  final List<EraConfig> eras;
  final List<UnitConfig> units;
  final List<DifficultyConfig> difficulties;
  final String defaultDifficultyId;
  final List<StageConfig> stages;
  final List<TurretConfig> turrets;
  final AnimationLibrary animations;
  final List<AbilityConfig> abilities;
  final List<AiProfileConfig> aiProfiles;
  final List<SkillConfig> skills;
  final BattleRulesConfig rules;

  final Map<String, TurretConfig> _turretsById;
  final Map<String, AbilityConfig> _abilitiesById;
  final Map<AiProfile, AiProfileConfig> _aiProfiles;
  final Map<String, SkillConfig> _skillsById;

  SkillConfig? findSkill(String id) => _skillsById[id];

  /// The unit's skills in config order. Unknown ids are skipped; the
  /// validator reports them at load time.
  List<SkillConfig> skillsOf(UnitConfig unit) => [for (final id in unit.skillIds) ?_skillsById[id]];

  AbilityConfig? findAbility(String id) => _abilitiesById[id];

  AbilityConfig? abilityOf(EraConfig era) {
    final id = era.abilityId;
    return id == null ? null : _abilitiesById[id];
  }

  AiProfileConfig? aiProfile(AiProfile profile) => _aiProfiles[profile];

  final Map<String, RealmConfig> _realmsById;
  final Map<String, EraConfig> _erasById;
  final Map<String, UnitConfig> _unitsById;
  final Map<String, DifficultyConfig> _difficultiesById;
  final Map<String, StageConfig> _stagesById;

  RealmConfig? findRealm(String id) => _realmsById[id];
  EraConfig? findEra(String id) => _erasById[id];
  UnitConfig? findUnit(String id) => _unitsById[id];
  DifficultyConfig? findDifficulty(String id) => _difficultiesById[id];
  StageConfig? findStage(String id) => _stagesById[id];
  TurretConfig? findTurret(String id) => _turretsById[id];

  List<TurretConfig> turretsOf(EraConfig era) => [for (final id in era.turretIds) ?_turretsById[id]];

  /// Stages of [realm], in order; only those of [mode] when given.
  List<StageConfig> stagesOf(RealmConfig realm, {StageMode? mode}) => [
    for (final stage in stages)
      if (stage.realmId == realm.id && (mode == null || stage.mode == mode)) stage,
  ];

  /// The realm's main battle (first era to last), if it has one.
  StageConfig? matchOf(RealmConfig realm) {
    final matches = stagesOf(realm, mode: StageMode.match);
    return matches.isEmpty ? null : matches.first;
  }

  /// The realm's era trials, one per starting era, in order.
  List<StageConfig> trialsOf(RealmConfig realm) => stagesOf(realm, mode: StageMode.trial);

  /// The realm's eras in evolution order. Unknown ids are skipped; the
  /// validator reports them at load time.
  List<EraConfig> erasOf(RealmConfig realm) => [for (final id in realm.eraIds) ?_erasById[id]];

  List<UnitConfig> regularUnitsOf(EraConfig era) => [for (final id in era.unitIds) ?_unitsById[id]];

  UnitConfig? superUnitOf(EraConfig era) {
    final id = era.superUnitId;
    return id == null ? null : _unitsById[id];
  }

  /// Regular units followed by the super unit: the order of the summon bar.
  List<UnitConfig> rosterOf(EraConfig era) => [...regularUnitsOf(era), ?superUnitOf(era)];

  DifficultyConfig get defaultDifficulty => _difficultiesById[defaultDifficultyId]!;

  RealmConfig? get firstPlayableRealm {
    for (final realm in realms) {
      if (realm.playable) return realm;
    }
    return null;
  }

  StageConfig? firstStageOf(RealmConfig realm) {
    for (final stage in stages) {
      if (stage.realmId == realm.id) return stage;
    }
    return null;
  }

  /// A realm can be entered when it is playable and has its main battle.
  bool canPlay(RealmConfig realm) => realm.playable && matchOf(realm) != null;
}
