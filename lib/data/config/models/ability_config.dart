import '../json_reader.dart';
import 'projectile_style.dart';

/// meteorShower: burning rocks rain on the enemy half.
/// charge: spectral riders sweep across the field.
/// falconDive: birds dive on the enemy's frontmost units, one each.
/// broadside: cannonballs land in a line from the enemy front backwards.
/// minefield: mines laid in a line from the enemy front backwards blow up
/// when an enemy unit steps on them.
/// airdrop: a transport plane drops real units of [AbilityConfig.unitId] by
/// parachute just behind the caster's front line.
/// orbitalBeam: a beam from the sky lands on the enemy front and sweeps
/// back towards the enemy base, burning every enemy unit under it.
/// eruption: columns of lava burst in a line from the enemy front backwards.
/// tide: waves of ghost water roll from the caster's base across the field,
/// hitting, pushing back and stunning every enemy unit they wash over.
/// singularity: an orbital beam drawn as a black hole drifting back over
/// the enemy line.
enum AbilityKind {
  meteorShower,
  charge,
  falconDive,
  broadside,
  minefield,
  airdrop,
  orbitalBeam,
  eruption,
  tide,
  singularity,
}

/// An era ability: one per era, triggered by hand, long cooldown. Each use
/// costs [xpCost] of the XP saved up towards the next era.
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
    this.xpCost = 0,
    this.radius = 0,
    this.knockback = 0,
    this.speed = 0,
    this.stunSeconds = 0,
    this.burnDps = 0,
    this.burnSeconds = 0,
    this.length = 0,
    this.unitId,
    this.projectile,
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
    xpCost: json.integerOr('xpCost', 0),
    radius: json.has('radius') ? json.number('radius') : 0,
    knockback: json.has('knockback') ? json.number('knockback') : 0,
    speed: json.has('speed') ? json.number('speed') : 0,
    stunSeconds: json.numberOr('stunSeconds', 0),
    burnDps: json.numberOr('burnDps', 0),
    burnSeconds: json.numberOr('burnSeconds', 0),
    length: json.numberOr('length', 0),
    unitId: json.optionalString('unitId'),
    projectile: json.has('projectile') ? json.enumByName('projectile', ProjectileStyle.values) : null,
  );

  final String id;
  final String eraId;
  final String name;

  /// Vietnamese display name.
  final String localName;
  final AbilityKind kind;

  /// Seconds before it can be used again.
  final double cooldown;

  /// Damage per hit; for an orbital beam, damage per second.
  final int damage;

  /// Rocks for a meteor shower, riders for a charge, units for an airdrop.
  final int count;

  /// Seconds over which the [count] hits are spread; for a minefield, how
  /// long the mines wait before they fizzle out; for an orbital beam, how
  /// long its sweep takes.
  final double duration;

  /// XP spent on each use, taken from the XP towards the next era. The AI
  /// pays it scaled by the difficulty's XP multiplier, like its evolve
  /// threshold.
  final int xpCost;

  /// Meteor splash radius, world units.
  final double radius;

  /// Charge push-back, world units.
  final double knockback;

  /// How the ability's shots look, instead of its kind's own: a falcon dive's
  /// birds, a broadside's cannonballs, or (with [ProjectileStyle.chain]) a
  /// minefield's mines drawn as chain snares.
  final ProjectileStyle? projectile;

  /// Charge rider, tide wave or transport plane speed, world units per
  /// second.
  final double speed;

  /// Stun applied by each hit (falcon dives, tide waves).
  final double stunSeconds;

  /// Burn each hit sets on the units it strikes (eruption): damage per
  /// second, and for how long.
  final double burnDps;
  final double burnSeconds;

  /// World units a broadside's line of hits (or a minefield, an eruption's
  /// line of geysers, or an orbital beam's sweep) covers.
  final double length;

  /// The unit an airdrop lands, one of the same era's regular units.
  final String? unitId;
}
