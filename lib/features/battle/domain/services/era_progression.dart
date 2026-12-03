import '../../../../data/config/models/era_config.dart';

/// Why a side cannot evolve right now; [none] means it can. [aiLeadCapped]
/// only applies to the AI: it is already as many eras ahead of the player as
/// the difficulty allows.
enum EvolveBlock { none, notEnoughXp, finalEra, nextNotDesigned, aiLeadCapped, unavailable }

/// Rules for moving up the era chain. XP is spent on evolving: the
/// threshold of the current era (`xpToEvolve`) is deducted, the rest
/// carries over. The AI's threshold is scaled by its difficulty.
class EraProgression {
  const EraProgression();

  int? xpNeeded(EraConfig current, {double multiplier = 1}) {
    final base = current.xpToEvolve;
    return base == null ? null : (base * multiplier).round();
  }

  EvolveBlock check({
    required EraConfig current,
    required EraConfig? next,
    required bool nextDesigned,
    required double xp,
    double multiplier = 1,
  }) {
    final needed = xpNeeded(current, multiplier: multiplier);
    if (needed == null || next == null) return EvolveBlock.finalEra;
    if (!nextDesigned) return EvolveBlock.nextNotDesigned;
    if (xp < needed) return EvolveBlock.notEnoughXp;
    return EvolveBlock.none;
  }

  /// Keeps the same share of HP when the maximum changes: a base at 60%
  /// stays at 60% of its bigger new maximum. A standing base keeps at least 1.
  int scaleHp({required int hp, required int oldMax, required int newMax}) {
    if (hp <= 0 || oldMax <= 0) return hp;
    return (hp * newMax / oldMax).round().clamp(1, newMax);
  }
}
