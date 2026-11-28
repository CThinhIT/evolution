import 'package:flutter/foundation.dart';

import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/services/era_progression.dart';
import '../../domain/services/summon_policy.dart';
import '../systems/ability_system.dart';

/// State of one summon button: whether it can be pressed and how much of the
/// cooldown is left (0 = ready, 1 = just used).
typedef SummonSlotStatus = ({SummonBlock block, double cooldown});

/// The player's era and progress towards the next one.
typedef EraStatus = ({EraConfig era, int xp, int? needed, EvolveBlock block});

/// The era ability button; [xpCost] is the XP one use takes from the bar.
typedef AbilityStatus = ({String? name, AbilityBlock block, double cooldown, int lockedSeconds, int xpCost});

/// The few values the Flutter HUD shows, published by the game.
///
/// The game writes them every frame, but [ValueNotifier] only notifies when
/// a value actually changes, and progress values are rounded to a few steps,
/// so the HUD rebuilds a few times per second at most instead of every frame.
class BattleHudModel {
  BattleHudModel({
    required List<UnitConfig> roster,
    required int startingGold,
    required EraConfig era,
    required EraConfig enemyEra,
  }) : gold = ValueNotifier(startingGold),
       enemyEra = ValueNotifier(enemyEra),
       roster = ValueNotifier(List.unmodifiable(roster)),
       era = ValueNotifier((era: era, xp: 0, needed: era.xpToEvolve, block: EvolveBlock.notEnoughXp)),
       ability = ValueNotifier((name: null, block: AbilityBlock.noAbility, cooldown: 0, lockedSeconds: 0, xpCost: 0)) {
    _addSlots(roster);
  }

  static const int _steps = 20;

  final ValueNotifier<int> gold;

  /// Units on the summon bar; replaced when the player evolves.
  final ValueNotifier<List<UnitConfig>> roster;
  final Map<String, ValueNotifier<SummonSlotStatus>> slots = {};
  final ValueNotifier<EraStatus> era;
  final ValueNotifier<AbilityStatus> ability;

  /// The AI's current era; changes when it evolves.
  final ValueNotifier<EraConfig> enemyEra;

  /// Bumped whenever the player's base changes (floor or turret built or
  /// sold, or a new era), so the build panel knows to re-read it.
  final ValueNotifier<int> baseRevision = ValueNotifier(0);

  /// Bumped each time the player evolves, to trigger the era banner.
  final ValueNotifier<int> evolutions = ValueNotifier(0);

  void baseChanged() => baseRevision.value += 1;

  void setRoster(List<UnitConfig> units) {
    _addSlots(units);
    roster.value = List.unmodifiable(units);
  }

  void _addSlots(List<UnitConfig> units) {
    for (final unit in units) {
      slots.putIfAbsent(unit.id, () => ValueNotifier<SummonSlotStatus>((block: SummonBlock.none, cooldown: 0)));
    }
  }

  static double _stepped(double remaining, double total) {
    final fraction = total <= 0 ? 0.0 : (remaining / total).clamp(0.0, 1.0);
    return (fraction * _steps).ceilToDouble() / _steps;
  }

  void publishSlot(String unitId, SummonBlock block, double remaining, double total) {
    slots[unitId]?.value = (block: block, cooldown: _stepped(remaining, total));
  }

  void publishEra(EraConfig current, double xp, int? needed, EvolveBlock block) {
    era.value = (era: current, xp: xp.floor(), needed: needed, block: block);
  }

  void publishAbility(
    String? name,
    AbilityBlock block,
    double remaining,
    double total,
    double lockedFor, {
    double xpCost = 0,
  }) {
    ability.value = (
      name: name,
      block: block,
      cooldown: _stepped(remaining, total),
      lockedSeconds: lockedFor > 0 ? lockedFor.ceil() : 0,
      xpCost: xpCost.ceil(),
    );
  }

  void dispose() {
    gold.dispose();
    roster.dispose();
    era.dispose();
    ability.dispose();
    enemyEra.dispose();
    baseRevision.dispose();
    evolutions.dispose();
    for (final slot in slots.values) {
      slot.dispose();
    }
  }
}
