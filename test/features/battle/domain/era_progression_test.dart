import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/era_config.dart';
import 'package:project_evolution/features/battle/domain/services/era_progression.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  const progression = EraProgression();
  late GameCatalog catalog;
  late List<EraConfig> eras;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    eras = catalog.erasOf(catalog.firstPlayableRealm!);
  });

  EvolveBlock check(int index, double xp, {double multiplier = 1}) => progression.check(
    current: eras[index],
    next: index + 1 < eras.length ? eras[index + 1] : null,
    nextDesigned: index + 1 < eras.length && eras[index + 1].designed,
    xp: xp,
    multiplier: multiplier,
  );

  test('needs the era threshold, scaled for the AI', () {
    expect(progression.xpNeeded(eras[0]), 1000);
    expect(progression.xpNeeded(eras[0], multiplier: 0.7), 700);
    expect(progression.xpNeeded(eras.last), isNull);
  });

  test('allows evolving once the XP is there', () {
    expect(check(0, 999), EvolveBlock.notEnoughXp);
    expect(check(0, 1000), EvolveBlock.none);
    expect(check(0, 700, multiplier: 0.7), EvolveBlock.none);
  });

  test('stops at an era that is not designed yet and at the last era', () {
    expect(check(1, 99999), EvolveBlock.none, reason: 'era 03 is designed');
    expect(check(2, 99999), EvolveBlock.none, reason: 'era 04 is designed');
    expect(check(3, 99999), EvolveBlock.none, reason: 'era 05 is designed');
    expect(check(4, 99999), EvolveBlock.none, reason: 'era 06 is designed');
    expect(check(5, 99999), EvolveBlock.none, reason: 'era 07 is designed');
    expect(check(eras.length - 1, 99999), EvolveBlock.finalEra);
    expect(
      progression.check(current: eras[5], next: eras[6], nextDesigned: false, xp: 99999),
      EvolveBlock.nextNotDesigned,
    );
  });

  test('keeps the share of base HP when the maximum grows', () {
    expect(progression.scaleHp(hp: 500, oldMax: 1000, newMax: 1600), 800);
    expect(progression.scaleHp(hp: 1000, oldMax: 1000, newMax: 1600), 1600);
    expect(progression.scaleHp(hp: 0, oldMax: 1000, newMax: 1600), 0);
    expect(progression.scaleHp(hp: 1, oldMax: 1000, newMax: 1600), 2);
  });
}
