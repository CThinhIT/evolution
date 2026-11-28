import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/turret_config.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_setup.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/entities/turret_component.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';
import 'package:project_evolution/features/battle/engine/systems/base_build_system.dart';

import '../../../helpers/test_catalog.dart';

const _frame = 1 / 30;

void main() {
  late GameCatalog catalog;
  late BattleSetup era1;
  late BattleSetup era2;
  late BattleSetup era6;
  late BattleSetup era7;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    final prepare = PrepareBattle(catalog);
    era1 = prepare(stageId: 'mortal_stage01', difficultyId: 'normal');
    era2 = prepare(stageId: 'mortal_stage_era02_trial', difficultyId: 'normal');
    era6 = prepare(stageId: 'mortal_stage_era06_trial', difficultyId: 'normal');
    era7 = prepare(stageId: 'mortal_stage_era07_trial', difficultyId: 'normal');
  });

  UnitConfig unit(String id) => catalog.findUnit(id)!;
  TurretConfig turret(String id) => catalog.findTurret(id)!;

  EvolutionBattleGame game(BattleSetup setup) =>
      EvolutionBattleGame(setup: setup, loadArt: false, enemyAiEnabled: false, random: math.Random(3));

  void simulate(EvolutionBattleGame game, double seconds, {bool Function()? until}) {
    for (var t = 0.0; t < seconds; t += _frame) {
      game.update(_frame);
      if (until != null && until()) return;
    }
  }

  /// Gives a side plenty of gold so tests can focus on one rule.
  void fund(EvolutionBattleGame game, BattleSide side, [int gold = 5000]) =>
      (side == BattleSide.player ? game.playerState : game.enemyState).wallet.earn(gold.toDouble());

  /// Summons an enemy, waits out its summon cooldown, then pins it at [x].
  /// Frozen units (brain stopped) stay put but can still be hit.
  UnitComponent placeEnemy(EvolutionBattleGame game, String id, double x, {bool freeze = true}) {
    fund(game, BattleSide.enemy);
    game.summon(BattleSide.enemy, unit(id));
    final placed = game.registry.aliveOf(BattleSide.enemy).last;
    if (freeze) placed.brain.kill();
    simulate(game, unit(id).summonCooldown + _frame);
    placed.x = x;
    return placed;
  }

  group('strike timing', () {
    testWithGame('a melee hit lands only after the attack windup', () => game(era1), (g) async {
      final enemy = placeEnemy(g, 'stone_warrior', 900, freeze: false);
      fund(g, BattleSide.player);
      g.summonForPlayer(unit('stone_warrior'));
      final player = g.registry.aliveOf(BattleSide.player).single;
      // Put them face to face so the first frame starts an attack.
      player.x = enemy.backX - 200;
      enemy.x = player.frontX + 20 + enemy.halfBody;

      g.update(_frame);
      final before = enemy.hp;
      expect(g.strikes.pending, greaterThan(0));
      simulate(g, player.stats.attackWindup - 2 * _frame);
      expect(enemy.hp, before, reason: 'still winding up');
      simulate(g, 3 * _frame);
      expect(enemy.hp, lessThan(before));
    });

    testWithGame('a strike is cancelled when its attacker dies first', () => game(era1), (g) async {
      final enemy = placeEnemy(g, 'mammoth_guardian', 900);
      fund(g, BattleSide.player);
      g.summonForPlayer(unit('tribal_hunter'));
      final hunter = g.registry.aliveOf(BattleSide.player).single..x = 700;
      g.update(_frame);
      expect(g.strikes.pending, greaterThan(0));

      hunter.receiveDamage(10000);
      final hp = enemy.hp;
      simulate(g, 1);
      expect(enemy.hp, hp);
    });
  });

  group('base building', () {
    testWithGame('floors cost gold and stop at the level cap', () => game(era1), (g) async {
      expect(g.baseLevels, 1);
      expect(g.nextFloorCost, 200);
      expect(g.buildFloor(), BuildBlock.notEnoughGold);

      fund(g, BattleSide.player);
      final gold = g.playerState.wallet.gold;
      expect(g.buildFloor(), BuildBlock.none);
      expect(g.playerState.wallet.gold, gold - 200);
      expect(g.nextFloorCost, 500);
      expect(g.buildFloor(), BuildBlock.none);
      expect(g.baseLevels, 3);
      expect(g.nextFloorCost, isNull);
      expect(g.buildFloor(), BuildBlock.maxLevel);
    });

    testWithGame('turrets go in built slots of the era and sell for half', () => game(era1), (g) async {
      fund(g, BattleSide.player);
      final sling = turret('sling');

      expect(g.buildTurret(1, sling), BuildBlock.slotLocked);
      expect(g.buildTurret(0, turret('scorpion')), BuildBlock.notInEra);
      expect(g.buildTurret(0, sling), BuildBlock.none);
      expect(g.turretAt(0), same(sling));
      expect(g.buildTurret(0, turret('boulder')), BuildBlock.slotOccupied);

      final gold = g.playerState.wallet.gold;
      expect(g.sellTurret(0), BuildBlock.none);
      expect(g.playerState.wallet.gold, gold + 50);
      expect(g.turretAt(0), isNull);
      expect(g.sellTurret(0), BuildBlock.slotEmpty);
    });

    testWithGame('each floor puts its turret higher up the base', () => game(era1), (g) async {
      fund(g, BattleSide.player);
      g
        ..buildFloor()
        ..buildTurret(0, turret('sling'))
        ..buildTurret(1, turret('sling'));
      final turrets = g.playerBase.turrets.whereType<TurretComponent>().toList();
      expect(turrets, hasLength(2));
      expect(turrets[1].y, lessThan(turrets[0].y));
    });
  });

  group('turrets', () {
    testWithGame('a sling shoots the nearest enemy in range', () => game(era1), (g) async {
      fund(g, BattleSide.player);
      final enemy = placeEnemy(g, 'mammoth_guardian', 600);
      g.buildTurret(0, turret('sling'));
      final hp = enemy.hp;

      simulate(g, 2);
      expect(enemy.hp, lessThan(hp));
    });

    testWithGame('ignores enemies beyond its range', () => game(era1), (g) async {
      fund(g, BattleSide.player);
      g.buildTurret(0, turret('sling'));
      final enemy = placeEnemy(g, 'mammoth_guardian', 2000);
      final hp = enemy.hp;
      simulate(g, 2);
      expect(enemy.hp, hp);
    });

    testWithGame('a boulder splashes every enemy near the impact', () => game(era1), (g) async {
      fund(g, BattleSide.player);
      final front = placeEnemy(g, 'mammoth_guardian', 600);
      final behind = placeEnemy(g, 'mammoth_guardian', 650);
      final far = placeEnemy(g, 'mammoth_guardian', 900);
      g.buildTurret(0, turret('boulder'));
      final hp = (front.hp, behind.hp, far.hp);

      simulate(g, 2);
      expect(front.hp, lessThan(hp.$1));
      expect(behind.hp, lessThan(hp.$2));
      expect(far.hp, hp.$3);
    });

    testWithGame('a scorpion bolt pierces the enemy right behind its target', () => game(era2), (g) async {
      fund(g, BattleSide.player);
      // Spearmen: Bastion Guards would block the first bolt (Bronze Wall).
      final front = placeEnemy(g, 'bronze_spearman', 620);
      final behind = placeEnemy(g, 'bronze_spearman', 720);
      final far = placeEnemy(g, 'bronze_spearman', 1100);
      g.buildTurret(0, turret('scorpion'));
      final hp = (front.hp, behind.hp, far.hp);

      simulate(g, 1.5);
      expect(front.hp, lessThan(hp.$1));
      expect(behind.hp, lessThan(hp.$2));
      expect(far.hp, hp.$3);
    });

    testWithGame('a mirror beam heats up while it stays on one target', () => game(era2), (g) async {
      fund(g, BattleSide.player);
      final enemy = placeEnemy(g, 'bronze_colossus', 600);
      g.buildTurret(0, turret('mirror'));

      final start = enemy.hp;
      simulate(g, 1);
      final firstSecond = start - enemy.hp;
      simulate(g, 3);
      final beforeFifth = enemy.hp;
      simulate(g, 1);
      final fifthSecond = beforeFifth - enemy.hp;
      expect(firstSecond, greaterThan(0));
      expect(fifthSecond, greaterThan(firstSecond));
    });
  });

  group('era 06 turrets', () {
    testWithGame('a rocket battery spreads one salvo over the enemy line', () => game(era6), (g) async {
      final targets = [
        for (final x in [620.0, 760.0, 900.0, 1040.0]) placeEnemy(g, 'battle_tank', x),
      ];
      fund(g, BattleSide.player);
      g.buildTurret(0, turret('rocket_battery'));

      simulate(g, 2);
      expect(targets.every((t) => t.hp < t.stats.maxHp), isTrue);
    });

    testWithGame('a guided missile ignores armour', () => game(era6), (g) async {
      final tank = placeEnemy(g, 'battle_tank', 700);
      fund(g, BattleSide.player);
      g.buildTurret(0, turret('guided_missile'));

      simulate(g, 2);
      expect(tank.stats.maxHp - tank.hp, 640, reason: 'full damage through 190 defense');
    });
  });

  group('era 07 turrets', () {
    testWithGame('a tesla coil chains through four enemies, weaker at each jump', () => game(era7), (g) async {
      final line = [
        for (final x in [620.0, 700.0, 780.0, 860.0, 1400.0]) placeEnemy(g, 'laser_trooper', x),
      ];
      fund(g, BattleSide.player, 10000);
      g.buildTurret(0, turret('tesla_coil'));

      simulate(g, 1);
      final lost = [for (final unit in line) unit.stats.maxHp - unit.hp];
      expect(lost.take(4).every((hp) => hp > 0), isTrue);
      expect(lost[0], greaterThan(lost[3]));
      expect(lost[4], 0, reason: 'too far for the last jump');
    });

    testWithGame('a railgun slug goes through the line and ignores armour', () => game(era7), (g) async {
      final first = placeEnemy(g, 'mech_walker', 700);
      final second = placeEnemy(g, 'mech_walker', 800);
      fund(g, BattleSide.player, 10000);
      g.buildTurret(0, turret('railgun'));

      simulate(g, 1);
      expect(first.stats.maxHp - first.hp, 900);
      expect(second.stats.maxHp - second.hp, 900);
    });
  });

  group('enemy commander', () {
    testWithGame(
      'builds turrets on its own base when it has the gold',
      () => EvolutionBattleGame(setup: era1, loadArt: false, random: math.Random(1)),
      (g) async {
        fund(g, BattleSide.enemy, 3000);
        simulate(g, 60);
        expect(g.enemyBase.turrets.whereType<TurretComponent>(), isNotEmpty);
      },
    );
  });
}
