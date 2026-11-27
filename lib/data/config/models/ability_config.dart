import '../json_reader.dart';

/// meteorShower: burning rocks rain on the enemy half.
/// charge: spectral riders sweep across the field.
/// falconDive: birds dive on the enemy's frontmost units, one each.
enum AbilityKind { meteorShower, charge, falconDive }

/// An era ability: one per era, triggered by hand, long cooldown.
class AbilityConfig {
  const AbilityConfig({
    required this.id,
    required this.eraId,
    required this.name,
    required this.localName,
    required this.kind,
    required this.cooldown,
    required this.damage,
    required this.count,
    required this.duration,
    this.radius = 0,
    this.knockback = 0,
    this.speed = 0,
    this.stunSeconds = 0,
  });

  factory AbilityConfig.fromJson(JsonReader json) => AbilityConfig(
    id: json.string('id'),
    eraId: json.string('eraId'),
    name: json.string('name'),
    localName: json.string('localName'),
    kind: json.enumByName('kind', AbilityKind.values),
    cooldown: json.number('cooldown'),
    damage: json.integer('damage'),
    count: json.integer('count'),
    duration: json.number('duration'),
    radius: json.has('radius') ? json.number('radius') : 0,
    knockback: json.has('knockback') ? json.number('knockback') : 0,
    speed: json.has('speed') ? json.number('speed') : 0,
    stunSeconds: json.numberOr('stunSeconds', 0),
  );

  final String id;
  final String eraId;
  final String name;

  /// Vietnamese display name.
  final String localName;
  final AbilityKind kind;

  /// Seconds before it can be used again.
  final double cooldown;
  final int damage;

  /// Rocks for a meteor shower, riders for a charge.
  final int count;

  /// Seconds over which the [count] hits are spread.
  final double duration;

  /// Meteor splash radius, world units.
  final double radius;

  /// Charge push-back, world units.
  final double knockback;

  /// Charge rider speed, world units per second.
  final double speed;

  /// Stun applied by each hit (falcon dives).
  final double stunSeconds;
}
