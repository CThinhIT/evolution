import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_setup.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_summary.dart';
import 'package:project_evolution/features/battle/domain/services/summon_policy.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/components/base_component.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/battlefield_layout.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

import '../../../helpers/test_catalog.dart';

/// Flame stores camera values as 32-bit floats.
const _tolerance = 1e-3;
const _frame = 1 / 30;

void main() {
  late GameCatalog catalog;
  late BattleSetup setup;
  late UnitConfig warrior;
  late UnitConfig king;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    setup = PrepareBattle(catalog)(stageId: 'mortal_stage01', difficultyId: 'normal');
    warrior = catalog.findUnit('stone_warrior')!;
    king = catalog.findUnit('mammoth_king')!;
  });

  /// No images and no enemy AI unless a test asks for them, so every test
  /// controls exactly what is on the field.
  EvolutionBattleGame createGame({bool enemyAi = false, void Function(BattleSummary)? onEnd}) => EvolutionBattleGame(
    setup: setup,
    loadArt: false,
    enemyAiEnabled: enemyAi,
    random: math.Random(7),
    onBattleEnded: onEnd,
  );

  /// Advances the simulation by [seconds] of game time.
  void simulate(EvolutionBattleGame game, double seconds, {bool Function()? until}) {
    for (var t = 0.0; t < seconds; t += _frame) {
      game.update(_frame);
      if (until != null && until()) return;
    }
  }

  group('field', () {
    testWithGame('places one base per side at the field edges', createGame, (game) async {
      await game.ready();

      final bases = game.world.children.whereType<BaseComponent>().toList();
      expect(bases.map((b) => b.side), unorderedEquals(BattleSide.values));
      expect(game.playerBase.position.x, BattlefieldLayout.baseEdgePadding);
      expect(game.enemyBase.position.x + game.enemyBase.width, 2400 - BattlefieldLayout.baseEdgePadding);
      expect(game.playerBase.displayName, 'Trại Lửa Đá');
      expect(game.playerBase.currentHp, 1000);
    });

    testWithGame('zooms so the world height fills the screen', createGame, (game) async {
      // initializeGame uses an 800x600 canvas.
      expect(game.camera.viewfinder.zoom, closeTo(600 / BattlefieldLayout.worldHeight, _tolerance));
      expect(game.visibleWorldWidth, closeTo(960, _tolerance));
      expect(game.scrollX, 0);
    });

    testWithGame('clamps panning to the battlefield', createGame, (game) async {
      game.panByScreenPixels(-100000);
      expect(game.scrollX, closeTo(2400 - 960, _tolerance));

      game.panByScreenPixels(100000);
      expect(game.scrollX, 0);
    });

    testWithGame('centres the field on screens wider than the battlefield', createGame, (game) async {
      game.onGameResize(Vector2(4000, 600));

      expect(game.visibleWorldWidth, closeTo(4800, _tolerance));
      expect(game.scrollX, closeTo((2400 - 4800) / 2, _tolerance));
    });

    testWithGame('keeps base HP within 0 and max', createGame, (game) async {
      await game.ready();

      game.playerBase.setHp(-50);
      expect(game.playerBase.currentHp, 0);
      game.playerBase.setHp(99999);
      expect(game.playerBase.currentHp, 1000);
    });
  });

  group('summoning', () {
    testWithGame('spends gold and spawns the unit at the player gate', createGame, (game) async {
      expect(game.summonForPlayer(warrior), SummonBlock.none);

      expect(game.playerState.wallet.gold, 175 - 50);
      expect(game.hud.gold.value, 125);
      final units = game.registry.aliveOf(BattleSide.player);
      expect(units, hasLength(1));
      expect(units.single.frontX, closeTo(game.layout.spawnX(BattleSide.player), _tolerance));
    });

    testWithGame(
      'a stage that opens in a later era gives both sides its own starting gold',
      () => EvolutionBattleGame(
        setup: PrepareBattle(catalog)(stageId: 'mortal_stage_era04_trial', difficultyId: 'normal'),
        loadArt: false,
        enemyAiEnabled: false,
      ),
      (game) async {
        expect(game.playerState.wallet.gold, 1200);
        expect(game.enemyState.wallet.gold, 1200);
        expect(game.hud.gold.value, 1200);
        expect(setup.startingGold, 175, reason: 'stage 1 keeps the battle rules amount');
      },
    );

    testWithGame('refuses a second summon during the cooldown', createGame, (game) async {
      game.summonForPlayer(warrior);

      expect(game.summonForPlayer(warrior), SummonBlock.coolingDown);
      expect(game.hud.slots[warrior.id]!.value.block, SummonBlock.coolingDown);

      simulate(game, warrior.summonCooldown + 0.1);
      expect(game.summonForPlayer(warrior), SummonBlock.none);
    });

    testWithGame('refuses a unit the player cannot afford', createGame, (game) async {
      expect(game.summonForPlayer(king), SummonBlock.notEnoughGold);
      expect(game.registry.count(BattleSide.player), 0);
      expect(game.playerState.wallet.gold, 175);
    });

    testWithGame('earns passive gold over time', createGame, (game) async {
      simulate(game, 10);

      expect(game.playerState.wallet.gold, closeTo(175 + 30, 1));
    });
  });

  group('combat', () {
    test('a unit walks to the enemy base and destroys it for a victory', () async {
      final summaries = <BattleSummary>[];
      final game = await initializeGame(() => createGame(onEnd: summaries.add));
      game.enemyBase.setHp(40);
      game.summonForPlayer(warrior);

      simulate(game, 90, until: () => game.isOver);

      expect(summaries, hasLength(1));
      expect(summaries.single.outcome, BattleOutcome.victory);
      expect(summaries.single.unitsSummoned, 1);
      expect(game.enemyBase.currentHp, 0);
      expect(game.summonForPlayer(warrior), SummonBlock.unavailable);
    });

    testWithGame('opposing units meet, fight, and the winner is paid for the kill', createGame, (game) async {
      game
        ..summon(BattleSide.player, warrior)
        ..summon(BattleSide.enemy, warrior);

      simulate(
        game,
        90,
        until: () => game.registry.count(BattleSide.player) == 0 || game.registry.count(BattleSide.enemy) == 0,
      );

      // A mirror match: which side wins depends on frame order, so check the
      // bookkeeping for whichever side survived.
      final playerWon = game.registry.count(BattleSide.enemy) == 0;
      final winner = playerWon ? game.playerState : game.enemyState;
      final loser = playerWon ? game.enemyState : game.playerState;
      expect(game.registry.count(BattleSide.player) + game.registry.count(BattleSide.enemy), 1);
      expect(winner.kills, 1);
      expect(loser.losses, 1);
      final passive = 3 * game.elapsedSeconds;
      expect(winner.wallet.gold, closeTo(175 - 50 + passive + 30, 1));
      expect(loser.wallet.gold, closeTo(175 - 50 + passive, 1));
      final survivor = game.registry.aliveOf(playerWon ? BattleSide.player : BattleSide.enemy).single;
      expect(survivor.hp, lessThan(survivor.stats.maxHp));
    });

    testWithGame('a stronger unit beats a weaker one', createGame, (game) async {
      simulate(game, 2); // earn enough for a Mammoth Guardian (180)
      game
        ..summon(BattleSide.player, catalog.findUnit('mammoth_guardian')!)
        ..summon(BattleSide.enemy, warrior);

      simulate(game, 90, until: () => game.registry.count(BattleSide.enemy) == 0);

      expect(game.registry.count(BattleSide.enemy), 0);
      expect(game.registry.count(BattleSide.player), 1);
    });

    testWithGame('units queue behind the ally in front instead of overlapping', createGame, (game) async {
      game.summonForPlayer(warrior);
      simulate(game, warrior.summonCooldown + 0.1);
      game.summonForPlayer(warrior);
      // Let both walk; the enemy base is far away so they never stop.
      simulate(game, 5);

      final units = game.registry.aliveOf(BattleSide.player);
      final front = units[0];
      final back = units[1];
      expect(front.x, greaterThan(back.x));
      expect(back.frontX, lessThanOrEqualTo(front.backX));
    });

    test('a defeat is reported when the player base falls', () async {
      final summaries = <BattleSummary>[];
      final game = await initializeGame(() => createGame(onEnd: summaries.add));
      game.playerBase.setHp(30);
      game.summon(BattleSide.enemy, warrior);

      simulate(game, 90, until: () => game.isOver);

      expect(summaries.single.outcome, BattleOutcome.defeat);
    });
  });

  group('enemy commander', () {
    testWithGame('summons units on its own over time', () => createGame(enemyAi: true), (game) async {
      simulate(game, 20);

      expect(game.enemyState.unitsSummoned, greaterThan(0));
      expect(game.world.children.whereType<UnitComponent>().where((u) => u.side == BattleSide.enemy), isNotEmpty);
    });
  });
}
