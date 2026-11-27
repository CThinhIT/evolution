import '../json_reader.dart';
import 'projectile_style.dart';
import 'unit_config.dart';

/// strike: changes one attack (every Nth, or the opening one).
/// pulse: a periodic heal, shield or damage buff for nearby allies.
/// lastStand: a damage reduction that kicks in at low HP.
/// formation: extra defense next to units of the same kind.
/// rangedBlock: blocks one projectile now and then.
/// beam: a periodic line attack in front of the unit.
/// resilience: passive immunity and ranged damage reduction.
/// thorns: reflects part of the melee damage taken back to the attacker.
/// volley: periodic arrows at several enemies in range.
/// siege: blows at a base deal extra damage.
enum SkillKind { strike, pulse, lastStand, formation, rangedBlock, beam, resilience, thorns, volley, siege }

/// When a strike skill fires: on every Nth attack, or on the first one.
enum StrikeTrigger { every, opening }

enum PulseEffect { heal, shield, damageBuff }

/// Which allies a pulse reaches: everyone in range, or the one with the
/// lowest share of HP.
enum PulseTarget { all, lowestHp }

/// A unit skill from skills.json. Each kind reads only its own fields; the
/// others keep neutral defaults (0, 1 or false).
class SkillConfig {
  const SkillConfig({
    required this.id,
    required this.name,
    required this.localName,
    required this.description,
    required this.kind,
    this.trigger = StrikeTrigger.every,
    this.every = 0,
    this.damageMultiplier = 1,
    this.stunSeconds = 0,
    this.extraTargets = 0,
    this.splashRadius = 0,
    this.knockback = 0,
    this.knockbackMaxSize,
    this.burnDps = 0,
    this.burnSeconds = 0,
    this.projectile,
    this.killHaste = 0,
    this.killHasteSeconds = 0,
    this.armorPierce = false,
    this.rearmSeconds = 0,
    this.cleanse = false,
    this.reflect = 0,
    this.count = 0,
    this.range = 0,
    this.baseDamageMultiplier = 1,
    this.effect = PulseEffect.heal,
    this.target = PulseTarget.all,
    this.interval = 0,
    this.radius = 0,
    this.amount = 0,
    this.duration = 0,
    this.onSpawn = false,
    this.hpThreshold = 0,
    this.damageReduction = 0,
    this.cooldown = 0,
    this.defensePerAlly = 0,
    this.maxBonus = 0,
    this.length = 0,
    this.damage = 0,
    this.ccImmune = false,
    this.rangedDamageReduction = 0,
  });

  factory SkillConfig.fromJson(JsonReader json) => SkillConfig(
    id: json.string('id'),
    name: json.string('name'),
    localName: json.string('localName'),
    description: json.string('description'),
    kind: json.enumByName('kind', SkillKind.values),
    trigger: json.has('trigger') ? json.enumByName('trigger', StrikeTrigger.values) : StrikeTrigger.every,
    every: json.integerOr('every', 0),
    damageMultiplier: json.numberOr('damageMultiplier', 1),
    stunSeconds: json.numberOr('stunSeconds', 0),
    extraTargets: json.integerOr('extraTargets', 0),
    splashRadius: json.numberOr('splashRadius', 0),
    knockback: json.numberOr('knockback', 0),
    knockbackMaxSize: json.has('knockbackMaxSize') ? json.enumByName('knockbackMaxSize', UnitSizeClass.values) : null,
    burnDps: json.numberOr('burnDps', 0),
    burnSeconds: json.numberOr('burnSeconds', 0),
    projectile: json.has('projectile') ? json.enumByName('projectile', ProjectileStyle.values) : null,
    killHaste: json.numberOr('killHaste', 0),
    killHasteSeconds: json.numberOr('killHasteSeconds', 0),
    armorPierce: json.booleanOr('armorPierce', false),
    rearmSeconds: json.numberOr('rearmSeconds', 0),
    cleanse: json.booleanOr('cleanse', false),
    reflect: json.numberOr('reflect', 0),
    count: json.integerOr('count', 0),
    range: json.numberOr('range', 0),
    baseDamageMultiplier: json.numberOr('baseDamageMultiplier', 1),
    effect: json.has('effect') ? json.enumByName('effect', PulseEffect.values) : PulseEffect.heal,
    target: json.has('target') ? json.enumByName('target', PulseTarget.values) : PulseTarget.all,
    interval: json.numberOr('interval', 0),
    radius: json.numberOr('radius', 0),
    amount: json.numberOr('amount', 0),
    duration: json.numberOr('duration', 0),
    onSpawn: json.booleanOr('onSpawn', false),
    hpThreshold: json.numberOr('hpThreshold', 0),
    damageReduction: json.numberOr('damageReduction', 0),
    cooldown: json.numberOr('cooldown', 0),
    defensePerAlly: json.integerOr('defensePerAlly', 0),
    maxBonus: json.integerOr('maxBonus', 0),
    length: json.numberOr('length', 0),
    damage: json.integerOr('damage', 0),
    ccImmune: json.booleanOr('ccImmune', false),
    rangedDamageReduction: json.numberOr('rangedDamageReduction', 0),
  );

