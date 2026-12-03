import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_wallet.dart';
import 'package:project_evolution/features/battle/domain/services/battle_economy.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  group('BattleWallet', () {
    test('starts with the given gold', () {
      expect(BattleWallet(175).gold, 175);
    });

    test('accumulates fractional income and shows whole gold', () {
      final wallet = BattleWallet(0)
        ..earn(0.4)
        ..earn(0.4);
      expect(wallet.gold, 0);
      wallet.earn(0.4);
      expect(wallet.gold, 1);
    });

    test('spends only when the whole-gold balance covers the cost', () {
      final wallet = BattleWallet(49)..earn(0.9);
      expect(wallet.trySpend(50), isFalse);
      expect(wallet.gold, 49);

      wallet.earn(0.2);
      expect(wallet.trySpend(50), isTrue);
      expect(wallet.gold, 0);
    });

    test('ignores negative income and negative spending', () {
      final wallet = BattleWallet(10)..earn(-5);
      expect(wallet.gold, 10);
      expect(wallet.trySpend(-3), isFalse);
      expect(wallet.gold, 10);
    });
  });

  group('BattleEconomy', () {
    late GameCatalog catalog;
    late BattleEconomy economy;

    setUpAll(() async {
      catalog = await loadBundledCatalog();
      economy = BattleEconomy(catalog.rules);
    });

    test("pays the era's passive gold per second, scaled by the multiplier", () {
      final era1 = catalog.findEra('mortal_era01')!;
      final era7 = catalog.findEra('mortal_era07')!;
      expect(economy.passiveIncome(era1, 2), closeTo(2 * era1.passiveGoldPerSecond, 1e-9));
      expect(economy.passiveIncome(era1, 2, multiplier: 1.5), closeTo(3 * era1.passiveGoldPerSecond, 1e-9));
      expect(
        era7.passiveGoldPerSecond,
        greaterThan(era1.passiveGoldPerSecond * 20),
        reason: 'income grows with the era',
      );
    });

    test('rewards 60% of the victim cost, rounded down, for a kill', () {
      expect(economy.killReward(catalog.findUnit('stone_warrior')!), 30);
      expect(economy.killReward(catalog.findUnit('tribal_hunter')!), 42);
      expect(economy.killReward(catalog.findUnit('stone_warrior')!, multiplier: 2), 60);
    });
  });
}
