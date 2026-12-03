import 'dart:math' as math;

import '../../../../data/config/models/ai_profile_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/services/summon_policy.dart';

/// What the commander can see and do. Implemented by the battle game, so
/// the commander follows exactly the same rules as the player.
abstract interface class EnemyCommandHooks {
  /// Units the enemy can summon in its current era.
  List<UnitConfig> get roster;

  SummonBlock check(UnitConfig unit);
  SummonBlock summon(UnitConfig unit);

  /// Evolves if possible; true when it did.
  bool tryEvolve();

  bool get abilityReady;
  bool useAbility();

  /// Player units within [range] world units in front of the enemy base.
  int threatsWithin(double range);

  /// Enemy units alive on the field.
  int get armySize;

  /// One base investment (turret or floor); true when it built something.
  bool tryBuild();
}

/// Rule-based enemy driven by an [AiProfileConfig]. Each decision, in order:
/// evolve when possible; use the era ability when enough player units are
/// close to its base; maybe summon the super unit, or save gold for it;
/// maybe invest in the base; otherwise summon a regular unit picked by the
/// profile's role weights.
class EnemyCommander {
  EnemyCommander({required this.profile, required this.decisionInterval, required this.random, required this.hooks})
    : _timer = decisionInterval;

  final AiProfileConfig profile;

  /// Seconds between decisions, from the difficulty config.
  final double decisionInterval;
  final math.Random random;
  final EnemyCommandHooks hooks;

  double _timer;
  final List<UnitConfig> _options = [];

  /// True while the AI holds its gold back for its super unit.
  bool get saving => _saving;
  bool _saving = false;

  void update(double dt) {
    _timer -= dt;
    if (_timer > 0) return;
    _timer += decisionInterval;
    decide();
  }

  /// One decision; public so tests can step the AI directly.
  void decide() {
    if (hooks.tryEvolve()) return;
    if (hooks.abilityReady &&
        hooks.threatsWithin(profile.threatRange) >= profile.abilityMinThreats &&
        hooks.useAbility()) {
      return;
    }

    UnitConfig? superUnit;
    for (final unit in hooks.roster) {
      if (unit.isSuper) superUnit = unit;
    }
    if (superUnit != null) {
      switch (hooks.check(superUnit)) {
        case SummonBlock.none:
          if (_saving || random.nextDouble() < profile.superChance) {
            _saving = false;
            hooks.summon(superUnit);
            return;
          }
        case SummonBlock.notEnoughGold:
          if (!_saving && random.nextDouble() < profile.superSaveChance) _saving = true;
        case _:
          // Cooling down or already on the field: nothing to save for.
          _saving = false;
      }
    } else {
      _saving = false;
    }
    if (_saving && hooks.armySize >= profile.saveMinArmy) return;

    if (!_saving && random.nextDouble() < profile.buildChance && hooks.tryBuild()) return;

    _options.clear();
    var total = 0.0;
    for (final unit in hooks.roster) {
      if (unit.isSuper || hooks.check(unit) != SummonBlock.none) continue;
      final weight = profile.weightOf(unit.role);
      if (weight <= 0) continue;
      _options.add(unit);
      total += weight;
    }
    if (_options.isEmpty) return;
    var pick = random.nextDouble() * total;
    for (final unit in _options) {
      pick -= profile.weightOf(unit.role);
      if (pick <= 0) {
        hooks.summon(unit);
        return;
      }
    }
    hooks.summon(_options.last);
  }
}
