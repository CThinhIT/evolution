import '../../../../data/config/models/ai_profile_config.dart';
import '../../../../data/config/models/animation_config.dart';
import '../../../../data/config/models/battle_rules_config.dart';
import '../../../../data/config/models/difficulty_config.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/realm_config.dart';
import '../../../../data/config/models/skill_config.dart';
import '../../../../data/config/models/stage_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';
import 'era_content.dart';

/// Everything a match needs, resolved from config before the Flame game is
/// created so the engine never looks up ids itself.
class BattleSetup {
  const BattleSetup({
    required this.stage,
    required this.realm,
    required this.difficulty,
    required this.rules,
    required this.eras,
    required this.content,
    required this.unitSkills,
    required this.playerEra,
    required this.enemyEra,
    required this.aiProfile,
    required this.animations,
  });

  final StageConfig stage;
  final RealmConfig realm;
  final DifficultyConfig difficulty;
  final BattleRulesConfig rules;

  /// The realm's full era chain, in evolution order.
  final List<EraConfig> eras;

  /// Units, turrets and ability of every designed era, by era id.
  final Map<String, EraContent> content;

  /// Skills of every unit in [content], by unit id.
  final Map<String, List<SkillConfig>> unitSkills;

  /// Eras each side starts in.
  final EraConfig playerEra;
  final EraConfig enemyEra;

  final AiProfileConfig aiProfile;

  /// Clip sets for units and turrets.
  final AnimationLibrary animations;

  EraContent contentOf(EraConfig era) => content[era.id]!;

  List<SkillConfig> skillsOf(UnitConfig unit) => unitSkills[unit.id] ?? const [];

  /// The era after [era], or null at the end of the chain.
  EraConfig? nextEra(EraConfig era) {
    final index = eras.indexWhere((e) => e.id == era.id);
    return index < 0 || index + 1 >= eras.length ? null : eras[index + 1];
  }

  /// Every designed era from [from] onwards: what a side may evolve into
  /// during this match, and so which art to load.
  List<EraConfig> reachableFrom(EraConfig from) => [
    for (final era in eras.skipWhile((e) => e.id != from.id))
      if (content.containsKey(era.id)) era,
  ];

  List<UnitConfig> get playerRoster => contentOf(playerEra).roster;
  List<UnitConfig> get enemyRoster => contentOf(enemyEra).roster;
  List<TurretConfig> get playerTurrets => contentOf(playerEra).turrets;
  List<TurretConfig> get enemyTurrets => contentOf(enemyEra).turrets;

  int get playerBaseMaxHp => playerEra.baseMaxHp;
  int get enemyBaseMaxHp => enemyEra.baseMaxHp;
  double get battlefieldWidth => stage.battlefieldWidth;

  /// Gold each side starts with: the stage's own amount, else the rules'.
  int get startingGold => stage.startingGold ?? rules.startingGold;
}
