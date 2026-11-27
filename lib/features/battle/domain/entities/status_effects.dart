import 'dart:math' as math;

/// Timed effects on one unit (stun, burn, damage buff, guard, haste,
/// shield) and the passive defences its skills give. Pure Dart: the skill
/// system drives the timers, and the unit asks [mitigate] how much of each
/// hit gets through.
class StatusEffects {
  StatusEffects({this.ccImmune = false, this.rangedReduction = 0, this.blockInterval});

  /// Burn damage is dealt in chunks this many seconds apart, not every frame.
  static const double burnTickSeconds = 0.5;

  /// Ignores stuns and knockbacks.
  final bool ccImmune;

  /// Share of projectile damage removed.
  final double rangedReduction;

  /// Seconds between two blocked projectiles; null when the unit cannot block.
  final double? blockInterval;

  double _stun = 0;
  double _burnDps = 0;
  double _burnTime = 0;
  double _burnClock = 0;
  double _burnPool = 0;
  double _damageBonus = 0;
  double _damageBonusTime = 0;
  double _guard = 0;
  double _guardTime = 0;
  double _haste = 0;
  double _hasteTime = 0;
  double _blockTimer = 0;

  /// HP of damage the next hits lose before reaching the unit.
  int shield = 0;

  /// Defense added by a formation skill, recomputed every frame.
  int formationDefense = 0;

  bool get stunned => _stun > 0;
  bool get burning => _burnTime > 0;
  bool get guarded => _guardTime > 0;
  bool get empowered => _damageBonusTime > 0;
  bool get hasted => _hasteTime > 0;
  bool get blockReady => blockInterval != null && _blockTimer <= 0;

  double get damageMultiplier => empowered ? 1 + _damageBonus : 1;
  double get speedMultiplier => hasted ? 1 + _haste : 1;

  /// Returns false when the unit is immune.
  bool stun(double seconds) {
    if (ccImmune || seconds <= 0) return false;
    _stun = math.max(_stun, seconds);
    return true;
  }

  /// A new burn refreshes the old one; the stronger damage rate wins.
  void burn(double dps, double seconds) {
    if (dps <= 0 || seconds <= 0) return;
    _burnDps = burning ? math.max(_burnDps, dps) : dps;
    _burnTime = math.max(_burnTime, seconds);
  }

  void boostDamage(double bonus, double seconds) {
    _damageBonus = empowered ? math.max(_damageBonus, bonus) : bonus;
    _damageBonusTime = math.max(_damageBonusTime, seconds);
  }

  void guard(double reduction, double seconds) {
    _guard = guarded ? math.max(_guard, reduction) : reduction;
    _guardTime = math.max(_guardTime, seconds);
  }

  void hasten(double bonus, double seconds) {
    _haste = hasted ? math.max(_haste, bonus) : bonus;
    _hasteTime = math.max(_hasteTime, seconds);
  }

  /// Shields do not stack: the larger one stays.
  void addShield(int amount) => shield = math.max(shield, amount);

  /// Removes stuns and burns; returns whether there was anything to remove.
  bool cleanse() {
    final had = stunned || burning;
    _stun = 0;
    _burnTime = 0;
    _burnDps = 0;
    _burnClock = 0;
    _burnPool = 0;
    return had;
  }

  /// Advances every timer by [dt] and returns the burn damage due now
  /// (true damage: defense does not apply).
  int tick(double dt) {
    _stun = math.max(0, _stun - dt);
    _damageBonusTime = math.max(0, _damageBonusTime - dt);
    _guardTime = math.max(0, _guardTime - dt);
    _hasteTime = math.max(0, _hasteTime - dt);
    _blockTimer = math.max(0, _blockTimer - dt);
    if (!burning) return 0;
    final active = math.min(dt, _burnTime);
    _burnTime -= active;
    _burnClock += active;
    _burnPool += _burnDps * active;
    if (_burnClock < burnTickSeconds && burning) return 0;
    _burnClock = 0;
    // Whole points now, the fraction carries over; the last chunk rounds.
    final damage = burning ? _burnPool.floor() : _burnPool.round();
    _burnPool -= damage;
    if (!burning) {
      _burnDps = 0;
      _burnPool = 0;
    }
    return damage;
  }

  /// How much of a hit of [amount] (already reduced by defense) reaches the
  /// unit's HP. A ready block stops a projectile outright; otherwise ranged
  /// reduction and guard cut it (never below 1), then the shield soaks what
  /// it can. Returns -1 when the hit was blocked, so the unit can show it.
  int mitigate(int amount, {required bool ranged}) {
    if (amount <= 0) return 0;
    if (ranged && blockReady) {
      _blockTimer = blockInterval!;
      return -1;
    }
    var value = amount.toDouble();
    if (ranged) value *= 1 - rangedReduction;
    if (guarded) value *= 1 - _guard;
    var result = math.max(1, value.round());
    if (shield > 0) {
      final absorbed = math.min(shield, result);
      shield -= absorbed;
      result -= absorbed;
    }
    return result;
  }
}
