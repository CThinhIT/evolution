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
      final opening = damage.compute(attack: (26 * 1.8).round(), defense: 22);
      expect(lost(target), opening);
      simulate(g, 1.5, until: () => lost(target) > opening);
      expect(lost(target) - opening, damage.compute(attack: 26, defense: 22));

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
      expect(before - guardian.hp, (damage.compute(attack: 100, defense: 22) * 0.6).round());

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
      expect(lost(target), damage.compute(attack: 76, defense: 8));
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
      final hit = damage.compute(attack: 120, defense: 8);
      expect([for (final u in inPath) lost(u)], [hit, hit, hit]);
      expect(lost(beyond), 0);

      simulate(g, 5);
      expect(lost(inPath.first), hit, reason: '10 second interval');
    });

    testWithGame('Bronze Body ignores stuns and knockbacks and shrugs off 30% of ranged damage', quiet, (g) async {
      final colossus = player(g, 'bronze_colossus', 600, freeze: true);

      expect(colossus.status.stun(2), isFalse);
      expect(colossus.knockBack(100, 0), isFalse);
      expect(colossus.x, 600);

      final melee = damage.compute(attack: 100, defense: 34);
      expect(g.strikes.hitNow(BattleSide.enemy, colossus, 100), melee);
      expect(g.strikes.hitNow(BattleSide.enemy, colossus, 100, ranged: true), (melee * 0.7).round());
    });
  });

  group('era 03', () {
    testWithGame('Armor Breaker ignores defense on every 3rd blow', quiet, (g) async {
      player(g, 'steel_swordsman', 800);
      final target = enemy(g, 'mammoth_guardian', 860);

      simulate(g, 2.5);
      final plain = damage.compute(attack: 50, defense: 22);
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
      final charge = damage.compute(attack: (60 * 2.2).round(), defense: 8);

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

      final taken = damage.compute(attack: 100, defense: 50);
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
      final arrow = damage.compute(attack: 36, defense: 8);
      expect([for (final u in inRange) lost(u)], [arrow, arrow, arrow]);
      expect(lost(beyond), 0);
      simulate(g, 1.5);
      expect(lost(inRange.first), arrow, reason: 'next volley after 3 seconds');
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
