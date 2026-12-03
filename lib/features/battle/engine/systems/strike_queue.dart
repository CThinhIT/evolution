import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/unit_skills.dart';
import '../../domain/services/damage_calculator.dart';
import '../entities/combat_target.dart';
import '../entities/unit_component.dart';
import 'unit_registry.dart';

/// One attack between trigger and impact. Pooled and reused.
class Strike {
  late BattleSide side;
  late CombatTarget target;
  late ShotOrigin origin;
  late int damage;
  ProjectileStyle? projectile;
  TurretMode mode = TurretMode.single;
  double splashRadius = 0;
  int pierceCount = 1;

  // Skill effects applied to every unit the strike hits.
  double stunSeconds = 0;
  double burnDps = 0;
  double burnSeconds = 0;
  double knockback = 0;
  UnitSizeClass? knockbackMaxSize;
  double suppress = 0;
  double suppressSeconds = 0;
  double expose = 0;
  double exposeSeconds = 0;
  double jamSeconds = 0;

  /// Share of the HP taken that heals the attacker.
  double lifesteal = 0;

  /// The hit ignores defense (armor-piercing blows).
  bool trueDamage = false;

  double releaseIn = 0;
  double impactIn = 0;
  bool released = false;
  double impactX = 0;
  double impactY = 0;

  /// Shots with a projectile count as ranged hits.
  bool get ranged => projectile != null;

  bool get hasEffects =>
      stunSeconds > 0 || burnDps > 0 || knockback > 0 || suppress > 0 || expose > 0 || jamSeconds > 0;

  /// The unit that made the attack, if a unit made it.
  UnitComponent? get attacker => switch (origin) {
    final UnitComponent unit => unit,
    _ => null,
  };
}

/// Spawns the projectile visual when a ranged strike is released and returns
/// its flight time in seconds.
typedef ReleaseCallback = double Function(Strike strike);
typedef ImpactCallback = void Function(Strike strike);
typedef KillCallback = void Function(UnitComponent victim, BattleSide killerSide, UnitComponent? killer);

/// A strike hit a unit and took [taken] HP (0 when blocked or soaked).
typedef UnitHitCallback = void Function(Strike strike, UnitComponent victim, int taken);

/// Every hit that actually removed HP, e.g. to award XP for base damage.
typedef DamageCallback = void Function(BattleSide attackerSide, CombatTarget target, int dealt);

/// Times every attack: a windup (the swing or draw), an optional flight, then
/// the impact where damage is applied. A strike whose attacker dies before
/// release is cancelled; one whose target dies first is wasted. Area modes
/// (splash, pierce) look up victims at impact time.
class StrikeQueue {
  StrikeQueue({
    required UnitRegistry registry,
    required DamageCalculator damage,
    required this.onRelease,
    required this.onImpact,
    required this.onKill,
    this.onDamage,
    this.onUnitHit,
  }) : _registry = registry,
       _damage = damage;

  /// Units hit by a pierce shot must stand within this distance of the
  /// previous victim.
  static const double pierceReach = 140;

  final UnitRegistry _registry;
  final DamageCalculator _damage;
  final ReleaseCallback onRelease;
  final ImpactCallback onImpact;
  final KillCallback onKill;
  final DamageCallback? onDamage;
  final UnitHitCallback? onUnitHit;

  final List<Strike> _active = [];
  final List<Strike> _pool = [];

  int get pending => _active.length;

  void schedule({
    required BattleSide side,
    required ShotOrigin origin,
    required CombatTarget target,
    required int damage,
    required double windup,
    ProjectileStyle? projectile,
    TurretMode mode = TurretMode.single,
    double splashRadius = 0,
    int pierceCount = 1,
    StrikeBonus? bonus,
  }) {
    final strike = _pool.isEmpty ? Strike() : _pool.removeLast();
    strike
      ..side = side
      ..origin = origin
      ..target = target
      ..damage = damage
      ..projectile = projectile
      ..mode = mode
      ..splashRadius = splashRadius
      ..pierceCount = pierceCount
      ..stunSeconds = bonus?.stunSeconds ?? 0
      ..burnDps = bonus?.burnDps ?? 0
      ..burnSeconds = bonus?.burnSeconds ?? 0
      ..knockback = bonus?.knockback ?? 0
      ..knockbackMaxSize = bonus?.knockbackMaxSize
      ..suppress = bonus?.suppress ?? 0
      ..suppressSeconds = bonus?.suppressSeconds ?? 0
      ..expose = bonus?.expose ?? 0
      ..exposeSeconds = bonus?.exposeSeconds ?? 0
      ..jamSeconds = bonus?.jamSeconds ?? 0
      ..lifesteal = bonus?.lifesteal ?? 0
      ..trueDamage = bonus?.armorPierce ?? false
      ..releaseIn = windup
      ..impactIn = 0
      ..released = false;
    _active.add(strike);
  }

