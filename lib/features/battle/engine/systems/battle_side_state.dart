import 'dart:math' as math;

import '../../../../data/config/models/ability_config.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/battle_wallet.dart';
import '../../domain/entities/era_content.dart';

/// Everything one side owns during a match besides its units and base:
/// era, gold, XP, cooldowns and counters for the result screen.
class BattleSideState {
  BattleSideState({
    required this.side,
    required EraContent content,
    required int startingGold,
    required this.incomeMultiplier,
    this.xpMultiplier = 1,
  }) : _content = content,
       wallet = BattleWallet(startingGold);

  final BattleSide side;

  /// 1 for the player; the difficulty's AI income multiplier for the enemy.
  final double incomeMultiplier;

  /// Scales the XP needed to evolve; below 1 the side evolves sooner.
  final double xpMultiplier;
  final BattleWallet wallet;
  final Map<String, double> _cooldowns = {};

  EraContent _content;

  /// XP towards the next era.
  double xp = 0;

  /// Seconds until the era ability can be used again.
  double abilityCooldown = 0;

  int unitsSummoned = 0;
  int kills = 0;
  int losses = 0;

  EraContent get content => _content;
  EraConfig get era => _content.era;
  List<UnitConfig> get roster => _content.roster;
  List<TurretConfig> get turrets => _content.turrets;
  AbilityConfig? get ability => _content.ability;

  /// XP one use of the era ability costs this side: the ability's cost,
  /// scaled like this side's evolve threshold.
  double get abilityXpCost => (ability?.xpCost ?? 0) * xpMultiplier;

  /// Moves to the next era. Summon cooldowns and the ability cooldown carry
  /// over, as in the design.
  void enterEra(EraContent next) => _content = next;

  double cooldownOf(String unitId) => _cooldowns[unitId] ?? 0;

  void startCooldown(UnitConfig unit) {
    if (unit.summonCooldown > 0) _cooldowns[unit.id] = unit.summonCooldown;
  }

  void tickCooldowns(double dt) {
    _cooldowns.updateAll((_, remaining) => math.max(0, remaining - dt));
    if (abilityCooldown > 0) abilityCooldown = math.max(0, abilityCooldown - dt);
  }
}
