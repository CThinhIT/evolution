import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/era_config.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_setup.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/services/damage_calculator.dart';
import 'package:project_evolution/features/battle/domain/services/era_progression.dart';
import 'package:project_evolution/features/battle/domain/services/summon_policy.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/entities/turret_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';
import 'package:project_evolution/features/battle/engine/systems/ability_system.dart';

import '../../../helpers/battle_harness.dart';
import '../../../helpers/test_catalog.dart';

void main() {
  late GameCatalog catalog;
  late BattleSetup era1;
  late BattleSetup era2;
  late BattleSetup era3;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    final prepare = PrepareBattle(catalog);
    era1 = prepare(stageId: 'mortal_stage01', difficultyId: 'normal');
    era2 = prepare(stageId: 'mortal_stage_era02_trial', difficultyId: 'normal');
    era3 = prepare(stageId: 'mortal_stage_era03_trial', difficultyId: 'normal');
  });

  UnitConfig unit(String id) => catalog.findUnit(id)!;

  EvolutionBattleGame quiet(BattleSetup setup) =>
      EvolutionBattleGame(setup: setup, loadArt: false, enemyAiEnabled: false, random: math.Random(5));

  group('experience', () {
    testWithGame('a kill is worth twice the victim cost in XP', () => quiet(era1), (g) async {
      final enemy = place(g, BattleSide.enemy, unit('stone_warrior'), 1200);
      g.strikes.hitNow(BattleSide.player, enemy, 100000);

      expect(g.playerState.xp, closeTo(100, 1e-9));
    });

    testWithGame('damage to the enemy base earns XP too', () => quiet(era1), (g) async {
      g.strikes.hitNow(BattleSide.player, g.enemyBase, 80);

      expect(g.playerState.xp, closeTo(40, 1e-9));
      g.update(frame); // the HUD is published once per frame
      expect(g.hud.era.value.xp, 40);
    });
  });

  group('evolution', () {
    testWithGame('is refused until the XP is there', () => quiet(era1), (g) async {
      expect(g.evolve(BattleSide.player), EvolveBlock.notEnoughXp);
      expect(g.playerState.era.id, 'mortal_era01');
    });

    testWithGame('moves to the next era with its units, turrets, base and ability', () => quiet(era1), (g) async {
      fund(g, BattleSide.player);
      g.buildTurret(0, catalog.findTurret('sling')!);
      g.playerBase.setHp(500);
      g.playerState.xp = 1200;

      expect(g.evolve(BattleSide.player), EvolveBlock.none);

      expect(g.playerState.era.id, 'mortal_era02');
      expect(g.playerState.xp, closeTo(200, 1e-9), reason: 'leftover XP carries over');
      expect(g.hud.roster.value.first.id, 'bronze_spearman');
      expect(g.turretOptions.map((t) => t.id), ['scorpion', 'mirror', 'onager']);
      expect(g.playerState.ability?.id, 'chariot_stampede');
      expect(g.playerBase.displayName, 'Thành Đất Nung');
      expect(g.playerBase.maxHp, 1600);
      expect(g.playerBase.currentHp, 800, reason: 'keeps 50% of HP');
      expect(g.playerBase.turrets[0], isA<TurretComponent>(), reason: 'old turrets stay');
      expect(g.hud.evolutions.value, 1);
      expect(g.background.style, BackdropStyle.sunTemple, reason: 'the scenery follows the player era');
    });

    testWithGame('old-era units can no longer be summoned after evolving', () => quiet(era1), (g) async {
      fund(g, BattleSide.player);
      g.playerState.xp = 1000;
      g.evolve(BattleSide.player);

      expect(g.summonForPlayer(unit('stone_warrior')), SummonBlock.unavailable);
      expect(g.summonForPlayer(unit('bronze_spearman')), SummonBlock.none);
    });

    testWithGame('goes on from era 02 to era 03', () => quiet(era2), (g) async {
      g.playerState.xp = 2500;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'mortal_era03');
      expect(g.playerBase.displayName, 'Pháo Đài Đá');
      expect(g.turretOptions.map((t) => t.id), ['arbalest', 'ballista', 'trebuchet']);
      expect(g.playerState.ability?.id, 'steel_falcons');
    });

    testWithGame('stops at an era that is not designed yet', () => quiet(era3), (g) async {
      g.playerState.xp = 99999;
      expect(g.evolve(BattleSide.player), EvolveBlock.nextNotDesigned);
      expect(g.hud.era.value.block, EvolveBlock.nextNotDesigned);
    });
  });

  group('era abilities', () {
    testWithGame('are locked at the start and cool down after use', () => quiet(era1), (g) async {
      expect(g.useAbility(BattleSide.player), AbilityBlock.locked);
      expect(g.hud.ability.value.lockedSeconds, 30);

      simulate(g, 30.1);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.useAbility(BattleSide.player), AbilityBlock.coolingDown);
      expect(g.playerState.abilityCooldown, closeTo(75, 0.1));
    });

    testWithGame('Volcanic Hail rains on the enemy half', () => quiet(era1), (g) async {
      simulate(g, 30.1);
      final targets = [
        place(g, BattleSide.enemy, unit('mammoth_guardian'), 1500),
        place(g, BattleSide.enemy, unit('mammoth_guardian'), 1700),
      ];
      final ally = place(g, BattleSide.player, unit('mammoth_guardian'), 500);
      final before = [for (final t in targets) t.hp];

      g.useAbility(BattleSide.player);
      simulate(g, 5);

      final damage = [for (var i = 0; i < targets.length; i++) before[i] - targets[i].hp];
      expect(damage.reduce((a, b) => a + b), greaterThan(0));
      expect(ally.hp, ally.stats.maxHp, reason: 'never hits your own side');
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp, reason: 'never hits bases');
    });

    testWithGame('Steel Falcons dive on the frontmost enemies, hitting and stunning each', () => quiet(era3), (g) async {
      simulate(g, 30.1);
      final first = place(g, BattleSide.enemy, unit('bulwark_knight'), 1400);
      final second = place(g, BattleSide.enemy, unit('bulwark_knight'), 1600);
      final ally = place(g, BattleSide.player, unit('bulwark_knight'), 900);

      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 2);

      final perDive = DamageCalculator.fromRules(catalog.rules).compute(attack: 110, defense: 50);
      expect(first.stats.maxHp - first.hp, 3 * perDive, reason: '6 falcons share 2 targets');
      expect(second.stats.maxHp - second.hp, 3 * perDive);
      expect(first.status.stunned && second.status.stunned, isTrue);
      expect(ally.hp, ally.stats.maxHp);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });

    testWithGame('Chariot Stampede hits every enemy on its path and pushes them back', () => quiet(era2), (g) async {
      simulate(g, 30.1);
      final near = place(g, BattleSide.enemy, unit('bronze_spearman'), 1200);
      final far = place(g, BattleSide.enemy, unit('bastion_guard'), 1600);
      final positions = (near.x, far.x);

      g.useAbility(BattleSide.player);
      simulate(g, 4);

      expect(near.isAlive ? near.hp : 0, lessThan(near.stats.maxHp));
      expect(far.hp, lessThan(far.stats.maxHp));
      if (near.isAlive) expect(near.x, greaterThan(positions.$1), reason: 'pushed back towards its base');
      expect(far.x, greaterThan(positions.$2));
    });
  });

  group('enemy AI', () {
    EvolutionBattleGame withAi(BattleSetup setup) =>
        EvolutionBattleGame(setup: setup, loadArt: false, random: math.Random(2));

    testWithGame('evolves as soon as it has the XP', () => withAi(era1), (g) async {
      g.enemyState.xp = 1000;
      g.commander!.decide();

      expect(g.enemyState.era.id, 'mortal_era02');
      expect(g.enemyBase.displayName, 'Thành Đất Nung');
    });

    testWithGame('uses its era ability when player units close in', () => withAi(era1), (g) async {
      simulate(g, 30.1);
      for (final x in [1900.0, 1950.0, 2000.0]) {
        place(g, BattleSide.player, unit('stone_warrior'), x);
      }
      g.enemyState.abilityCooldown = 0;
      g.commander!.decide();

      expect(g.enemyState.abilityCooldown, greaterThan(0));
    });

    testWithGame('keeps its ability when nobody is near', () => withAi(era1), (g) async {
      simulate(g, 30.1);
      g.enemyState.abilityCooldown = 0;
      g.commander!.decide();

      expect(g.enemyState.abilityCooldown, 0);
    });
  });

  group('the AI always reaches an era before the player', () {
    EvolutionBattleGame withAi(BattleSetup setup) =>
        EvolutionBattleGame(setup: setup, loadArt: false, random: math.Random(2));

    testWithGame('jumps ahead once the player XP bar is 85% full on Normal', () => withAi(era1), (g) async {
      g.playerState.xp = 849;
      g.update(frame);
      expect(g.enemyState.era.id, 'mortal_era01');

      g.playerState.xp = 850;
      g.update(frame);
      expect(g.enemyState.era.id, 'mortal_era02', reason: 'with no XP of its own');
      expect(g.enemyBase.displayName, 'Thành Đất Nung');
      expect(g.playerState.era.id, 'mortal_era01');
      expect(g.hud.enemyEra.value.id, 'mortal_era02');
    });

    testWithGame('evolves first when the player evolves in one go', () => withAi(era1), (g) async {
      g.playerState.xp = 1000;
      final order = <String>[];
      g.hud.enemyEra.addListener(() => order.add('enemy'));
      g.hud.evolutions.addListener(() => order.add('player'));

      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.enemyState.era.id, 'mortal_era02');
      expect(g.playerState.era.id, 'mortal_era02');
      expect(order.first, 'enemy');
    });

    testWithGame('does nothing once the AI is already ahead', () => withAi(era1), (g) async {
      g.enemyState.xp = 1000;
      g.commander!.decide();
      expect(g.enemyState.era.id, 'mortal_era02');

      g.playerState.xp = 1000;
      g.evolve(BattleSide.player);
      expect(g.enemyState.era.id, 'mortal_era02', reason: 'it was already ahead when the player evolved');
    });

    testWithGame('needs the enemy AI: without it the eras stay independent', () => quiet(era1), (g) async {
      g.playerState.xp = 990;
      g.update(frame);
      expect(g.enemyState.era.id, 'mortal_era01');
    });
  });
}
