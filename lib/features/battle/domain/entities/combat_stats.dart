/// Final stats of one unit in one match, after difficulty and (later)
/// upgrades are applied. Engine code reads only these, never raw config.
class CombatStats {
  const CombatStats({
    required this.maxHp,
    required this.damage,
    required this.defense,
    required this.defenseScaling,
    required this.moveSpeed,
    required this.attackInterval,
    required this.attackRange,
    required this.attackWindup,
  });

  final int maxHp;
  final int damage;
  final int defense;

  /// K for this unit in the defense formula: its era's `defenseScaling`.
  final double defenseScaling;

  /// World pixels per second.
  final double moveSpeed;

  /// Seconds between two attacks.
  final double attackInterval;

  /// World pixels between this unit's front edge and the target's front edge.
  final double attackRange;

  /// Seconds from starting an attack until the hit lands or the shot leaves.
  final double attackWindup;
}
