import '../json_reader.dart';

/// Scenery behind the battle in an era: what stands on the horizon and the
/// colours of sky and hills. plains is the neutral default.
/// The scenery behind a battle. The Địa Ngục styles after [netherRiver] reuse
/// the shapes of a Hạ Giới style with their own colours (see
/// [BackdropStyleShape.shape]).
enum BackdropStyle {
  plains,
  volcano,
  sunTemple,
  castle,
  harbor,
  foundry,
  city,
  future,
  brimstone,
  netherRiver,
  judgmentHalls,
  fireSea,
  soulFoundry,
  steelPrison,
  voidAbyss,
}

extension BackdropStyleShape on BackdropStyle {
  /// The style whose landmarks this one draws.
  BackdropStyle get shape => switch (this) {
    BackdropStyle.judgmentHalls => BackdropStyle.castle,
    BackdropStyle.fireSea => BackdropStyle.harbor,
    BackdropStyle.soulFoundry => BackdropStyle.foundry,
    BackdropStyle.steelPrison => BackdropStyle.city,
    BackdropStyle.voidAbyss => BackdropStyle.future,
    _ => this,
  };
}

/// One age inside a realm: its units, its base and the XP needed to leave it.
class EraConfig {
  const EraConfig({
    required this.id,
    required this.realmId,
    required this.order,
    required this.name,
    required this.baseName,
    required this.baseMaxHp,
    required this.passiveGoldPerSecond,
    required this.defenseScaling,
    required this.xpToEvolve,
    required this.designed,
    required this.unitIds,
    required this.superUnitId,
    required this.turretIds,
    required this.abilityId,
    this.backdrop = BackdropStyle.plains,
  });

  factory EraConfig.fromJson(JsonReader json) => EraConfig(
    id: json.string('id'),
    realmId: json.string('realmId'),
    order: json.integer('order'),
    name: json.string('name'),
    baseName: json.string('baseName'),
    baseMaxHp: json.integer('baseMaxHp'),
    passiveGoldPerSecond: json.number('passiveGoldPerSecond'),
    defenseScaling: json.number('defenseScaling'),
    xpToEvolve: json.optionalInteger('xpToEvolve'),
    designed: json.boolean('designed'),
    unitIds: json.stringList('unitIds'),
    superUnitId: json.optionalString('superUnitId'),
    turretIds: json.stringList('turretIds'),
    abilityId: json.optionalString('abilityId'),
    backdrop: json.has('backdrop') ? json.enumByName('backdrop', BackdropStyle.values) : BackdropStyle.plains,
  );

  final String id;
  final String realmId;

  /// 1-based position in the realm's era chain.
  final int order;
  final String name;
  final String baseName;
  final int baseMaxHp;

  /// Battle Gold a side earns per second while it is in this era (before
  /// the AI's income multiplier). Grows with the era like unit costs do, so
  /// a late era is not starved of gold.
  final double passiveGoldPerSecond;

  /// K in the defense formula for this era's units: damage taken =
  /// attack × K / (K + defense). Grows with the era like defense values do,
  /// so a unit shrugs off the same share of an equal-era attack in every
  /// era, while older weapons still barely scratch newer armour.
  final double defenseScaling;

  /// XP needed to evolve to the next era; null for the last era.
  final int? xpToEvolve;

  /// False while the era's characters are not designed yet.
  final bool designed;

  /// Regular (non-super) unit ids, in summon-bar order.
  final List<String> unitIds;
  final String? superUnitId;

  /// Turrets that can be built on the base during this era.
  final List<String> turretIds;

  /// The era ability, or null while the era is not designed.
  final String? abilityId;

  /// Battle backdrop shown while the player is in this era.
  final BackdropStyle backdrop;

  bool get isFinalEra => xpToEvolve == null;
}
