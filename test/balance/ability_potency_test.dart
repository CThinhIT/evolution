@Tags(['sim'])
library;

import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

import '../helpers/battle_harness.dart';
import '../helpers/test_catalog.dart';

/// Balance report, not a check: fires each era's ability at a typical enemy
/// line (melee, melee, striker, ranged, ranged, tank) of the same era, and
/// of the next era (the AI is usually one era ahead), and prints what the
/// XP spent buys back: units killed, share of the line's HP taken, and the
/// XP refunded by those kills (2 x their cost). Skipped in the normal run
/// (tag `sim`).
void main() {
  late GameCatalog catalog;
  setUpAll(() async => catalog = await loadBundledCatalog());

  // One trial per era: the player starts in that era.
  const stages = [
    'mortal_stage01',
    'mortal_stage_era02_trial',
    'mortal_stage_era03_trial',
    'mortal_stage_era04_trial',
    'mortal_stage_era05_trial',
    'mortal_stage_era06_trial',
    'mortal_stage_era07_trial',
    'infernal_stage01',
    'infernal_stage_era02_trial',
    'infernal_stage_era03_trial',
    'infernal_stage_era04_trial',
    'infernal_stage_era05_trial',
    'infernal_stage_era06_trial',
    'infernal_stage_era07_trial',
  ];
  for (final stageId in stages) {
    for (final ahead in [0, 1]) {
      testWithGame(
        '$stageId ability vs a line ${ahead == 0 ? 'of the same era' : 'one era ahead'}',
        () => EvolutionBattleGame(
          setup: PrepareBattle(catalog)(stageId: stageId, difficultyId: 'normal'),
          loadArt: false,
          enemyAiEnabled: false,
          random: math.Random(4),
        ),
        (g) async {
          final era = g.playerState.era;
          final realmEras = catalog.erasOf(catalog.findRealm(era.realmId)!);
          final index = era.order - 1 + ahead;
          if (index >= realmEras.length || !realmEras[index].designed) return;
          final enemyEra = realmEras[index];
          final roster = catalog.rosterOf(enemyEra);
          UnitConfig role(String name) => roster.firstWhere((u) => u.role.name == name);
          final line = [role('melee'), role('melee'), role('striker'), role('ranged'), role('ranged'), role('tank')];
          simulate(g, 30.1);
          final pack = [
            for (var i = 0; i < line.length; i++)
              spawnUnit(g, BattleSide.enemy, line[i], 1500 + i * 70.0, freeze: true),
          ];
          final cost = g.playerState.abilityXpCost;
          g.playerState.xp = cost;
          g.useAbility(BattleSide.player);
          simulate(g, 8);
          final kills = pack.where((u) => !u.isAlive).toList();
          final taken = pack.fold<double>(0, (sum, u) => sum + (u.stats.maxHp - math.max(0, u.hp)));
          final total = pack.fold<double>(0, (sum, u) => sum + u.stats.maxHp);
          final refund = g.playerState.xp / cost;
          final dropped = g.registry.aliveOf(BattleSide.player).fold<int>(0, (sum, u) => sum + u.config.summonCost);
          // ignore: avoid_print
          print(
            'era ${era.order} ${g.playerState.ability!.id.padRight(16)} vs era ${enemyEra.order}: '
            'kills ${kills.length}/6 (${kills.map((u) => u.config.role.name).join(',')}), '
            'line HP taken ${(100 * taken / total).round()}%, '
            'XP refunded ${(100 * refund).round()}% of $cost'
            '${dropped > 0 ? ', units dropped worth $dropped gold' : ''}',
          );
        },
      );
    }
  }
}
