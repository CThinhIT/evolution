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
/// frenzy: attacks faster while HP is low.
/// entrench: takes less damage after standing still for a while.
/// plating: every hit taken loses a flat amount of damage.
/// vent: a periodic short blast in front that damages and burns.
/// artillery: calls shells down on the thickest group of enemies ahead.
/// smokeScreen: at low HP, smoke that shields nearby allies from shots.
/// airborne: hovers over the fight; blows that are not shots hurt less.
/// barrier: an energy shield that refills after a spell without being hit.
/// deflect: sends part of the shot damage taken back to the shooter.
/// reassemble: the first time the unit falls it pulls itself back together
/// with part of its HP.
enum SkillKind {
  strike,
  pulse,
  lastStand,
  formation,
  rangedBlock,
  beam,
  resilience,
  thorns,
  volley,
  siege,
  frenzy,
  entrench,
  plating,
  vent,
  artillery,
  smokeScreen,
  airborne,
  barrier,
  deflect,
  reassemble,
}

/// When a strike skill fires: on every Nth attack, or on the first one.
enum StrikeTrigger { every, opening }

/// heal restores HP, shield adds an absorb layer, damageBuff raises damage,
/// rally raises attack speed, regen heals [SkillConfig.amount] HP per second
/// for [SkillConfig.duration], drain lets allies heal by [SkillConfig.amount]
/// of the damage their blows deal, for [SkillConfig.duration].
enum PulseEffect { heal, shield, damageBuff, rally, regen, drain }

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
    this.delay = 0,
    this.suppress = 0,
    this.suppressSeconds = 0,
    this.expose = 0,
    this.exposeSeconds = 0,
    this.jamSeconds = 0,
    this.lifesteal = 0,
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
    delay: json.numberOr('delay', 0),
    suppress: json.numberOr('suppress', 0),
    suppressSeconds: json.numberOr('suppressSeconds', 0),
    expose: json.numberOr('expose', 0),
    exposeSeconds: json.numberOr('exposeSeconds', 0),
    jamSeconds: json.numberOr('jamSeconds', 0),
    lifesteal: json.numberOr('lifesteal', 0),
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

  /// Share of attack speed the target loses for [suppressSeconds]
  /// (suppressive fire); a new hit refreshes it, the larger share stays.
  final double suppress;
  final double suppressSeconds;

  /// Extra share of damage the target takes from every source for
  /// [exposeSeconds] (a target lock); a new lock refreshes it.
  final double expose;
  final double exposeSeconds;

  /// Seconds the target's skills stop working (an EMP).
  final double jamSeconds;

  /// Share of the HP this blow takes from a unit that heals the attacker
  /// (soul drain).
  final double lifesteal;

  // thorns / deflect ---------------------------------------------------------
  /// Share of the melee damage (thorns) or shot damage (deflect) taken that
  /// hits the attacker back.
  final double reflect;

  // volley / artillery ------------------------------------------------------
  /// Shots per volley, each at a different enemy unit; shells per artillery
  /// call.
  final int count;

  /// World units in front of the unit that a volley or an artillery call
  /// reaches.
  final double range;

  // siege ---------------------------------------------------------------------
  /// Damage factor for blows at a base.
  final double baseDamageMultiplier;

  // pulse -------------------------------------------------------------------
  final PulseEffect effect;
  final PulseTarget target;

  /// Seconds between pulses, beams, volleys or artillery calls.
  final double interval;

  /// World units: pulse and formation reach, a smoke screen's spread, an
  /// artillery shell's blast.
  final double radius;

  /// HP healed (per second for regen), HP of shield (a pulse or a barrier),
  /// damage bonus fraction, the flat damage a plating skill removes from
  /// each hit, the share of shot damage a smoke screen stops, the lifesteal
  /// share a drain pulse grants, or the share of max HP a reassembled unit
  /// gets back.
  final double amount;

  /// Seconds a buff, a last stand or a smoke screen lasts.
  final double duration;

  /// Also pulses the moment the unit appears.
  final bool onSpawn;

  // lastStand / rangedBlock / smokeScreen / airborne -------------------------
  /// Share of max HP under which a last stand or a smoke screen starts.
  final double hpThreshold;

  /// Share of damage removed: by a last stand or a dug-in guard, or, for an
  /// airborne unit, from every blow that is not a shot.
  final double damageReduction;

  /// Seconds before a last stand, a block or a smoke screen can happen again.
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

  // entrench / artillery / barrier --------------------------------------------
  /// Seconds a unit must stand still before it digs in; for artillery, the
  /// seconds between marking the spot and the first shell landing; for a
  /// barrier, the seconds without being hit before it refills; for
  /// reassemble, the seconds the fallen bones take to pull back together.
  final double delay;
}
