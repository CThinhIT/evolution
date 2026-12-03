import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/era_config.dart';
import 'package:project_evolution/data/config/models/projectile_style.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_setup.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/services/damage_calculator.dart';
import 'package:project_evolution/features/battle/domain/services/era_progression.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';
import 'package:project_evolution/features/battle/engine/systems/ability_system.dart';

import '../../../helpers/battle_harness.dart';
import '../../../helpers/test_catalog.dart';

/// Địa Ngục (the underworld realm): its first era plays end to end, the
/// later eras wait for their design.
void main() {
  late GameCatalog catalog;
  late BattleSetup match;
  late BattleSetup trial;
  late BattleSetup trial2;
  late DamageCalculator damage;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    final prepare = PrepareBattle(catalog);
    match = prepare(stageId: 'infernal_match', difficultyId: 'normal');
    trial = prepare(stageId: 'infernal_stage01', difficultyId: 'normal');
    trial2 = prepare(stageId: 'infernal_stage_era02_trial', difficultyId: 'normal');
    damage = DamageCalculator.fromRules(catalog.rules);
  });

  EvolutionBattleGame quiet(BattleSetup setup) =>
      EvolutionBattleGame(setup: setup, loadArt: false, enemyAiEnabled: false, random: math.Random(7));

  UnitConfig unit(String id) => catalog.findUnit(id)!;

  UnitComponent player(EvolutionBattleGame g, String id, double x, {bool freeze = false}) =>
      spawnUnit(g, BattleSide.player, unit(id), x, freeze: freeze);

  UnitComponent enemy(EvolutionBattleGame g, String id, double x, {bool freeze = true}) =>
      spawnUnit(g, BattleSide.enemy, unit(id), x, freeze: freeze);

  int lost(UnitComponent u) => u.stats.maxHp - u.hp;

  /// Damage [attack] does to a unit of type [unitId] after its defense.
  int hit(int attack, String unitId) {
    final target = unit(unitId);
    return damage.compute(
      attack: attack,
      defense: target.stats.defense,
      defenseScaling: catalog.findEra(target.eraId)!.defenseScaling,
    );
  }

  group('the main battle', () {
    testWithGame('starts both sides in Hồng Hoang Ngục with the underworld army', () => quiet(match), (g) async {
      expect(g.playerState.era.id, 'infernal_era01');
      expect(g.enemyState.era.id, 'infernal_era01');
      expect(g.hud.roster.value.map((u) => u.id), [
        'pit_imp',
        'ember_flinger',
        'hellhound',
        'soul_wisp',
        'magma_golem',
        'lava_behemoth',
      ]);
      expect(g.turretOptions.map((t) => t.id), ['skull_spitter', 'brimstone_cauldron', 'lava_spout']);
      expect(g.playerState.ability?.id, 'magma_eruption');
      expect(g.playerBase.displayName, 'Hang Quỷ Hồng Hoang');
      expect(g.playerBase.maxHp, 1000);
      expect(g.background.style, BackdropStyle.brimstone);
    });

    testWithGame('evolves into Âm Phủ Cổ with its army, turrets, base and scenery', () => quiet(match), (g) async {
      expect(g.setup.reachableFrom(g.playerState.era), hasLength(7));
      g.playerState.xp = 1000;
      expect(g.evolve(BattleSide.player), EvolveBlock.none);
      expect(g.playerState.era.id, 'infernal_era02');
      expect(g.hud.roster.value.map((u) => u.id), [
        'bone_spearman',
        'bone_archer',
        'bone_chariot',
        'soul_medium',
        'ox_head_warden',
        'nai_ha_ferry',
      ]);
      expect(g.turretOptions.map((t) => t.id), ['bone_ballista', 'soul_lantern', 'skull_catapult']);
      expect(g.playerState.ability?.id, 'vong_xuyen_tide');
      expect(g.playerBase.displayName, 'Thành Xương Nại Hà');
      expect(g.playerBase.maxHp, 1600);
      expect(g.background.style, BackdropStyle.netherRiver);
    });

    testWithGame('runs through all seven underworld eras and stops at the last', () => quiet(match), (g) async {
      final styles = [g.background.style];
      for (var era = 2; era <= 7; era++) {
        g.playerState.xp = 999999;
        expect(g.evolve(BattleSide.player), EvolveBlock.none);
        expect(g.playerState.era.order, era);
        styles.add(g.background.style);
      }
      expect(styles, [
        BackdropStyle.brimstone,
        BackdropStyle.netherRiver,
        BackdropStyle.judgmentHalls,
        BackdropStyle.fireSea,
        BackdropStyle.soulFoundry,
        BackdropStyle.steelPrison,
        BackdropStyle.voidAbyss,
      ]);
      expect(g.playerBase.displayName, 'Tháp Hư Không');
      expect(g.playerState.ability?.id, 'abyssal_singularity');
      g.playerState.xp = 999999;
      expect(g.evolve(BattleSide.player), EvolveBlock.finalEra);
    });
  });

  group('Magma Eruption', () {
    testWithGame('spouts lava in a line from the enemy front back, burning what it hits', () => quiet(trial), (
      g,
    ) async {
      final eruption = catalog.findAbility('magma_eruption')!;
      simulate(g, 30.1);
      // Magma Golems: big enough to survive, no attacks while frozen.
      final front = enemy(g, 'magma_golem', 1100);
      final behind = enemy(g, 'magma_golem', 1450);
      final beyond = enemy(g, 'magma_golem', 1100 + eruption.length + eruption.radius + 120);
      final ally = player(g, 'magma_golem', 900, freeze: true);
      g.update(frame);
      final frontX = front.x;

      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, eruption.duration, until: () => front.status.burning);
      expect(front.status.burning, isTrue, reason: 'the first column sets the front unit alight');
      expect(front.x, greaterThan(frontX), reason: 'knocked back towards its base');
      simulate(g, eruption.duration + 1);

      expect(lost(front), greaterThan(0));
      expect(lost(behind), greaterThan(0));
      expect(lost(beyond), 0, reason: 'past the end of the line');
      expect(lost(ally), 0);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });

    testWithGame('erupts mid-field when no enemy is out', () => quiet(trial), (g) async {
      simulate(g, 30.1);
      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 4);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
      expect(g.playerBase.currentHp, g.playerBase.maxHp);
    });
  });

  group('unit skills', () {
    testWithGame('Searing Club sets the target alight on every 3rd blow', () => quiet(trial), (g) async {
      player(g, 'pit_imp', 800);
      final target = enemy(g, 'magma_golem', 870);

      simulate(g, 1.5);
      expect(target.status.burning, isFalse);
      simulate(g, 3, until: () => target.status.burning);
      expect(target.status.burning, isTrue);
    });

    testWithGame('Fire Fang bites 70% harder on the opening blow and burns', () => quiet(trial), (g) async {
      player(g, 'hellhound', 700);
      final target = enemy(g, 'magma_golem', 820);

      simulate(g, 3, until: () => lost(target) > 0);
      expect(lost(target), hit((24 * 1.7).round(), 'magma_golem'));
      expect(target.status.burning, isTrue);
    });

    testWithGame('Ghost Light mends every hurt ally around the wisp when it appears', () => quiet(trial), (g) async {
      final hurt = player(g, 'magma_golem', 700, freeze: true)..receiveDamage(200);
      final far = player(g, 'magma_golem', 300, freeze: true)..receiveDamage(200);
      player(g, 'soul_wisp', 640, freeze: true);

      g.update(frame);
      expect(hurt.status.regenerating, isTrue);
      expect(far.status.regenerating, isFalse, reason: 'out of the 130 radius');
    });

    testWithGame('Magma Hide burns melee attackers for 30% of the damage taken', () => quiet(trial), (g) async {
      final golem = enemy(g, 'magma_golem', 900);
      final imp = player(g, 'pit_imp', 860, freeze: true);

      g.strikes.schedule(side: BattleSide.player, origin: imp, target: golem, damage: 100, windup: 0);
      simulate(g, 0.6);

      final taken = hit(100, 'magma_golem');
      expect(lost(golem), taken);
      expect(lost(imp), (taken * 0.3).round());
    });

    testWithGame('the Lava Behemoth breathes brimstone on the enemies right in front', () => quiet(trial), (g) async {
      final behemoth = player(g, 'lava_behemoth', 600, freeze: true);
      final near = enemy(g, 'magma_golem', behemoth.frontX + 90);
      final far = enemy(g, 'magma_golem', behemoth.frontX + 420);

      simulate(g, 7.8);
      expect(lost(near), 0);
      simulate(g, 0.4);
      expect(lost(near), hit(40, 'magma_golem'));
      expect(near.status.burning, isTrue);
      expect(lost(far), 0);
    });
  });

  group('Âm Phủ Cổ (era 02)', () {
    testWithGame('Reassemble: a fallen bone spearman gets back up once, at 40% HP', () => quiet(trial2), (g) async {
      final spearman = player(g, 'bone_spearman', 700, freeze: true);
      g.strikes.hitNow(BattleSide.enemy, spearman, 5000, trueDamage: true);
      expect(spearman.isAlive, isTrue, reason: 'it falls apart instead of dying');
      expect(spearman.reassembling, isTrue);
      expect(g.registry.aliveOf(BattleSide.player), contains(spearman));
      expect(g.enemyState.kills, 0);
      expect(
        g.strikes.hitNow(BattleSide.enemy, spearman, 5000, trueDamage: true),
        0,
        reason: 'no damage while in pieces',
      );

      simulate(g, 1.6);
      expect(spearman.reassembling, isFalse);
      expect(spearman.hp, (spearman.stats.maxHp * 0.4).round());

      g.strikes.hitNow(BattleSide.enemy, spearman, 5000, trueDamage: true);
      expect(spearman.isAlive, isFalse, reason: 'only once');
      expect(g.enemyState.kills, 1);
    });

    testWithGame('Soulmark Arrow marks the target on every 4th shot', () => quiet(trial2), (g) async {
      player(g, 'bone_archer', 700);
      final target = enemy(g, 'ox_head_warden', 860);

      simulate(g, 3, until: () => lost(target) > 0);
      expect(target.status.exposed, isFalse, reason: 'the first arrow is plain');
      simulate(g, 8, until: () => target.status.exposed);
      expect(target.status.exposed, isTrue);
    });

    testWithGame('Soul Charge doubles the opening blow and heals the chariot by half of it', () => quiet(trial2), (
      g,
    ) async {
      final chariot = player(g, 'bone_chariot', 600)..receiveDamage(150);
      final before = chariot.hp;
      final target = enemy(g, 'ox_head_warden', 820);

      simulate(g, 4, until: () => lost(target) > 0);
      final taken = hit(38 * 2, 'ox_head_warden');
      expect(lost(target), taken);
      expect(chariot.hp, before + (taken * 0.5).round());
    });

    testWithGame('Soul Call lets nearby allies heal by 30% of what their blows deal', () => quiet(trial2), (g) async {
      player(g, 'soul_medium', 600, freeze: true);
      final spearman = player(g, 'bone_spearman', 700)..receiveDamage(100);
      final far = player(g, 'bone_spearman', 300, freeze: true);
      final before = spearman.hp;
      final target = enemy(g, 'ox_head_warden', 790);

      g.update(frame);
      expect(spearman.status.draining, isTrue);
      expect(far.status.draining, isFalse, reason: 'out of the 160 radius');
      simulate(g, 3, until: () => lost(target) > 0);
      expect(spearman.hp, before + (lost(target) * 0.3).round());
    });

    testWithGame('Devour Soul heals the warden by 40% of every blow', () => quiet(trial2), (g) async {
      final warden = player(g, 'ox_head_warden', 700)..receiveDamage(300);
      final before = warden.hp;
      final target = enemy(g, 'ox_head_warden', 820);

      simulate(g, 4, until: () => lost(target) > 0);
      expect(warden.hp, before + (lost(target) * 0.4).round());
    });

    testWithGame('the Nai Ha Ferry throws soul fire at the four front enemies in reach', () => quiet(trial2), (
      g,
    ) async {
      final ferry = player(g, 'nai_ha_ferry', 600, freeze: true);
      final near = [for (var i = 0; i < 4; i++) enemy(g, 'ox_head_warden', ferry.frontX + 80 + i * 50.0)];
      final beyond = enemy(g, 'ox_head_warden', ferry.frontX + 700);

      simulate(g, 2);
      for (final unit in near) {
        expect(lost(unit), greaterThan(0));
      }
      expect(lost(beyond), 0);
    });

    testWithGame('Tide of Oblivion washes over every enemy twice, pushing back and stunning', () => quiet(trial2), (
      g,
    ) async {
      simulate(g, 30.1);
      final front = enemy(g, 'ox_head_warden', 1300);
      final back = enemy(g, 'ox_head_warden', 1900);
      final ally = player(g, 'ox_head_warden', 900, freeze: true);
      g.update(frame);
      final frontX = front.x;

      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 4, until: () => lost(front) > 0);
      expect(front.status.stunned, isTrue);
      expect(front.x, greaterThan(frontX), reason: 'swept back towards its base');
      simulate(g, 5);

      final wave = hit(catalog.findAbility('vong_xuyen_tide')!.damage, 'ox_head_warden');
      expect(lost(front), 2 * wave);
      expect(lost(back), 2 * wave);
      expect(lost(ally), 0);
      expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
    });
  });

  group('Thời 03–07 era abilities', () {
    BattleSetup trialOf(int era) =>
        PrepareBattle(catalog)(stageId: 'infernal_stage_era0${era}_trial', difficultyId: 'normal');

    testWithGame('Chains of Judgment fall on the frontmost enemies and bind them', () => quiet(trialOf(3)), (g) async {
      simulate(g, 30.1);
      final first = enemy(g, 'stone_dharmapala', 1400);
      final second = enemy(g, 'stone_dharmapala', 1600);
      final ally = player(g, 'stone_dharmapala', 900, freeze: true);
      g.update(frame);

      final chains = catalog.findAbility('judgment_chains')!;
      expect(chains.projectile, ProjectileStyle.chain);
      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, chains.duration + 0.8);

      final each = chains.count ~/ 2;
      expect(lost(first), each * hit(chains.damage, 'stone_dharmapala'));
      expect(lost(second), each * hit(chains.damage, 'stone_dharmapala'));
      expect(first.status.stunned && second.status.stunned, isTrue);
      expect(lost(ally), 0);
    });

    testWithGame('Soul Snare Traps wait in a line and snap shut under enemies', () => quiet(trialOf(5)), (g) async {
      final snares = catalog.findAbility('soul_snare_traps')!;
      expect(snares.projectile, ProjectileStyle.chain);
      simulate(g, 30.1);
      final front = enemy(g, 'boiler_brute', 1500);
      g.update(frame);

      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      expect(g.abilities.minesLaid, snares.count);
      simulate(g, 1.2);
      expect(lost(front), greaterThan(0));
      expect(g.abilities.minesLaid, lessThan(snares.count));
    });

    testWithGame('Bat Drop lands Hellfire Gunners behind the front line', () => quiet(trialOf(6)), (g) async {
      simulate(g, 30.1);
      g.playerState.xp = g.playerState.abilityXpCost;
      expect(g.useAbility(BattleSide.player), AbilityBlock.none);
      simulate(g, 8);
      final dropped = g.registry.aliveOf(BattleSide.player).where((u) => u.config.id == 'hellfire_gunner');
      expect(dropped, hasLength(catalog.findAbility('bat_drop')!.count));
    });

    testWithGame(
      'the Abyssal Singularity drifts from the enemy front back, crushing what it passes',
      () => quiet(trialOf(7)),
      (g) async {
        simulate(g, 30.1);
        final front = enemy(g, 'horned_mech', 1500);
        final behind = enemy(g, 'horned_mech', 1850);
        final beyond = enemy(g, 'horned_mech', 2700);
        g.update(frame);

        g.playerState.xp = g.playerState.abilityXpCost;
        expect(g.useAbility(BattleSide.player), AbilityBlock.none);
        simulate(g, 6.5);
        expect(lost(front), greaterThan(0));
        expect(lost(behind), greaterThan(0));
        expect(lost(beyond), 0, reason: 'past the end of the 640-long drift');
        expect(g.enemyBase.currentHp, g.enemyBase.maxHp);
      },
    );
  });
}
