import 'dart:math' as math;

/// Timed effects on one unit (stun, burn, damage buff, guard, haste,
/// shield, suppression, smoke cover) and the passive defences its skills
/// give. Pure Dart: the skill
/// system drives the timers, and the unit asks [mitigate] how much of each
/// hit gets through.
class StatusEffects {
  StatusEffects({
    this.ccImmune = false,
    this.rangedReduction = 0,
    this.blockInterval,
    this.plating = 0,
    this.airborne = false,
    this.meleeReduction = 0,
  });

  /// Burn damage is dealt in chunks this many seconds apart, not every frame.
  static const double burnTickSeconds = 0.5;

  /// Ignores stuns and knockbacks.
  final bool ccImmune;

  /// Share of projectile damage removed.
  final double rangedReduction;

  /// Seconds between two blocked projectiles; null when the unit cannot block.
  final double? blockInterval;

  /// Flat damage every hit loses (riveted armour), after defense.
  final int plating;

  /// Hovers above the fight: knockbacks miss it and mines ignore it.
  final bool airborne;

  /// Share of damage removed from every hit that is not a shot (blows,
  /// steam, flames), for units out of easy reach.
  final double meleeReduction;

  /// Suppression never slows attacks below this share of normal.
  static const double minAttackSpeed = 0.2;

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
  double _rally = 0;
  double _rallyTime = 0;
  double _blockTimer = 0;
  double _regen = 0;
  double _regenTime = 0;
  double _regenPool = 0;
  double _suppress = 0;
  double _suppressTime = 0;
  double _cover = 0;
  double _coverTime = 0;
  double _expose = 0;
  double _exposeTime = 0;
  double _jamTime = 0;
  double _drain = 0;
  double _drainTime = 0;
  double _down = 0;
  double _sinceHit = double.infinity;

  /// Attack speed bonus from a frenzy skill, set every frame while HP is low.
  double frenzyBonus = 0;

  /// HP of damage the next hits lose before reaching the unit.
  int shield = 0;

  /// Defense added by a formation skill, recomputed every frame.
  int formationDefense = 0;

  /// Stunned by a skill, or lying in pieces while it reassembles.
  bool get stunned => _stun > 0 || _down > 0;

  /// Fallen apart and pulling itself back together (see [collapse]).
  bool get collapsed => _down > 0;
  bool get burning => _burnTime > 0;
  bool get guarded => _guardTime > 0;
  bool get empowered => _damageBonusTime > 0;
  bool get hasted => _hasteTime > 0;
  bool get rallied => _rallyTime > 0;
  bool get regenerating => _regenTime > 0;
  bool get suppressed => _suppressTime > 0;
  bool get covered => _coverTime > 0;

  /// Target-locked: every hit lands harder.
  bool get exposed => _exposeTime > 0;

  /// Hit by an EMP: the unit's skills stop working.
  bool get jammed => _jamTime > 0;

  /// Soul drain from a pulse: its blows heal it for a while.
  bool get draining => _drainTime > 0;

  /// Share of the damage the unit's blows deal that heals it, from a pulse.
  double get drainShare => draining ? _drain : 0;

  /// Seconds since the unit last took a hit (infinite before the first).
  double get sinceHit => _sinceHit;
  bool get blockReady => blockInterval != null && _blockTimer <= 0;

  double get damageMultiplier => empowered ? 1 + _damageBonus : 1;
  double get speedMultiplier => hasted ? 1 + _haste : 1;

  /// Attacks per second relative to normal: rally and frenzy add up,
  /// suppression takes away, never below [minAttackSpeed].
  double get attackSpeedMultiplier =>
      math.max(minAttackSpeed, 1 + (rallied ? _rally : 0) + frenzyBonus - (suppressed ? _suppress : 0));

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

  /// Faster attacks for a while (war drums); the larger bonus stays.
  void rally(double bonus, double seconds) {
    _rally = rallied ? math.max(_rally, bonus) : bonus;
    _rallyTime = math.max(_rallyTime, seconds);
  }

