@Tags(['sim'])
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/engine/entities/unit_component.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';

import '../helpers/player_bot.dart';
import '../helpers/test_catalog.dart';

/// Balance report, not a check: plays whole matches with a bot on the
/// player's side and prints how they went. Skipped in the normal run; see
/// docs/ARCHITECTURE.md ("Cân bằng") for how to run it. Environment:
///
///   SIM_STAGE (mortal_match), SIM_DIFFICULTY (normal), SIM_BOT (smart,
///   casual or plain), SIM_SEEDS (1,2,3), SIM_MINUTES (40).
void main() {
  late GameCatalog catalog;

  setUpAll(() async => catalog = await loadBundledCatalog());

  final env = Platform.environment;
  final seeds = (env['SIM_SEEDS'] ?? '1,2,3').split(',').map(int.parse).toList();
  final difficulty = env['SIM_DIFFICULTY'] ?? 'normal';
  final stage = env['SIM_STAGE'] ?? 'mortal_match';
  final limit = double.parse(env['SIM_MINUTES'] ?? '40') * 60;
  final style = BotStyle.values.byName(env['SIM_BOT'] ?? 'smart');

  for (final seed in seeds) {
    testWithGame(
      '$stage $difficulty ${style.name} seed $seed',
      () => EvolutionBattleGame(
        setup: PrepareBattle(catalog)(stageId: stage, difficultyId: difficulty),
        loadArt: false,
        random: math.Random(seed),
      ),
      (g) async {
        final out = StringBuffer('== $stage $difficulty ${style.name} seed $seed\n')
          ..writeln('   t  Pera Eera   Pgold   Egold     Pxp  Pbase%  Ebase%  Pn  En  Pfront  Efront');
        var nextReport = 0.0;
        var eras = (g.playerState.era.order, g.enemyState.era.order);
        // Per side: where units die once both sides are in the final era
        // (200-px buckets), era ability uses, super units fielded.
        final deaths = {for (final side in BattleSide.values) side: <int, int>{}};
        final abilityUses = {for (final side in BattleSide.values) side: 0};
        final supers = {for (final side in BattleSide.values) side: 0};
        final alive = {for (final side in BattleSide.values) side: g.registry.aliveOf(side).toSet()};
        final cooldown = {for (final side in BattleSide.values) side: 0.0};

        final result = playMatch(
          g,
          PlayerBot(g, math.Random(seed * 7 + 1), style: style),
          limitSeconds: limit,
          onStep: (g) {
            final finalEra = g.playerState.era.isFinalEra && g.enemyState.era.isFinalEra;
            for (final side in BattleSide.values) {
              final now = g.registry.aliveOf(side).toSet();
              for (final born in now.difference(alive[side]!)) {
                if (born.config.isSuper) supers[side] = supers[side]! + 1;
              }
              if (finalEra) {
                for (final gone in alive[side]!.difference(now)) {
                  final bucket = gone.x ~/ 200 * 200;
                  deaths[side]![bucket] = (deaths[side]![bucket] ?? 0) + 1;
                }
              }
              alive[side] = now;
              final state = side == BattleSide.player ? g.playerState : g.enemyState;
              if (state.abilityCooldown > cooldown[side]! + 1) abilityUses[side] = abilityUses[side]! + 1;
              cooldown[side] = state.abilityCooldown;
            }
            final now = (g.playerState.era.order, g.enemyState.era.order);
            if (now != eras) {
              eras = now;
              out.writeln('   ${_mmss(g.elapsedSeconds)}  era change -> P${now.$1} E${now.$2}');
            }
            if (g.elapsedSeconds >= nextReport) {
              nextReport += 30;
              out.writeln(_row(g));
            }
          },
        );

        out.writeln(
          'END ${result.outcome?.name ?? 'timeout'} at ${_mmss(result.seconds)}; '
          'P era ${g.playerState.era.order} kills ${g.playerState.kills} losses ${g.playerState.losses}; '
          'E era ${g.enemyState.era.order}',
        );
        String turrets(BattleSide side) =>
            (side == BattleSide.player ? g.playerBase : g.enemyBase).turrets.map((t) => t?.config.id ?? '-').join(',');
        for (final side in BattleSide.values) {
          final name = side == BattleSide.player ? 'P' : 'E';
          out
            ..writeln(
              '  $name: ability uses ${abilityUses[side]}, supers ${supers[side]}, turrets ${turrets(side)}, '
              'alive ${_mix(g.registry.aliveOf(side))}',
            )
            ..writeln('  $name final-era deaths by x: ${_hist(deaths[side]!)}');
          for (final u in g.registry.aliveOf(side).take(2)) {
            out.writeln(
              '  $name front: ${u.config.id} x=${u.x.round()} hp=${u.hp}/${u.stats.maxHp} ${u.brain.state.name}',
            );
          }
        }
        // ignore: avoid_print
        print(out);
      },
      timeout: const Timeout(Duration(minutes: 10)),
    );
  }
}

String _row(EvolutionBattleGame g) {
  final p = g.registry.aliveOf(BattleSide.player);
  final e = g.registry.aliveOf(BattleSide.enemy);
  String pad(Object value, int width) => value.toString().padLeft(width);
  int percent(int hp, int max) => (100 * hp / max).round();
  return '${_mmss(g.elapsedSeconds)}  ${pad(g.playerState.era.order, 3)}  ${pad(g.enemyState.era.order, 3)}  '
      '${pad(g.playerState.wallet.gold, 6)}  ${pad(g.enemyState.wallet.gold, 6)}  ${pad(g.playerState.xp.round(), 6)}  '
      '${pad(percent(g.playerBase.currentHp, g.playerBase.maxHp), 6)}  ${pad(percent(g.enemyBase.currentHp, g.enemyBase.maxHp), 6)}  '
      '${pad(p.length, 2)}  ${pad(e.length, 2)}  '
      '${pad(p.isEmpty ? 0 : p.map((u) => u.x).reduce(math.max).round(), 6)}  '
      '${pad(e.isEmpty ? 0 : e.map((u) => u.x).reduce(math.min).round(), 6)}';
}

String _hist(Map<int, int> buckets) => (buckets.keys.toList()..sort()).map((k) => '$k:${buckets[k]}').join(' ');

String _mix(Iterable<UnitComponent> units) {
  final counts = <String, int>{};
  for (final u in units) {
    counts[u.config.id] = (counts[u.config.id] ?? 0) + 1;
  }
  return counts.entries.map((e) => '${e.key}x${e.value}').join(' ');
}

String _mmss(double seconds) {
  final s = seconds.round();
  return '${(s ~/ 60).toString().padLeft(2)}:${(s % 60).toString().padLeft(2, '0')}';
}
