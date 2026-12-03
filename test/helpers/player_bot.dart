import 'dart:math' as math;

import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_summary.dart';
import 'package:project_evolution/features/battle/domain/services/era_progression.dart';
import 'package:project_evolution/features/battle/domain/services/summon_policy.dart';
import 'package:project_evolution/features/battle/engine/game/evolution_battle_game.dart';
import 'package:project_evolution/features/battle/engine/systems/ability_system.dart';
import 'package:project_evolution/features/battle/engine/systems/base_build_system.dart';

/// How a [PlayerBot] plays, from least to most attentive.
enum BotStyle {
  /// Like the AI: the era ability only when its own base is threatened, the
  /// super unit only when the gold happens to be there, any affordable unit.
  plain,

  /// Like a typical player: fires the era ability as soon as it is ready
  /// and three or more enemies are on the field; otherwise like [plain].
  casual,

  /// Like an attentive player: fires the ability like [casual], saves gold
  /// for the super unit while keeping a few units out, and keeps a sensible
  /// line (tanks in front, plenty of ranged units behind).
  smart,
}

/// Plays the player's side of a match, for balance checks. Every style
/// evolves as soon as it can, keeps summoning units and sometimes builds
/// turrets; see [BotStyle] for the differences.
class PlayerBot {
  PlayerBot(this.g, this.random, {this.style = BotStyle.smart, this.interval = 1.5});

  final EvolutionBattleGame g;
  final math.Random random;
  final BotStyle style;
  bool get smart => style == BotStyle.smart;

  /// Seconds between two decisions, like a player's reaction time.
  final double interval;
  double _timer = 0;
  bool _saving = false;

  static const _mix = {
    UnitRole.tank: 0.2,
    UnitRole.ranged: 0.35,
    UnitRole.support: 0.1,
    UnitRole.striker: 0.15,
    UnitRole.melee: 0.2,
  };

  SummonBlock _check(UnitConfig unit) => SummonPolicy(maxUnitsPerSide: g.setup.rules.maxUnitsPerSide).check(
    unit: unit,
    gold: g.playerState.wallet.gold,
    cooldownRemaining: g.playerState.cooldownOf(unit.id),
    aliveOfUnit: g.registry.countOf(BattleSide.player, unit.id),
    aliveTotal: g.registry.count(BattleSide.player),
  );

  void update(double dt) {
    _timer -= dt;
    if (_timer > 0) return;
    _timer += interval;
    if (g.evolve(BattleSide.player) == EvolveBlock.none) return;
    final targets = style == BotStyle.plain
        ? g.threatsNear(BattleSide.player, 900)
        : g.registry.count(BattleSide.enemy);
    if (g.abilities.check(g.playerState, g.elapsedSeconds) == AbilityBlock.none &&
        targets >= 3 &&
        g.useAbility(BattleSide.player) == AbilityBlock.none) {
      return;
    }
    final roster = g.playerState.roster;
    final superUnit = roster.where((u) => u.isSuper).firstOrNull;
    if (superUnit != null) {
      final block = _check(superUnit);
      if (block == SummonBlock.none && (_saving || random.nextDouble() < 0.3)) {
        _saving = false;
        g.summon(BattleSide.player, superUnit);
        return;
      }
      if (block == SummonBlock.notEnoughGold) {
        if (smart && random.nextDouble() < 0.2) _saving = true;
      } else if (block != SummonBlock.none) {
        _saving = false;
      }
    }
    if (_saving && g.registry.count(BattleSide.player) >= 5) return;
    if (!_saving && random.nextDouble() < 0.2 && _build()) return;
    if (smart && _summonForTheLine(roster)) return;
    final options = [
      for (final unit in roster)
        if (!unit.isSuper && _check(unit) == SummonBlock.none) unit,
    ];
    if (options.isEmpty) return;
    g.summon(BattleSide.player, options[random.nextInt(options.length)]);
  }

  /// Summons the role the line lacks most, or waits for the gold when the
  /// army is big enough to hold meanwhile. False when it did neither.
  bool _summonForTheLine(List<UnitConfig> roster) {
    final army = g.registry.aliveOf(BattleSide.player);
    UnitConfig? want;
    var need = double.negativeInfinity;
    for (final unit in roster) {
      if (unit.isSuper) continue;
      final have = army.where((u) => u.config.role == unit.role).length;
      final deficit = (_mix[unit.role] ?? 0) * (army.length + 1) - have + random.nextDouble() * 0.01;
      if (deficit > need) {
        need = deficit;
        want = unit;
      }
    }
    if (want == null) return false;
    final block = _check(want);
    if (block == SummonBlock.none) {
      g.summon(BattleSide.player, want);
      return true;
    }
    return block == SummonBlock.notEnoughGold && army.length >= 4;
  }

  bool _build() {
    for (var level = 0; level < g.baseLevels; level++) {
      if (g.turretAt(level) != null) continue;
      final options = [
        for (final turret in g.turretOptions)
          if (g.playerState.wallet.gold >= turret.cost) turret,
      ];
      if (options.isEmpty) return false;
      return g.buildTurret(level, options[random.nextInt(options.length)]) == BuildBlock.none;
    }
    return g.buildFloor() == BuildBlock.none;
  }
}

/// How a bot match went: the outcome (null when time ran out), how long it
/// took, and when the player entered each era (order -> seconds).
typedef MatchResult = ({BattleOutcome? outcome, double seconds, Map<int, double> playerEraAt});

/// Runs [g] with [bot] on the player's side until a base falls or
/// [limitSeconds] of game time pass. [onStep] sees the game after every step.
MatchResult playMatch(
  EvolutionBattleGame g,
  PlayerBot bot, {
  required double limitSeconds,
  double step = 1 / 20,
  void Function(EvolutionBattleGame g)? onStep,
}) {
  final eraAt = {g.playerState.era.order: 0.0};
  while (!g.isOver && g.elapsedSeconds < limitSeconds) {
    bot.update(step);
    g.update(step);
    eraAt.putIfAbsent(g.playerState.era.order, () => g.elapsedSeconds);
    onStep?.call(g);
  }
  return (outcome: g.summary?.outcome, seconds: g.elapsedSeconds, playerEraAt: eraAt);
}
