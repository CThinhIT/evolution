import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  late GameCatalog catalog;
  late PrepareBattle prepareBattle;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    prepareBattle = PrepareBattle(catalog);
  });

  test('builds a setup for the first stage at normal difficulty', () {
    final setup = prepareBattle(stageId: 'mortal_stage01', difficultyId: 'normal');

    expect(setup.realm.id, 'mortal_realm');
    expect(setup.eras, hasLength(7));
    expect(setup.playerEra.id, 'mortal_era01');
    expect(setup.enemyEra.id, 'mortal_era01');
    expect(setup.playerBaseMaxHp, 1000);
    expect(setup.enemyBaseMaxHp, 1000);
    expect(setup.battlefieldWidth, 2400);
    expect(setup.playerRoster, hasLength(6));
    expect(setup.playerRoster.last.id, 'mammoth_king');
    expect(setup.difficulty.id, 'normal');
  });

  test('throws for an unknown stage', () {
    expect(
      () => prepareBattle(stageId: 'nowhere', difficultyId: 'normal'),
      throwsA(isA<BattleSetupException>()),
    );
  });

  test('throws for an unknown difficulty', () {
    expect(
      () => prepareBattle(stageId: 'mortal_stage01', difficultyId: 'impossible'),
      throwsA(isA<BattleSetupException>()),
    );
  });
}