  /// Pinned down by suppressive fire: attacks [share] slower for a while.
  /// Hits do not stack; the larger share stays and the timer refreshes.
  void suppress(double share, double seconds) {
    if (share <= 0 || seconds <= 0) return;
    _suppress = suppressed ? math.max(_suppress, share) : share;
    _suppressTime = math.max(_suppressTime, seconds);
  }

  /// A target lock: every hit takes [share] more for a while; the larger
  /// share stays and the timer refreshes.
  void expose(double share, double seconds) {
    if (share <= 0 || seconds <= 0) return;
    _expose = exposed ? math.max(_expose, share) : share;
    _exposeTime = math.max(_exposeTime, seconds);
  }

  /// An EMP: skills stop for [seconds]. Returns false when the unit is
  /// immune to crowd control.
  bool jam(double seconds) {
    if (ccImmune || seconds <= 0) return false;
    _jamTime = math.max(_jamTime, seconds);
    return true;
  }

  /// Soul drain for a while: blows heal by [share] of the damage they deal;
  /// the larger share stays and the timer refreshes.
  void drain(double share, double seconds) {
    if (share <= 0 || seconds <= 0) return;
    _drain = draining ? math.max(_drain, share) : share;
    _drainTime = math.max(_drainTime, seconds);
  }

  /// The unit fell apart and lies still for [seconds] before it gets up
  /// again. Unlike a stun, crowd-control immunity does not stop it.
  void collapse(double seconds) {
    if (seconds > 0) _down = math.max(_down, seconds);
  }

  /// Inside a smoke screen: shots lose [share] of their damage for a while.
  void cover(double share, double seconds) {
    if (share <= 0 || seconds <= 0) return;
    _cover = covered ? math.max(_cover, share) : share;
    _coverTime = math.max(_coverTime, seconds);
  }

  /// Heals [perSecond] HP every second for a while; the stronger rate stays.
  void regen(double perSecond, double seconds) {
    if (perSecond <= 0 || seconds <= 0) return;
    _regen = regenerating ? math.max(_regen, perSecond) : perSecond;
    _regenTime = math.max(_regenTime, seconds);
  }

  /// Whole HP of regeneration due since the last call; the fraction waits.
  int takeHealing() {
    final whole = _regenPool.floor();
    _regenPool -= whole;
    if (!regenerating && _regenPool < 1) _regenPool = 0;
    return whole;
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
    _rallyTime = math.max(0, _rallyTime - dt);
    _blockTimer = math.max(0, _blockTimer - dt);
    _suppressTime = math.max(0, _suppressTime - dt);
    _coverTime = math.max(0, _coverTime - dt);
    _exposeTime = math.max(0, _exposeTime - dt);
    _jamTime = math.max(0, _jamTime - dt);
    _drainTime = math.max(0, _drainTime - dt);
    _down = math.max(0, _down - dt);
    _sinceHit += dt;
    if (regenerating) {
      final healing = math.min(dt, _regenTime);
      _regenTime -= healing;
      _regenPool += _regen * healing;
    }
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
  /// unit's HP. A ready block stops a projectile outright; otherwise a
  /// target lock adds its share, ranged reduction and smoke cover cut shots,
  /// the airborne reduction cuts everything else, guard cuts both, plating
  /// takes its flat share (never below 1), then the shield soaks what it
  /// can. Returns -1 when the hit was blocked, so the unit can show it.
  int mitigate(int amount, {required bool ranged}) {
    if (amount <= 0) return 0;
    _sinceHit = 0;
    if (ranged && blockReady) {
      _blockTimer = blockInterval!;
      return -1;
    }
    var value = amount.toDouble();
    if (exposed) value *= 1 + _expose;
    if (ranged) {
      value *= 1 - rangedReduction;
      if (covered) value *= 1 - _cover;
    } else {
      value *= 1 - meleeReduction;
    }
    if (guarded) value *= 1 - _guard;
    var result = math.max(1, value.round() - plating);
    if (shield > 0) {
      final absorbed = math.min(shield, result);
      shield -= absorbed;
      result -= absorbed;
    }
    return result;
  }
}
