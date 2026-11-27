import '../json_reader.dart';
import 'projectile_style.dart';

enum UnitRole { melee, ranged, striker, support, tank, superUnit }

/// Sprite frame class from the character design spec.
enum UnitSizeClass { small, medium, large, huge }

class UnitStats {
  const UnitStats({
    required this.hp,
    required this.damage,
    required this.defense,
    required this.moveSpeed,
    required this.attackSpeed,
    required this.attackRange,
  });

  factory UnitStats.fromJson(JsonReader json) => UnitStats(
    hp: json.integer('hp'),
    damage: json.integer('damage'),
    defense: json.integer('defense'),
    moveSpeed: json.number('moveSpeed'),
    attackSpeed: json.number('attackSpeed'),
    attackRange: json.number('attackRange'),
  );

  final int hp;
  final int damage;
  final int defense;

  /// World pixels per second.
  final double moveSpeed;

  /// Attacks per second.
  final double attackSpeed;

  /// World pixels.
  final double attackRange;
}

class UnitConfig {
  const UnitConfig({
    required this.id,
    required this.eraId,
    required this.name,
    required this.localName,
    required this.role,
    required this.sizeClass,
    required this.isSuper,
    required this.summonCost,
    required this.summonCooldown,
    required this.maxOnField,
    required this.stats,
    required this.skillIds,
    required this.animationSet,
    required this.attackWindup,
    required this.projectile,
  });

  factory UnitConfig.fromJson(JsonReader json) => UnitConfig(
    animationSet: json.string('animationSet'),
    attackWindup: json.number('attackWindup'),
    projectile: json.optionalString('projectile') == null
        ? null
        : json.enumByName('projectile', ProjectileStyle.values),
    id: json.string('id'),
    eraId: json.string('eraId'),
    name: json.string('name'),
    localName: json.string('localName'),
    role: json.enumByName('role', UnitRole.values),
    sizeClass: json.enumByName('sizeClass', UnitSizeClass.values),
    isSuper: json.boolean('isSuper'),
    summonCost: json.integer('summonCost'),
    summonCooldown: json.number('summonCooldown'),
    maxOnField: json.optionalInteger('maxOnField'),
    stats: UnitStats.fromJson(json.object('stats')),
    skillIds: json.stringList('skillIds'),
  );

  final String id;
  final String eraId;
  final String name;

  /// Vietnamese display name.
  final String localName;
  final UnitRole role;
  final UnitSizeClass sizeClass;
  final bool isSuper;
  final int summonCost;

  /// Seconds between two summons of this unit.
  final double summonCooldown;

  /// Cap on simultaneous copies per side; null means no cap.
  final int? maxOnField;
  final UnitStats stats;
  final List<String> skillIds;

  /// Name of the clip set in animations.json.
  final String animationSet;

  /// Seconds from starting an attack to the hit landing (or the shot
  /// leaving). Must be shorter than the time between attacks.
  final double attackWindup;

  /// Shot style for ranged units; null for melee.
  final ProjectileStyle? projectile;
}
