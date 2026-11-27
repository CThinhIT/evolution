import '../json_reader.dart';
import 'projectile_style.dart';

/// single: one target. splash: everyone near the impact. pierce: the target
/// and the enemies right behind it. beam: continuous damage that heats up.
enum TurretMode { single, splash, pierce, beam }

class TurretConfig {
  const TurretConfig({
    required this.id,
    required this.eraId,
    required this.name,
    required this.localName,
    required this.cost,
    required this.damage,
    required this.fireInterval,
    required this.range,
    required this.windup,
    required this.mode,
    required this.projectile,
    required this.animationSet,
    this.splashRadius = 0,
    this.pierceCount = 1,
    this.rampPerSecond = 0,
    this.rampMax = 0,
  });

  factory TurretConfig.fromJson(JsonReader json) => TurretConfig(
    id: json.string('id'),
    eraId: json.string('eraId'),
    name: json.string('name'),
    localName: json.string('localName'),
    cost: json.integer('cost'),
    damage: json.integer('damage'),
    fireInterval: json.number('fireInterval'),
    range: json.number('range'),
    windup: json.number('windup'),
    mode: json.enumByName('mode', TurretMode.values),
    projectile: json.enumByName('projectile', ProjectileStyle.values),
    animationSet: json.string('animationSet'),
    splashRadius: json.has('splashRadius') ? json.number('splashRadius') : 0,
    pierceCount: json.has('pierceCount') ? json.integer('pierceCount') : 1,
    rampPerSecond: json.has('rampPerSecond') ? json.number('rampPerSecond') : 0,
    rampMax: json.has('rampMax') ? json.number('rampMax') : 0,
  );

  final String id;
  final String eraId;
  final String name;

  /// Vietnamese display name.
  final String localName;
  final int cost;

  /// Damage per shot; for [TurretMode.beam], damage per second.
  final int damage;

  /// Seconds between shots; for beams, seconds between damage ticks.
  final double fireInterval;

  /// World units in front of the turret.
  final double range;

  /// Seconds from trigger to release, matching the fire animation's impact.
  final double windup;
  final TurretMode mode;
  final ProjectileStyle projectile;
  final String animationSet;
  final double splashRadius;
  final int pierceCount;

  /// Beam heat-up per second on the same target, and its cap (0.6 = +60%).
  final double rampPerSecond;
  final double rampMax;
}
