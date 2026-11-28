import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_setup.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/services/damage_calculator.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

import '../../../helpers/battle_harness.dart';
import '../../../helpers/test_catalog.dart';

void main() {
  late GameCatalog catalog;
  late BattleSetup setup;
  late DamageCalculator damage;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    setup = PrepareBattle(catalog)(stageId: 'mortal_stage_era02_trial', difficultyId: 'normal');
    damage = DamageCalculator.fromRules(catalog.rules);
  });

  /// Damage [attack] does to a unit of type [unitId] after its defense, with
  /// the defense scaling of the unit's own era.
  int hit(int attack, String unitId) {
    final unit = catalog.findUnit(unitId)!;
    return damage.compute(
      attack: attack,
      defense: unit.stats.defense,
      defenseScaling: catalog.findEra(unit.eraId)!.defenseScaling,
    );
  }

  /// No enemy AI, no art. The era 02 stage loads the skills of both eras.
  EvolutionBattleGame quiet() =>
      EvolutionBattleGame(setup: setup, loadArt: false, enemyAiEnabled: false, random: math.Random(3));

  UnitConfig unit(String id) => catalog.findUnit(id)!;

  UnitComponent player(EvolutionBattleGame g, String id, double x, {bool freeze = false}) =>
      spawnUnit(g, BattleSide.player, unit(id), x, freeze: freeze);

  UnitComponent enemy(EvolutionBattleGame g, String id, double x, {bool freeze = true}) =>
      spawnUnit(g, BattleSide.enemy, unit(id), x, freeze: freeze);

  int lost(UnitComponent u) => u.stats.maxHp - u.hp;

  group('era 01', () {
    testWithGame('Rock Smash stuns the target on every 4th blow', quiet, (g) async {
      player(g, 'stone_warrior', 800);
      final target = enemy(g, 'mammoth_guardian', 870);

      simulate(g, 2.5);
      expect(target.status.stunned, isFalse);
      simulate(g, 2, until: () => target.status.stunned);
      expect(target.status.stunned, isTrue);
    });

    testWithGame('Piercing Javelin goes through two more units on every 3rd throw', quiet, (g) async {
      player(g, 'tribal_hunter', 700);
      enemy(g, 'stone_warrior', 820);
      final second = enemy(g, 'stone_warrior', 880);
      final third = enemy(g, 'stone_warrior', 940);

      simulate(g, 2);
      expect(lost(second), 0);
      simulate(g, 1.5);
      expect(lost(second), greaterThan(0));
      expect(lost(third), greaterThan(0));
    });

    testWithGame('Pounce hits 80% harder once, and a kill brings a burst of speed', quiet, (g) async {
      final beast = player(g, 'wild_beast', 800);
      final target = enemy(g, 'mammoth_guardian', 900);

      simulate(g, 1, until: () => lost(target) > 0);
      final opening = hit((26 * 1.8).round(), 'mammoth_guardian');
      expect(lost(target), opening);
      simulate(g, 1.5, until: () => lost(target) > opening);
      expect(lost(target) - opening, hit(26, 'mammoth_guardian'));

      final prey = enemy(g, 'stone_warrior', 1500);
      g.strikes.hitNow(BattleSide.player, prey, 100000, by: beast);
      expect(beast.status.speedMultiplier, closeTo(1.2, 1e-9));
    });

    testWithGame('blows at a base stay plain and keep the opening strike for a unit', quiet, (g) async {
      final beast = player(g, 'wild_beast', 600);
      beast.x = g.enemyBase.frontX - beast.halfBody - 10;
      final full = g.enemyBase.currentHp;

      simulate(g, 1, until: () => g.enemyBase.currentHp < full);
      expect(full - g.enemyBase.currentHp, 26, reason: 'no Pounce bonus on a base');
      expect(beast.skills.states.single.spent, isFalse);
    });

    testWithGame('Ancestral Blessing heals allies near the shaman every 4 seconds', quiet, (g) async {
      player(g, 'tribal_shaman', 600, freeze: true);
      final near = player(g, 'stone_warrior', 680, freeze: true);
      final far = player(g, 'stone_warrior', 900, freeze: true);
      near.receiveDamage(60);
      far.receiveDamage(60);

      simulate(g, 3.8);
      expect(near.hp, 90);
      simulate(g, 0.3);
      expect(near.hp, 102);
      expect(far.hp, 90, reason: 'out of range');
    });

    testWithGame('Tusk Wall cuts damage by 40% below half HP, then cools down', quiet, (g) async {
      final guardian = player(g, 'mammoth_guardian', 600, freeze: true);
      g.update(frame);
      expect(guardian.status.guarded, isFalse);

      guardian.receiveDamage(300);
      g.update(frame);
      expect(guardian.status.guarded, isTrue);
      final before = guardian.hp;
      g.strikes.hitNow(BattleSide.enemy, guardian, 100);
      expect(before - guardian.hp, (hit(100, 'mammoth_guardian') * 0.6).round());

      simulate(g, 4.1);
      expect(guardian.status.guarded, isFalse, reason: 'lasts 4 seconds');
      simulate(g, 7.5);
      expect(guardian.status.guarded, isFalse, reason: '12 second cooldown');
      simulate(g, 0.6);
      expect(guardian.status.guarded, isTrue);
    });

    testWithGame('Earthshaker Stomp splashes on every 3rd blow and knocks back small units only', quiet, (g) async {
      player(g, 'mammoth_king', 600);
      final guardian = enemy(g, 'mammoth_guardian', 770);
      final near = enemy(g, 'stone_warrior', 830);
      final far = enemy(g, 'stone_warrior', 1000);

      simulate(g, 5.2);
      expect(lost(near), 0, reason: 'the first two blows are single hits');
      simulate(g, 0.8);
      expect(lost(near), greaterThan(0));
      expect(near.x, closeTo(875, 1e-6), reason: 'small units are pushed back 45');
      expect(guardian.x, 770, reason: 'large units stand firm');
      expect(lost(far), 0);
    });

    testWithGame('Ancient Roar boosts nearby allies the moment the king appears', quiet, (g) async {
      final king = player(g, 'mammoth_king', 600, freeze: true);
      final near = player(g, 'stone_warrior', 760, freeze: true);
      final far = player(g, 'stone_warrior', 900, freeze: true);

      g.update(frame);
      expect(king.status.damageMultiplier, closeTo(1.2, 1e-9));
      expect(near.status.damageMultiplier, closeTo(1.2, 1e-9));
      expect(far.status.damageMultiplier, 1);
    });
  });

  group('era 02', () {
    testWithGame('Shield Wall adds defense for each spearman right next to another', quiet, (g) async {
      final first = player(g, 'bronze_spearman', 600, freeze: true);
      final middle = player(g, 'bronze_spearman', 664, freeze: true);
      final last = player(g, 'bronze_spearman', 728, freeze: true);
      final alone = player(g, 'bronze_spearman', 1000, freeze: true);

      g.update(frame);
      expect(middle.defense, 14 + 12);
      expect(first.defense, 14 + 6);
      expect(last.defense, 14 + 6);
      expect(alone.defense, 14);
    });

    testWithGame('Fire Arrow sets the target alight on every 4th shot', quiet, (g) async {
      player(g, 'bronze_archer', 700);
      final target = enemy(g, 'mammoth_guardian', 800);

      simulate(g, 3);
      expect(target.status.burning, isFalse);
      simulate(g, 2, until: () => target.status.burning);
      expect(target.status.burning, isTrue);
    });

    testWithGame('Charge doubles the first hit and knocks a small unit back', quiet, (g) async {
      player(g, 'war_chariot', 700);
      final target = enemy(g, 'stone_warrior', 780);

      simulate(g, 0.5, until: () => lost(target) > 0);
      expect(lost(target), hit(76, 'stone_warrior'));
      expect(target.x, closeTo(840, 1e-6));
    });

    testWithGame('Sunward Ward shields the weakest ally in range every 6 seconds', quiet, (g) async {
      player(g, 'sun_priest', 600, freeze: true);
      final weak = player(g, 'stone_warrior', 650, freeze: true);
      final healthy = player(g, 'stone_warrior', 700, freeze: true);
      weak.receiveDamage(75);

      simulate(g, 6.1);
      expect(weak.status.shield, 60);
      expect(healthy.status.shield, 0);
      final hp = weak.hp;
      g.strikes.hitNow(BattleSide.enemy, weak, 40);
      expect(weak.hp, hp, reason: 'the shield soaks the hit');
    });

    testWithGame('Bronze Wall blocks one projectile every 3 seconds', quiet, (g) async {
      final guard = enemy(g, 'bastion_guard', 1200);

      expect(g.strikes.hitNow(BattleSide.player, guard, 60, ranged: true), 0);
      expect(g.strikes.hitNow(BattleSide.player, guard, 60, ranged: true), greaterThan(0));
      expect(g.strikes.hitNow(BattleSide.player, guard, 60), greaterThan(0), reason: 'melee is never blocked');
      simulate(g, 3.1);
      expect(g.strikes.hitNow(BattleSide.player, guard, 60, ranged: true), 0);
    });

    testWithGame('Solar Beam hits every enemy along 320 units, then recharges', quiet, (g) async {
      player(g, 'bronze_colossus', 600, freeze: true);
      final inPath = [enemy(g, 'stone_warrior', 760), enemy(g, 'stone_warrior', 900), enemy(g, 'stone_warrior', 1020)];
      final beyond = enemy(g, 'stone_warrior', 1150);

      g.update(frame);
      final quake = hit(120, 'stone_warrior');
      expect([for (final u in inPath) lost(u)], [quake, quake, quake]);
      expect(lost(beyond), 0);

      simulate(g, 5);
      expect(lost(inPath.first), quake, reason: '10 second interval');
    });

    testWithGame('Bronze Body ignores stuns and knockbacks and shrugs off 30% of ranged damage', quiet, (g) async {
      final colossus = player(g, 'bronze_colossus', 600, freeze: true);

      expect(colossus.status.stun(2), isFalse);
      expect(colossus.knockBack(100, 0), isFalse);
      expect(colossus.x, 600);

      final melee = hit(100, 'bronze_colossus');
      expect(g.strikes.hitNow(BattleSide.enemy, colossus, 100), melee);
      expect(g.strikes.hitNow(BattleSide.enemy, colossus, 100, ranged: true), (melee * 0.7).round());
    });
  });

  group('era 03', () {
    testWithGame('Armor Breaker ignores defense on every 3rd blow', quiet, (g) async {
      player(g, 'steel_swordsman', 800);
      final target = enemy(g, 'mammoth_guardian', 860);

      simulate(g, 2.5);
      final plain = hit(50, 'mammoth_guardian');
      expect(lost(target), 2 * plain + 50);
    });

    testWithGame('Arcing Volley splashes around the target on every 3rd shot', quiet, (g) async {
      player(g, 'longbowman', 600);
      enemy(g, 'stone_warrior', 820);
      final behind = enemy(g, 'stone_warrior', 860);
      final far = enemy(g, 'stone_warrior', 1000);

      simulate(g, 2.8);
      expect(lost(behind), 0);
      simulate(g, 0.8);
      expect(lost(behind), greaterThan(0));
      expect(lost(far), 0);
    });

    testWithGame('Lance Charge stuns, and re-arms after 3 seconds without fighting', quiet, (g) async {
      player(g, 'lance_knight', 700);
      final first = enemy(g, 'stone_warrior', 790);
      final second = enemy(g, 'stone_warrior', 1200);
      final charge = hit((60 * 2.2).round(), 'stone_warrior');

      simulate(g, 0.5, until: () => lost(first) > 0);
      expect(lost(first), charge);
      expect(first.status.stunned, isTrue);

      simulate(g, 8, until: () => lost(second) > 0);
      expect(first.isAlive, isFalse);
      expect(lost(second), charge, reason: 'a fresh charge after riding to the next enemy');
    });

    testWithGame('Cleansing Bell heals and lifts stuns and burns', quiet, (g) async {
      player(g, 'bell_monk', 600, freeze: true);
      final ally = player(g, 'stone_warrior', 660, freeze: true);
      ally
        ..receiveDamage(50)
        ..status.stun(20)
        ..status.burn(6, 20);

      simulate(g, 5.1);
      expect(ally.status.stunned, isFalse);
      expect(ally.status.burning, isFalse);
      expect(ally.hp, greaterThan(86), reason: 'about 30 burn damage before the bell, then healed 18');
    });

    testWithGame('Thorn Plate hits melee attackers back for 30% of the damage taken', quiet, (g) async {
      final knight = enemy(g, 'bulwark_knight', 900);
      final brute = player(g, 'stone_warrior', 860, freeze: true);
      final archer = player(g, 'tribal_hunter', 700, freeze: true);

      g.strikes.schedule(side: BattleSide.player, origin: brute, target: knight, damage: 100, windup: 0);
      g.strikes.schedule(
        side: BattleSide.player,
        origin: archer,
        target: knight,
        damage: 100,
        windup: 0,
        projectile: catalog.findUnit('tribal_hunter')!.projectile,
      );
      simulate(g, 0.6);

      final taken = hit(100, 'bulwark_knight');
      expect(lost(knight), 2 * taken);
      expect(lost(brute), (taken * 0.3).round());
      expect(lost(archer), 0, reason: 'ranged hits are not reflected');
    });

    testWithGame('Battering Ram doubles blows at a base', quiet, (g) async {
      final tower = player(g, 'siege_tower', 600);
      tower.x = g.enemyBase.frontX - tower.halfBody - 20;
      final full = g.enemyBase.currentHp;

      simulate(g, 1.5, until: () => g.enemyBase.currentHp < full);
      expect(full - g.enemyBase.currentHp, 150 * 2);
    });

    testWithGame('Tower Archers shoot the three frontmost enemies in range', quiet, (g) async {
      player(g, 'siege_tower', 600, freeze: true);
      final inRange = [enemy(g, 'stone_warrior', 800), enemy(g, 'stone_warrior', 900), enemy(g, 'stone_warrior', 1000)];
      final beyond = enemy(g, 'stone_warrior', 1100);

      simulate(g, 1);
      final arrow = hit(36, 'stone_warrior');
      expect([for (final u in inRange) lost(u)], [arrow, arrow, arrow]);
      expect(lost(beyond), 0);
      simulate(g, 1.5);
      expect(lost(inRange.first), arrow, reason: 'next volley after 3 seconds');
    });
  });

  group('era 04', () {
    testWithGame('Last Charge speeds up attacks below 40% HP', quiet, (g) async {
      final soldier = player(g, 'bayonet_infantry', 800);
      final target = enemy(g, 'grenadier', 880);

      expect(soldier.status.attackSpeedMultiplier, 1);
      soldier.receiveDamage(500);
      g.update(frame);
      expect(soldier.status.attackSpeedMultiplier, closeTo(1.5, 1e-9));
      expect(lost(target), 0, reason: 'the first blow is still being swung');
      expect(soldier.brain.attackCooldown, closeTo(1 / 1.5, 1e-6), reason: 'next blow comes 50% sooner');
    });

    testWithGame('Aimed Shot doubles every 3rd musket shot', quiet, (g) async {
      player(g, 'musketeer', 700);
      final target = enemy(g, 'mammoth_guardian', 900);

      simulate(g, 5.2);
      final plain = hit(105, 'mammoth_guardian');
      final aimed = hit(210, 'mammoth_guardian');
      expect(lost(target), 2 * plain + aimed);
    });

    testWithGame('Scattershot splashes on every 2nd shot and knocks small units back', quiet, (g) async {
      player(g, 'dragoon', 800);
      enemy(g, 'mammoth_guardian', 900);
      final beside = enemy(g, 'stone_warrior', 930);

      simulate(g, 0.8);
      expect(lost(beside), 0);
      simulate(g, 1.2);
      expect(lost(beside), greaterThan(0));
      expect(beside.x, greaterThan(930));
    });

    testWithGame('War Drums speed up allies near the drummer', quiet, (g) async {
      player(g, 'war_drummer', 600, freeze: true);
      final near = player(g, 'stone_warrior', 700, freeze: true);
      final far = player(g, 'stone_warrior', 1000, freeze: true);

      g.update(frame);
      expect(near.status.attackSpeedMultiplier, closeTo(1.3, 1e-9));
      expect(far.status.attackSpeedMultiplier, 1);
    });

    testWithGame('Grenade explodes among the front enemies', quiet, (g) async {
      player(g, 'grenadier', 600, freeze: true);
      final first = enemy(g, 'stone_warrior', 820);
      final second = enemy(g, 'stone_warrior', 870);
      final far = enemy(g, 'stone_warrior', 1100);

      simulate(g, 1.5);
      final blast = hit(90, 'stone_warrior');
      expect(lost(first), blast);
      expect(lost(second), blast);
      expect(lost(far), 0);
    });

    testWithGame('the Great Bombard shells explode and its barrage opens at once', quiet, (g) async {
      final bombard = player(g, 'great_bombard', 600, freeze: true);
      expect(g.skills.prepareAttack(bombard, atUnit: true).splashRadius, 90);

      final first = enemy(g, 'grenadier', 900);
      final second = enemy(g, 'grenadier', 1000);
      simulate(g, 2);
      expect(lost(first), greaterThan(0));
      expect(lost(second), greaterThan(0));
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });
  });

  group('era 05', () {
    testWithGame('Dig In cuts damage by 25% once the sapper has stood still for 1.5 s', quiet, (g) async {
      final walker = player(g, 'sapper', 300);
      simulate(g, 2);
      expect(walker.status.guarded, isFalse, reason: 'walking, nobody in sight');

      final sapper = player(g, 'sapper', 800);
      enemy(g, 'mammoth_guardian', 880);
      simulate(g, 0.6);
      expect(sapper.status.guarded, isFalse);
      simulate(g, 1.2);
      expect(sapper.status.guarded, isTrue, reason: 'dug in while fighting');
      final before = sapper.hp;
      sapper.receiveDamage(100);
      expect(before - sapper.hp, 75);
    });

    testWithGame('Piercing Round goes through two more units on every 3rd shot', quiet, (g) async {
      player(g, 'rifleman', 600);
      enemy(g, 'bulwark_knight', 820);
      final second = enemy(g, 'bulwark_knight', 900);
      final third = enemy(g, 'bulwark_knight', 980);

      simulate(g, 3.5);
      expect(lost(second), 0);
      simulate(g, 1.5);
      expect(lost(second), greaterThan(0));
      expect(lost(third), greaterThan(0));
    });

    testWithGame('Steam Ram doubles the opening blow, pushes back and scalds', quiet, (g) async {
      player(g, 'steam_rider', 700);
      final target = enemy(g, 'steel_swordsman', 900);

      simulate(g, 3, until: () => lost(target) > 0);
      expect(lost(target), hit(300, 'steel_swordsman'));
      expect(target.status.burning, isTrue);
      expect(target.x, greaterThan(900));
    });

    testWithGame('Field Dressing mends the weakest ally over four seconds', quiet, (g) async {
      player(g, 'field_medic', 600, freeze: true);
      final hurt = player(g, 'steam_armor', 700, freeze: true)..receiveDamage(1000);
      final fine = player(g, 'steam_armor', 760, freeze: true);
      final before = hurt.hp;

      g.update(frame);
      expect(hurt.status.regenerating, isTrue);
      simulate(g, 4.2);
      expect(hurt.hp - before, inInclusiveRange(135, 141));
      expect(hurt.status.regenerating, isFalse);
      expect(fine.hp, fine.stats.maxHp);
    });

    testWithGame('Riveted Plate takes 30 off every hit, never below 1', quiet, (g) async {
      final armor = player(g, 'steam_armor', 600, freeze: true);
      expect(armor.status.plating, 30);
      expect(armor.receiveDamage(100), 70);
      expect(armor.receiveDamage(20), 1);
    });

    testWithGame('the Land Ironclad vents scalding steam on the enemies right in front', quiet, (g) async {
      final ironclad = player(g, 'land_ironclad', 600, freeze: true);
      expect(ironclad.status.plating, 45);
      final near = enemy(g, 'bulwark_knight', ironclad.frontX + 90);
      final far = enemy(g, 'bulwark_knight', ironclad.frontX + 420);

      simulate(g, 5.8);
      expect(lost(near), 0);
      simulate(g, 0.4);
      expect(lost(near), hit(90, 'bulwark_knight'));
      expect(near.status.burning, isTrue);
      expect(lost(far), 0);
    });
  });

  group('era 06', () {
    testWithGame('Flashbang stuns everyone around the target on every 4th blow', quiet, (g) async {
      player(g, 'shield_trooper', 800);
      final target = enemy(g, 'bulwark_knight', 880);
      final beside = enemy(g, 'bulwark_knight', 930);

      simulate(g, 2.5);
      expect(target.status.stunned, isFalse);
      simulate(g, 3, until: () => beside.status.stunned);
      expect(beside.status.stunned, isTrue, reason: 'caught in the flash');
      expect(target.status.stunned, isTrue);
    });

    testWithGame('Suppressive Fire slows the target by a quarter, without stacking', quiet, (g) async {
      player(g, 'machine_gunner', 600);
      final target = enemy(g, 'bulwark_knight', 800);

      simulate(g, 2, until: () => lost(target) > 0);
      expect(target.status.suppressed, isTrue);
      expect(target.status.attackSpeedMultiplier, closeTo(0.75, 1e-9));
      simulate(g, 2);
      expect(lost(target), greaterThan(hit(74, 'bulwark_knight') * 3));
      expect(target.status.attackSpeedMultiplier, closeTo(0.75, 1e-9));
    });

    testWithGame('Strafing Run doubles the opening burst and rakes two more units', quiet, (g) async {
      player(g, 'scout_jeep', 600);
      final first = enemy(g, 'bulwark_knight', 800);
      final second = enemy(g, 'bulwark_knight', 870);
      final third = enemy(g, 'bulwark_knight', 940);

      simulate(g, 1, until: () => lost(first) > 0);
      final burst = hit(300, 'bulwark_knight');
      expect(lost(first), burst);
      expect(lost(second), burst);
      expect(lost(third), burst);
      simulate(g, 1.5);
      expect(lost(first), greaterThan(burst), reason: 'plain bursts go on');
      expect(lost(second), burst, reason: 'only the opening burst rakes the line');
    });

    testWithGame('Call Artillery shells the thickest group ahead, not the lone front unit', quiet, (g) async {
      player(g, 'radio_operator', 600, freeze: true);
      final lone = enemy(g, 'bulwark_knight', 860);
      final group = [
        for (final x in [1040.0, 1080.0, 1120.0]) enemy(g, 'bulwark_knight', x),
      ];

      simulate(g, 8.8);
      expect(group.every((u) => lost(u) == 0), isTrue, reason: 'the first call comes after 9 s');
      simulate(g, 2.6);
      expect(group.every((u) => lost(u) > 0), isTrue);
      expect(lost(lone), 0);
    });

    testWithGame('Smoke Screen shields the tank and its neighbours from shots', quiet, (g) async {
      final tank = player(g, 'battle_tank', 600, freeze: true);
      final ally = player(g, 'machine_gunner', 700, freeze: true);
      final away = player(g, 'machine_gunner', 1100, freeze: true);

      g.update(frame);
      expect(tank.status.covered, isFalse, reason: 'only below 70% HP');
      tank.receiveDamage(2500);
      g.update(frame);
      expect(tank.status.covered, isTrue);
      expect(ally.status.covered, isTrue);
      expect(away.status.covered, isFalse);
      expect(ally.receiveDamage(100, ranged: true), 60);
      expect(ally.receiveDamage(100), 100);

      simulate(g, 5.1);
      expect(ally.status.covered, isFalse);
      tank.receiveDamage(200);
      g.update(frame);
      expect(tank.status.covered, isFalse, reason: 'the launchers reload for 15 s');
    });

    testWithGame('the Gunship hovers: blows hurt half as much, nothing knocks it back', quiet, (g) async {
      final gunship = player(g, 'gunship', 600, freeze: true);
      expect(gunship.status.airborne, isTrue);
      expect(gunship.receiveDamage(100), 50);
      expect(gunship.receiveDamage(100, ranged: true), 100);
      expect(gunship.knockBack(60, 0), isFalse);
      expect(gunship.x, 600);
    });

    testWithGame('the Gunship fires a rocket salvo at the enemies in reach every 7 s', quiet, (g) async {
      player(g, 'gunship', 600, freeze: true);
      final inReach = [
        for (final x in [900.0, 980.0, 1060.0]) enemy(g, 'bulwark_knight', x),
      ];
      final far = enemy(g, 'bulwark_knight', 1400);

      simulate(g, 6.8);
      expect(inReach.every((u) => lost(u) == 0), isTrue);
      simulate(g, 1.5);
      expect(inReach.every((u) => lost(u) > 0), isTrue);
      expect(lost(far), 0);
    });
  });

  group('era 07', () {
    testWithGame('Energy Barrier starts full and refills after 3 s without a hit', quiet, (g) async {
      final droid = player(g, 'plasma_droid', 600, freeze: true);
      g.update(frame);
      expect(droid.status.shield, 400);

      droid.receiveDamage(300);
      expect(lost(droid), 0, reason: 'the barrier soaks it');
      expect(droid.status.shield, 100);
      simulate(g, 2.5);
      expect(droid.status.shield, 100);
      simulate(g, 0.7);
      expect(droid.status.shield, 400);
    });

    testWithGame('Target Lock makes the target take 20% more from everything', quiet, (g) async {
      player(g, 'laser_trooper', 600);
      final target = enemy(g, 'bulwark_knight', 800);

      simulate(g, 4, until: () => target.status.exposed);
      expect(target.status.exposed, isTrue);
      final before = target.hp;
      target.receiveDamage(100);
      expect(before - target.hp, 120);
    });

    testWithGame('EMP Strike doubles up the opening blow and jams the target skills', quiet, (g) async {
      player(g, 'hover_bike', 700);
      final tank = enemy(g, 'battle_tank', 900);

      simulate(g, 2, until: () => lost(tank) > 0);
      expect(lost(tank), hit(450, 'battle_tank'));
      expect(tank.status.jammed, isTrue);
      tank.receiveDamage(3000);
      g.update(frame);
      expect(tank.status.covered, isFalse, reason: 'its smoke launchers are jammed');
    });

    testWithGame('Nano Repair mends every hurt ally around the drone', quiet, (g) async {
      player(g, 'repair_drone', 600, freeze: true);
      final hurt = player(g, 'shield_trooper', 700, freeze: true)..receiveDamage(1000);
      final alsoHurt = player(g, 'machine_gunner', 520, freeze: true)..receiveDamage(500);
      final fine = player(g, 'shield_trooper', 760, freeze: true);

      g.update(frame);
      expect(hurt.status.regenerating, isTrue);
      expect(alsoHurt.status.regenerating, isTrue);
      expect(fine.status.regenerating, isFalse);
      simulate(g, 3.2);
      expect(lost(hurt), inInclusiveRange(1000 - 92, 1000 - 88));
    });

    testWithGame('the Deflector sends shot damage back, but not while jammed', quiet, (g) async {
      final mech = player(g, 'mech_walker', 900, freeze: true);
      final shooter = enemy(g, 'laser_trooper', 1150, freeze: false);

      simulate(g, 3, until: () => lost(mech) > 0);
      simulate(g, 0.1);
      expect(lost(shooter), greaterThan(0));

      mech.status.jam(10);
      final hp = shooter.hp;
      simulate(g, 3);
      expect(lost(mech), greaterThan(0));
      expect(shooter.hp, hp);
    });

    testWithGame('the Quantum Titan holds a big shield and fires its plasma lance every 8 s', quiet, (g) async {
      final titan = player(g, 'quantum_titan', 600, freeze: true);
      final near = enemy(g, 'bulwark_knight', titan.frontX + 200);
      final far = enemy(g, 'bulwark_knight', titan.frontX + 800);

      g.update(frame);
      expect(titan.status.shield, 2400);
      simulate(g, 7.8);
      expect(lost(near), 0);
      simulate(g, 0.4);
      expect(lost(near), hit(380, 'bulwark_knight'));
      expect(lost(far), 0);
    });
  });

  testWithGame('a burn kill counts for the side that lit it', quiet, (g) async {
    final victim = enemy(g, 'stone_warrior', 1200);
    victim
      ..receiveDamage(victim.hp - 2)
      ..status.burn(6, 3);

    simulate(g, 1);
    expect(victim.isAlive, isFalse);
    expect(g.playerState.kills, 1);
    expect(g.playerState.xp, greaterThan(0));
  });
}
