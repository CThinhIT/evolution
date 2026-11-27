import '../../../../data/config/game_catalog.dart';
import '../entities/battle_setup.dart';
import '../entities/era_content.dart';

class BattleSetupException implements Exception {
  const BattleSetupException(this.message);

  final String message;

  @override
  String toString() => 'BattleSetupException: $message';
}

/// Resolves a stage and a difficulty into a ready-to-play [BattleSetup].
class PrepareBattle {
  const PrepareBattle(this._catalog);

  final GameCatalog _catalog;

  BattleSetup call({required String stageId, required String difficultyId}) {
    final stage = _catalog.findStage(stageId);
    if (stage == null) throw BattleSetupException('Unknown stage "$stageId"');

    final difficulty = _catalog.findDifficulty(difficultyId);
    if (difficulty == null) throw BattleSetupException('Unknown difficulty "$difficultyId"');

    final realm = _catalog.findRealm(stage.realmId);
    if (realm == null || !realm.playable) {
      throw BattleSetupException('Realm "${stage.realmId}" is not playable');
    }

    final eras = _catalog.erasOf(realm);
    if (eras.isEmpty) throw BattleSetupException('Realm "${realm.id}" has no eras');

    final aiProfile = _catalog.aiProfile(stage.aiProfile);
    if (aiProfile == null) throw BattleSetupException('No AI profile "${stage.aiProfile.name}"');

    final content = {
      for (final era in eras)
        if (era.designed)
          era.id: EraContent(
            era: era,
            roster: _catalog.rosterOf(era),
            turrets: _catalog.turretsOf(era),
            ability: _catalog.abilityOf(era),
          ),
    };
    return BattleSetup(
      stage: stage,
      realm: realm,
      difficulty: difficulty,
      rules: _catalog.rules,
      eras: eras,
      content: content,
      unitSkills: {
        for (final era in content.values)
          for (final unit in era.roster) unit.id: _catalog.skillsOf(unit),
      },
      playerEra: eras[(stage.playerStartEra - 1).clamp(0, eras.length - 1)],
      enemyEra: eras[(stage.enemyStartEra - 1).clamp(0, eras.length - 1)],
      aiProfile: aiProfile,
      animations: _catalog.animations,
    );
  }
}
