import '../../../../data/config/models/unit_config.dart';

/// Why a summon is refused; [none] means it is allowed. [unavailable] means
/// the battle is not running (still loading, or already over).
enum SummonBlock { none, notEnoughGold, coolingDown, unitCap, armyFull, unavailable }

class SummonPolicy {
  const SummonPolicy({required this.maxUnitsPerSide});

  final int maxUnitsPerSide;

  /// Checks in order of what the player can do least about: army size, the
  /// unit's own cap, its cooldown, then gold.
  SummonBlock check({
    required UnitConfig unit,
    required int gold,
    required double cooldownRemaining,
    required int aliveOfUnit,
    required int aliveTotal,
  }) {
    if (aliveTotal >= maxUnitsPerSide) return SummonBlock.armyFull;
    final cap = unit.maxOnField;
    if (cap != null && aliveOfUnit >= cap) return SummonBlock.unitCap;
    if (cooldownRemaining > 0) return SummonBlock.coolingDown;
    if (gold < unit.summonCost) return SummonBlock.notEnoughGold;
    return SummonBlock.none;
  }
}
