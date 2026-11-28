import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/services/combat_stats_resolver.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  late GameCatalog catalog;

  setUpAll(() async => catalog = await loadBundledCatalog());

  test('keeps config stats for the player', () {
    final resolver = CombatStatsResolver(catalog.findDifficulty('hard')!, catalog.eras);
    final stats = resolver.resolve(catalog.findUnit('stone_warrior')!, BattleSide.player);

    expect(stats.maxHp, 150);
    expect(stats.damage, 18);
    expect(stats.defense, 8);
    expect(stats.attackInterval, closeTo(1.0, 1e-9));
    expect(stats.attackRange, 28);
  });

  test('scales enemy HP and damage by difficulty', () {
    final resolver = CombatStatsResolver(catalog.findDifficulty('hard')!, catalog.eras);
    final stats = resolver.resolve(catalog.findUnit('stone_warrior')!, BattleSide.enemy);

    expect(stats.maxHp, 210); // 150 × 1.4
    expect(stats.damage, 23); // 18 × 1.25 = 22.5, rounded
    expect(stats.defense, 8);
  });

  test('turns attacks per second into seconds between attacks', () {
    final resolver = CombatStatsResolver(catalog.findDifficulty('normal')!, catalog.eras);
    final stats = resolver.resolve(catalog.findUnit('tribal_hunter')!, BattleSide.enemy);

    expect(stats.attackInterval, closeTo(1 / 0.8, 1e-9));
    expect(stats.maxHp, 85);
  });

  test("takes the defense scaling from the unit's era", () {
    final resolver = CombatStatsResolver(catalog.findDifficulty('normal')!, catalog.eras);

    expect(resolver.resolve(catalog.findUnit('stone_warrior')!, BattleSide.player).defenseScaling, 50);
    expect(resolver.resolve(catalog.findUnit('plasma_droid')!, BattleSide.enemy).defenseScaling, 839);
  });
}
