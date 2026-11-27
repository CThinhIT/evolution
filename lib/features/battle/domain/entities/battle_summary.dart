enum BattleOutcome { victory, defeat }

/// What the result screen shows once a base falls.
class BattleSummary {
  const BattleSummary({
    required this.outcome,
    required this.duration,
    required this.unitsSummoned,
    required this.enemiesDefeated,
    required this.unitsLost,
    required this.eraReached,
  });

  final BattleOutcome outcome;
  final Duration duration;
  final int unitsSummoned;
  final int enemiesDefeated;
  final int unitsLost;

  /// Name of the era the player ended in, e.g. "Thời 02 · Cổ Đại".
  final String eraReached;
}
