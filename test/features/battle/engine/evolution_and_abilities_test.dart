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
  late BattleSetup era3Hard;
  late BattleSetup era4;
  late BattleSetup era5;
  late BattleSetup era6;
  late BattleSetup era7;
  late BattleSetup match;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    final prepare = PrepareBattle(catalog);
    era1 = prepare(stageId: 'mortal_stage01', difficultyId: 'normal');
    era2 = prepare(stageId: 'mortal_stage_era02_trial', difficultyId: 'normal');
    era3 = prepare(stageId: 'mortal_stage_era03_trial', difficultyId: 'normal');
    era3Hard = prepare(stageId: 'mortal_stage_era03_trial', difficultyId: 'hard');
    era4 = prepare(stageId: 'mortal_stage_era04_trial', difficultyId: 'normal');
    era5 = prepare(stageId: 'mortal_stage_era05_trial', difficultyId: 'normal');
    era6 = prepare(stageId: 'mortal_stage_era06_trial', difficultyId: 'normal');
    era7 = prepare(stageId: 'mortal_stage_era07_trial', difficultyId: 'normal');
    match = prepare(stageId: 'mortal_match', difficultyId: 'normal');
  });

  UnitConfig unit(String id) => catalog.findUnit(id)!;

  EvolutionBattleGame quiet(BattleSetup setup) =>
      EvolutionBattleGame(setup: setup, loadArt: false, enemyAiEnabled: false, random: math.Random(5));

  /// Gives the player exactly the XP one use of the era ability costs.
  void affordAbility(EvolutionBattleGame g) => g.playerState.xp = g.playerState.abilityXpCost;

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

    testWithGame('goes on from era 03 to era 04, harbour scenery and all', () => quiet(era3), (g) async {
      g.playerState.xp = 5000;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'mortal_era04');
      expect(g.playerBase.displayName, 'Thành Pháo');
      expect(g.playerState.ability?.id, 'broadside');
      expect(g.background.style, BackdropStyle.harbor);
    });

    testWithGame('goes on from era 04 to era 05, factories and all', () => quiet(era4), (g) async {
      g.playerState.xp = 9000;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'mortal_era05');
      expect(g.playerBase.displayName, 'Xưởng Thép');
      expect(g.turretOptions.map((t) => t.id), ['gatling', 'flame_projector', 'howitzer']);
      expect(g.playerState.ability?.id, 'minefield');
      expect(g.background.style, BackdropStyle.foundry);
    });

    testWithGame('goes on from era 05 to era 06, city skyline and all', () => quiet(era5), (g) async {
      g.playerState.xp = 15000;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'mortal_era06');
      expect(g.playerBase.displayName, 'Căn Cứ Bê Tông');
      expect(g.turretOptions.map((t) => t.id), ['autocannon', 'rocket_battery', 'guided_missile']);
      expect(g.playerState.ability?.id, 'airborne_drop');
      expect(g.background.style, BackdropStyle.city);
    });

    testWithGame('goes on from era 06 to era 07, the megacity and all', () => quiet(era6), (g) async {
      g.playerState.xp = 24000;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'mortal_era07');
      expect(g.playerBase.displayName, 'Pháo Đài Lượng Tử');
      expect(g.turretOptions.map((t) => t.id), ['laser_turret', 'tesla_coil', 'railgun']);
      expect(g.playerState.ability?.id, 'orbital_lance');
      expect(g.background.style, BackdropStyle.future);
    });

    testWithGame('stops at the final era', () => quiet(era7), (g) async {
      g.playerState.xp = 999999;
      expect(g.evolve(BattleSide.player), EvolveBlock.finalEra);
      g.update(frame);
      expect(g.hud.era.value.block, EvolveBlock.finalEra);
    });

    testWithGame('the main battle runs through all seven eras in one match', () => quiet(match), (g) async {
      expect(g.setup.reachableFrom(g.playerState.era), hasLength(7));
      expect(g.playerState.era.id, 'mortal_era01');
      for (var era = 2; era <= 7; era++) {
        g.playerState.xp = 999999;
        expect(g.evolve(BattleSide.player), EvolveBlock.none);
        expect(g.playerState.era.order, era);
      }
      g.playerState.xp = 999999;
      expect(g.evolve(BattleSide.player), EvolveBlock.finalEra);
      expect(g.playerBase.displayName, 'Pháo Đài Lượng Tử');
    });
  });

  group('era abilities', () {
    testWithGame('are locked at the start and cool down after use', () => quiet(era1), (g) async {
      expect(g.useAbility(BattleSide.player), AbilityBlock.locked);
      expect(g.hud.ability.value.lockedSeconds, 30);

      simulate(g, 30.1);
      g.playerState.xp = 1000;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.useAbility(BattleSide.player), AbilityBlock.coolingDown);
      expect(g.playerState.abilityCooldown, closeTo(75, 0.1));
    });

    testWithGame('cost part of the XP towards the next era, and need it', () => quiet(era1), (g) async {
      simulate(g, 30.1);
      expect(g.playerState.abilityXpCost, 200);
      expect(g.hud.ability.value.xpCost, 200);

      g.playerState.xp = 199;
      expect(g.useAbility(BattleSide.player), AbilityBlock.notEnoughXp);
      expect(g.hud.ability.value.block, AbilityBlock.notEnoughXp);
      expect(g.playerState.abilityCooldown, 0, reason: 'a refused use costs nothing');

      g.playerState.xp = 450;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.playerState.xp, closeTo(250, 1e-9));
      expect(g.hud.era.value.xp, 250, reason: 'the XP bar drops at once');
    });

    testWithGame('each era ability has its own cost, so evolving changes it', () => quiet(era1), (g) async {
      g.playerState.xp = 1000;
      g.evolve(BattleSide.player);
      expect(g.playerState.abilityXpCost, 500);
      simulate(g, 30.1);
      g.playerState.xp = 499;
      expect(g.useAbility(BattleSide.player), AbilityBlock.notEnoughXp);
    });

    testWithGame('Volcanic Hail rains on the enemy half', () => quiet(era1), (g) async {
      simulate(g, 30.1);
      final targets = [
        place(g, BattleSide.enemy, unit('mammoth_guardian'), 1500),
        place(g, BattleSide.enemy, unit('mammoth_guardian'), 1700),
      ];
      final ally = place(g, BattleSide.player, unit('mammoth_guardian'), 500);
      final before = [for (final t in targets) t.hp];

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 5);

      final damage = [for (var i = 0; i < targets.length; i++) before[i] - targets[i].hp];
      expect(damage.reduce((a, b) => a + b), greaterThan(0));
      expect(ally.hp, ally.stats.maxHp, reason: 'never hits your own side');
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp, reason: 'never hits bases');
    });

    testWithGame('Steel Falcons dive on the frontmost enemies, hitting and stunning each', () => quiet(era3), (
      g,
    ) async {
      simulate(g, 30.1);
      final first = place(g, BattleSide.enemy, unit('bulwark_knight'), 1400);
      final second = place(g, BattleSide.enemy, unit('bulwark_knight'), 1600);
      final ally = place(g, BattleSide.player, unit('bulwark_knight'), 900);

      final falcons = catalog.findAbility('steel_falcons')!;
      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, falcons.duration + 0.8);

      final perDive = DamageCalculator.fromRules(
        catalog.rules,
      ).compute(attack: falcons.damage, defense: 50, defenseScaling: catalog.findEra('mortal_era03')!.defenseScaling);
      final each = falcons.count ~/ 2;
      expect(first.stats.maxHp - first.hp, each * perDive, reason: 'the falcons share the 2 targets');
      expect(second.stats.maxHp - second.hp, each * perDive);
      expect(first.status.stunned && second.status.stunned, isTrue);
      expect(ally.hp, ally.stats.maxHp);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });

    testWithGame('the enemy\'s abilities hit as hard as its units on the difficulty', () => quiet(era3Hard), (g) async {
      simulate(g, 30.1);
      final falcons = catalog.findAbility('steel_falcons')!;
      final targets = [
        for (var i = 0; i < falcons.count ~/ 2; i++)
          spawnUnit(g, BattleSide.player, unit('bulwark_knight'), 1300 - i * 90.0, freeze: true),
      ];
      g.enemyState.xp = g.enemyState.abilityXpCost;
      expect(g.useAbility(BattleSide.enemy), AbilityBlock.none);
      simulate(g, falcons.duration + 0.8);

      final perDive = DamageCalculator.fromRules(catalog.rules).compute(
        attack: (falcons.damage * era3Hard.difficulty.enemyDamageMultiplier).round(),
        defense: 50,
        defenseScaling: catalog.findEra('mortal_era03')!.defenseScaling,
      );
      for (final knight in targets) {
        expect(knight.stats.maxHp - knight.hp, 2 * perDive, reason: 'two dives each, 25% harder on Hard');
      }
    });

    testWithGame('Broadside lands in a line from the enemy front backwards', () => quiet(era4), (g) async {
      simulate(g, 30.1);
      // Mammoth Guardians: no attacks of their own to muddy the numbers.
      final front = spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 1500, freeze: true);
      final back = spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 1950, freeze: true);
      final beyond = spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 2500, freeze: true);
      final ally = spawnUnit(g, BattleSide.player, unit('mammoth_guardian'), 1200, freeze: true);
      g.update(frame);

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 4);

      expect(front.hp, lessThan(front.stats.maxHp));
      expect(back.hp, lessThan(back.stats.maxHp));
      expect(beyond.hp, beyond.stats.maxHp, reason: 'past the end of the 640-long line');
      expect(ally.hp, ally.stats.maxHp);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });

    testWithGame('Minefield mines wait in a line, blow up under enemies and fizzle out', () => quiet(era5), (g) async {
      final minefield = catalog.findAbility('minefield')!;
      simulate(g, 30.1);
      final front = spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 1500, freeze: true);
      final ally = spawnUnit(g, BattleSide.player, unit('mammoth_guardian'), 1200, freeze: true);
      g.update(frame);

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.abilities.minesLaid, minefield.count);
      simulate(g, 0.3);
      expect(front.hp, front.stats.maxHp, reason: 'a mine needs a moment to arm');

      simulate(g, 0.9);
      expect(front.hp, lessThan(front.stats.maxHp), reason: 'the mine under it went off');
      expect(g.abilities.minesLaid, inInclusiveRange(1, minefield.count - 1));
      expect(ally.hp, ally.stats.maxHp);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);

      final beyond = spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 2500, freeze: true);
      simulate(g, minefield.duration);
      expect(g.abilities.minesLaid, 0, reason: 'the rest fizzle out');
      expect(beyond.hp, beyond.stats.maxHp, reason: 'past the end of the 600-long line');
    });

    testWithGame('a mine waits for a unit to walk onto it', () => quiet(era5), (g) async {
      simulate(g, 30.1);
      spawnUnit(g, BattleSide.enemy, unit('mammoth_guardian'), 1500, freeze: true);
      g.update(frame);
      affordAbility(g);
      g.useAbility(BattleSide.player);
      simulate(g, 2);
      final waiting = g.abilities.minesLaid;
      expect(waiting, greaterThan(0));

      final walker = spawnUnit(g, BattleSide.enemy, unit('stone_warrior'), 2200);
      simulate(g, 12, until: () => walker.hp < walker.stats.maxHp);
      expect(walker.hp, lessThan(walker.stats.maxHp));
      expect(g.abilities.minesLaid, lessThan(waiting));
    });

    testWithGame('mines let a hovering gunship pass over them', () => quiet(era5), (g) async {
      simulate(g, 30.1);
      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none, reason: 'no enemy: the line starts mid-field');
      simulate(g, 1.5);
      final laid = catalog.findAbility('minefield')!.count;
      expect(g.abilities.minesLaid, laid);

      final gunship = spawnUnit(g, BattleSide.enemy, unit('gunship'), g.layout.worldWidth / 2 + 100, freeze: true);
      simulate(g, 1);
      expect(g.abilities.minesLaid, laid);
      expect(gunship.hp, gunship.stats.maxHp);
    });

    testWithGame('Airborne Drop lands free machine gunners behind the front line', () => quiet(era6), (g) async {
      simulate(g, 30.1);
      final front = spawnUnit(g, BattleSide.player, unit('battle_tank'), 1200, freeze: true);
      spawnUnit(g, BattleSide.enemy, unit('battle_tank'), 2200, freeze: true);
      g.update(frame);
      final summoned = g.playerState.unitsSummoned;
      final gold = g.playerState.wallet.gold;

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.playerState.xp, 0);
      simulate(g, 1.9);
      final paras = g.registry.aliveOf(BattleSide.player).where((u) => u.config.id == 'machine_gunner').toList();
      expect(paras, hasLength(catalog.findAbility('airborne_drop')!.count));
      expect(paras.every((u) => u.landing), isTrue, reason: 'floating down');
      expect(paras.every((u) => u.backX < front.backX), isTrue, reason: 'they land behind the front unit');
      final spots = [for (final u in paras) u.x];
      simulate(g, 0.5);
      expect([for (final u in paras) u.x], spots, reason: 'no walking under a parachute');

      simulate(g, 2);
      expect(paras.every((u) => !u.landing), isTrue);
      expect(g.playerState.unitsSummoned, summoned, reason: 'not counted as summoned');
      expect(g.playerState.wallet.gold, greaterThanOrEqualTo(gold), reason: 'no gold spent');
    });

    testWithGame('Airborne Drop needs room in the army', () => quiet(era6), (g) async {
      simulate(g, 30.1);
      for (var i = 0; i < g.setup.rules.maxUnitsPerSide; i++) {
        spawnUnit(g, BattleSide.player, unit('shield_trooper'), 300 + i * 10.0, freeze: true);
      }
      affordAbility(g);
      final xp = g.playerState.xp;

      expect(g.useAbility(BattleSide.player), AbilityBlock.armyFull);
      expect(g.playerState.xp, xp, reason: 'nothing spent');
    });

    testWithGame('Orbital Lance sweeps from the enemy front back, burning what it passes', () => quiet(era7), (
      g,
    ) async {
      simulate(g, 30.1);
      final front = spawnUnit(g, BattleSide.enemy, unit('mech_walker'), 1500, freeze: true);
      final behind = spawnUnit(g, BattleSide.enemy, unit('mech_walker'), 1850, freeze: true);
      final beyond = spawnUnit(g, BattleSide.enemy, unit('mech_walker'), 2700, freeze: true);
      g.update(frame);

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 4);
      expect(front.hp, lessThan(front.stats.maxHp));
      expect(behind.hp, lessThan(behind.stats.maxHp));
      expect(beyond.hp, beyond.stats.maxHp, reason: 'past the end of the 700-long sweep');
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });

    testWithGame('Chariot Stampede hits every enemy on its path and pushes them back', () => quiet(era2), (g) async {
      simulate(g, 30.1);
      final near = place(g, BattleSide.enemy, unit('bronze_spearman'), 1200);
      final far = place(g, BattleSide.enemy, unit('bastion_guard'), 1600);
      final positions = (near.x, far.x);

      affordAbility(g);
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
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
      // Spawned at once, so the AI's own units cannot pick them off first.
      for (final x in [1900.0, 1950.0, 2000.0]) {
        spawnUnit(g, BattleSide.player, unit('stone_warrior'), x, freeze: true);
      }
      g.enemyState
        ..abilityCooldown = 0
        ..xp = 300;
      g.commander!.decide();

      expect(g.enemyState.abilityCooldown, greaterThan(0));
      expect(g.enemyState.xp, closeTo(100, 1e-9), reason: 'it pays the XP like the player');
    });

    testWithGame('holds its ability while it lacks the XP for it', () => withAi(era1), (g) async {
      simulate(g, 30.1);
      // Spawned at once, so the AI's own units cannot pick them off first.
      for (final x in [1900.0, 1950.0, 2000.0]) {
        spawnUnit(g, BattleSide.player, unit('stone_warrior'), x, freeze: true);
      }
      g.enemyState
        ..abilityCooldown = 0
        ..xp = 150;
      g.commander!.decide();

      expect(g.enemyState.abilityCooldown, 0);
      expect(g.enemyState.xp, 150);
    });

    testWithGame(
      'pays an XP cost scaled like its evolve threshold',
      () => withAi(PrepareBattle(catalog)(stageId: 'mortal_stage01', difficultyId: 'hard')),
      (g) async {
        expect(g.enemyState.abilityXpCost, closeTo(200 * g.setup.difficulty.aiEvolveXpMultiplier, 1e-9));
        expect(g.enemyState.abilityXpCost, lessThan(200), reason: 'Hard: the AI evolves sooner, so pays less');
        expect(g.playerState.abilityXpCost, 200);
      },
    );

    testWithGame('keeps its ability when nobody is near', () => withAi(era1), (g) async {
      simulate(g, 30.1);
      g.enemyState
        ..abilityCooldown = 0
        ..xp = 300;
      g.commander!.decide();

      expect(g.enemyState.abilityCooldown, 0);
    });
  });

  group('a super unit in the line', () {
    testWithGame('lets the allies behind it walk on past it', () => quiet(era1), (g) async {
      final king = spawnUnit(g, BattleSide.player, unit('mammoth_king'), 800, freeze: true);
      final warrior = spawnUnit(g, BattleSide.player, unit('stone_warrior'), 600);
      spawnUnit(g, BattleSide.enemy, unit('stone_warrior'), 1500, freeze: true);

      simulate(g, 8);

      expect(warrior.x, greaterThan(king.x + 100), reason: 'it did not queue behind the giant');
    });

    testWithGame('while a regular unit still blocks the allies behind it', () => quiet(era1), (g) async {
      final guardian = spawnUnit(g, BattleSide.player, unit('mammoth_guardian'), 800, freeze: true);
      final warrior = spawnUnit(g, BattleSide.player, unit('stone_warrior'), 600);
      spawnUnit(g, BattleSide.enemy, unit('stone_warrior'), 1500, freeze: true);

      simulate(g, 8);

      expect(warrior.frontX, lessThanOrEqualTo(guardian.backX));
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

    testWithGame('never runs more eras ahead than the difficulty allows', () => withAi(era1), (g) async {
      g.enemyState.xp = 99999;
      g.commander!.decide();
      expect(g.enemyState.era.id, 'mortal_era02');

      g.commander!.decide();
      expect(g.evolveCheck(BattleSide.enemy), EvolveBlock.aiLeadCapped);
      expect(g.enemyState.era.id, 'mortal_era02', reason: 'one era ahead at most on Normal');

      g.playerState.xp = 1000;
      g.evolve(BattleSide.player);
      g.commander!.decide();
      expect(g.enemyState.era.id, 'mortal_era03', reason: 'the player caught up, so it may move on');
    });

    testWithGame('needs the enemy AI: without it the eras stay independent', () => quiet(era1), (g) async {
      g.playerState.xp = 990;
      g.update(frame);
      expect(g.enemyState.era.id, 'mortal_era01');
    });
  });
}