  /// Applies damage right away, for continuous effects such as beams,
  /// charges and burns. [trueDamage] skips defense. Returns the HP actually
  /// removed.
  int hitNow(
    BattleSide side,
    CombatTarget target,
    int damage, {
    bool ranged = false,
    bool trueDamage = false,
    UnitComponent? by,
  }) => _hit(side, target, damage, ranged: ranged, trueDamage: trueDamage, by: by);

  void update(double dt) {
    for (var i = _active.length - 1; i >= 0; i--) {
      final strike = _active[i];
      if (!strike.released) {
        strike.releaseIn -= dt;
        if (strike.releaseIn > 0) continue;
        if (!strike.origin.isAlive || !strike.target.isAlive) {
          _recycle(i);
          continue;
        }
        strike
          ..released = true
          ..impactX = strike.target.frontX
          ..impactY = strike.target.aimY
          ..impactIn = strike.projectile == null ? 0 : onRelease(strike);
      }
      strike.impactIn -= dt;
      if (strike.impactIn > 0) continue;
      _impact(strike);
      _recycle(i);
    }
  }

  void _recycle(int index) {
    final strike = _active.removeAt(index);
    _pool.add(strike);
  }

  void _impact(Strike strike) {
    switch (strike.mode) {
      case TurretMode.splash || TurretMode.salvo:
        // A splash aimed at a base (a stomp with no unit left) still hits it.
        final aimed = strike.target;
        if (aimed is! UnitComponent && aimed.isAlive) {
          _hit(strike.side, aimed, strike.damage, ranged: strike.ranged, by: strike.attacker);
        }
        final victims = _registry.aliveOf(strike.side.opponent);
        // Walk backwards: a kill removes that unit from this very list.
        for (var i = victims.length - 1; i >= 0; i--) {
          final unit = victims[i];
          if ((unit.x - strike.impactX).abs() <= strike.splashRadius + unit.halfBody) {
            _strikeUnit(strike, unit);
          }
        }
      case TurretMode.pierce:
        final first = strike.target;
        if (!first.isAlive) break;
        if (first is! UnitComponent) {
          _hit(strike.side, first, strike.damage, ranged: strike.ranged, by: strike.attacker);
          break;
        }
        final victims = _registry.aliveOf(strike.side.opponent);
        final start = victims.indexOf(first);
        final hits = <UnitComponent>[];
        var lastX = strike.impactX;
        for (var i = start < 0 ? 0 : start; i < victims.length && hits.length < strike.pierceCount; i++) {
          if ((victims[i].x - lastX).abs() > pierceReach && hits.isNotEmpty) break;
          hits.add(victims[i]);
          lastX = victims[i].x;
        }
        for (final unit in hits) {
          _strikeUnit(strike, unit);
        }
      case TurretMode.single:
      case TurretMode.beam:
      case TurretMode.chain:
        final target = strike.target;
        if (!target.isAlive) break;
        if (target is UnitComponent) {
          _strikeUnit(strike, target);
        } else {
          _hit(strike.side, target, strike.damage, ranged: strike.ranged, by: strike.attacker);
        }
    }
    onImpact(strike);
  }

  void _strikeUnit(Strike strike, UnitComponent unit) {
    final taken = _hit(
      strike.side,
      unit,
      strike.damage,
      ranged: strike.ranged,
      trueDamage: strike.trueDamage,
      by: strike.attacker,
    );
    onUnitHit?.call(strike, unit, taken);
  }

  int _hit(
    BattleSide side,
    CombatTarget target,
    int damage, {
    bool ranged = false,
    bool trueDamage = false,
    UnitComponent? by,
  }) {
    final dealt = trueDamage
        ? damage
        : _damage.compute(attack: damage, defense: target.defense, defenseScaling: target.defenseScaling);
    final wasAlive = target.isAlive;
    final taken = target.receiveDamage(dealt, ranged: ranged);
    if (taken > 0) onDamage?.call(side, target, taken);
    if (wasAlive && !target.isAlive && target is UnitComponent) {
      _registry.remove(target);
      onKill(target, side, by);
    }
    return taken;
  }
}
