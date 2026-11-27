import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/services/summon_policy.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  const policy = SummonPolicy(maxUnitsPerSide: 30);
  late UnitConfig warrior;
  late UnitConfig king;

  setUpAll(() async {
    final GameCatalog catalog = await loadBundledCatalog();
    warrior = catalog.findUnit('stone_warrior')!;
    king = catalog.findUnit('mammoth_king')!;
  });

  SummonBlock check(
    UnitConfig unit, {
    int gold = 10000,
    double cooldown = 0,
    int aliveOfUnit = 0,
    int aliveTotal = 0,
  }) => policy.check(
    unit: unit,
    gold: gold,
    cooldownRemaining: cooldown,
    aliveOfUnit: aliveOfUnit,
    aliveTotal: aliveTotal,
  );

  test('allows a summon when every rule passes', () {
    expect(check(warrior), SummonBlock.none);
  });

  test('blocks when gold is short', () {
    expect(check(warrior, gold: 49), SummonBlock.notEnoughGold);
    expect(check(warrior, gold: 50), SummonBlock.none);
  });

  test('blocks while the unit is cooling down', () {
    expect(check(warrior, cooldown: 0.3), SummonBlock.coolingDown);
  });

  test('allows only one super unit on the field', () {
    expect(check(king, aliveOfUnit: 1), SummonBlock.unitCap);
    expect(check(warrior, aliveOfUnit: 12), SummonBlock.none);
  });

  test('blocks when the army is full, before any other reason', () {
    expect(check(warrior, gold: 0, cooldown: 1, aliveTotal: 30), SummonBlock.armyFull);
  });
}
