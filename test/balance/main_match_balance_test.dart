import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_summary.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

import '../helpers/player_bot.dart';
import '../helpers/test_catalog.dart';

/// Guards the pacing of the seven-era main battle: whole matches played by
/// a bot on fixed seeds, so a config change that brings back the late-era
/// stand-off, or makes the AI unbeatable, shows up here. When one of these
/// fails after a deliberate balance change, look at the full report
/// (match_report_test.dart, see docs/ARCHITECTURE.md "Cân bằng") before
/// moving the bounds.
void main() {
  late GameCatalog catalog;

  setUpAll(() async => catalog = await loadBundledCatalog());

  EvolutionBattleGame match(String difficulty, int seed) => EvolutionBattleGame(
    setup: PrepareBattle(catalog)(stageId: 'mortal_match', difficultyId: difficulty),
    loadArt: false,
    random: math.Random(seed),
  );

  for (final seed in [1, 3]) {
    testWithGame(
      'on Normal an attentive player reaches the last era in 12 to 20 minutes and wins (seed $seed)',
      () => match('normal', seed),
      (g) async {
        final result = playMatch(g, PlayerBot(g, math.Random(seed * 7 + 1)), limitSeconds: 40 * 60);

        expect(result.playerEraAt[7], inInclusiveRange(12 * 60, 20 * 60));
        expect(result.outcome, BattleOutcome.victory, reason: 'the last era must not end in a stand-off');
        expect(result.seconds, lessThan(32 * 60));
        final entries = [for (var era = 1; era <= 7; era++) result.playerEraAt[era]!];
        for (var i = 1; i < entries.length; i++) {
          expect(entries[i] - entries[i - 1], inInclusiveRange(45, 300), reason: 'era ${i + 1} paces like the others');
        }
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

  testWithGame('on Easy a typical player wins quickly', () => match('easy', 2), (g) async {
    final result = playMatch(g, PlayerBot(g, math.Random(15), style: BotStyle.casual), limitSeconds: 40 * 60);

    expect(result.outcome, BattleOutcome.victory);
    expect(result.seconds, lessThan(20 * 60));
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWithGame(
    'on Easy even a passive player reaches the last era and wins',
    () => match('easy', 4),
    (g) async {
      final result = playMatch(g, PlayerBot(g, math.Random(29), style: BotStyle.plain), limitSeconds: 40 * 60);

      expect(result.playerEraAt.keys, containsAll([1, 2, 3, 4, 5, 6, 7]));
      expect(result.outcome, BattleOutcome.victory);
      expect(result.seconds, lessThan(35 * 60));
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