  final String id;
  final String name;

  /// Vietnamese display name and description.
  final String localName;
  final String description;
  final SkillKind kind;

  // strike ------------------------------------------------------------------
  final StrikeTrigger trigger;

  /// With [StrikeTrigger.every]: the skill fires on attacks N, 2N, 3N…
  final int every;
  final double damageMultiplier;
  final double stunSeconds;

  /// Units hit behind the target, like a piercing shot.
  final int extraTargets;

  /// Turns the attack into an area hit of this radius around the target.
  final double splashRadius;

  /// Push-back distance in world units, for units up to [knockbackMaxSize]
  /// (every size when null).
  final double knockback;
  final UnitSizeClass? knockbackMaxSize;

  /// Damage per second, ignoring defense, for [burnSeconds].
  final double burnDps;
  final double burnSeconds;

  /// Shot style of the empowered attack, e.g. a fire arrow.
  final ProjectileStyle? projectile;

  /// Move speed bonus (fraction) after any kill, for [killHasteSeconds].
  final double killHaste;
  final double killHasteSeconds;

  /// The empowered attack ignores the target's defense.
  final bool armorPierce;

  /// An opening strike fires again after the unit has gone this many
  /// seconds without attacking a unit; 0 means once per life.
  final double rearmSeconds;

  /// A heal pulse also removes stuns and burns.
  final bool cleanse;

  // thorns --------------------------------------------------------------------
  /// Share of the melee damage taken that hits the attacker back.
  final double reflect;

  // volley --------------------------------------------------------------------
  /// Shots per volley, each at a different enemy unit.
  final int count;

  /// World units in front of the unit that a volley reaches.
  final double range;

  // siege ---------------------------------------------------------------------
  /// Damage factor for blows at a base.
  final double baseDamageMultiplier;

  // pulse -------------------------------------------------------------------
  final PulseEffect effect;
  final PulseTarget target;

  /// Seconds between pulses or beams.
  final double interval;

  /// World units, for pulses and formations.
  final double radius;

  /// HP healed, HP of shield, or damage bonus fraction.
  final double amount;

  /// Seconds a buff or a last stand lasts.
  final double duration;

  /// Also pulses the moment the unit appears.
  final bool onSpawn;

  // lastStand / rangedBlock -------------------------------------------------
  /// Share of max HP under which a last stand starts.
  final double hpThreshold;
  final double damageReduction;

  /// Seconds before a last stand or a block can happen again.
  final double cooldown;

  // formation ---------------------------------------------------------------
  final int defensePerAlly;
  final int maxBonus;

  // beam ----------------------------------------------------------------------
  final double length;
  final int damage;

  // resilience ----------------------------------------------------------------
  final bool ccImmune;
  final double rangedDamageReduction;
}
