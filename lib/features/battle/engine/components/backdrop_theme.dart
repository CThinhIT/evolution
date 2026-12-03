import 'dart:ui';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/era_config.dart';

/// Colours of the battle backdrop for one [BackdropStyle]. The landmarks
/// themselves are drawn by the background; this only tints the scene.
class BackdropTheme {
  const BackdropTheme({
    required this.skyTop,
    required this.skyBottom,
    required this.sun,
    required this.landmark,
    required this.landmarkLight,
    required this.hillFar,
    required this.hillMid,
    required this.hillNear,
    required this.foliage,
    required this.mote,
    required this.moteRise,
    this.ground = GamePalette.ground,
    this.groundDark = GamePalette.groundDark,
    this.grass = GamePalette.grass,
    this.blade = const Color(0xFF8DB04F),
    this.bladeDark = const Color(0xFF6E8E3D),
    this.trunk = GamePalette.woodDark,
    this.cloud = const Color(0xFFFFFFFF),
  });

  final Color skyTop;
  final Color skyBottom;
  final Color sun;

  /// Far silhouettes on the horizon, and their lit details (smoke, glints).
  final Color landmark;
  final Color landmarkLight;
  final Color hillFar;
  final Color hillMid;
  final Color hillNear;

  /// Tree crowns on the near hills.
  final Color foliage;

  /// Specks drifting in the air (embers, dust, pollen) and how fast they
  /// rise, world units per second.
  final Color mote;
  final double moteRise;

  /// The battlefield floor: soil, its darker band and pebbles, the strip of
  /// turf on top, the two shades of the grass blades, tree trunks and the
  /// clouds. Every Hạ Giới era keeps the green defaults.
  final Color ground;
  final Color groundDark;
  final Color grass;
  final Color blade;
  final Color bladeDark;
  final Color trunk;
  final Color cloud;

  static BackdropTheme of(BackdropStyle style) => switch (style) {
    BackdropStyle.plains => plains,
    BackdropStyle.volcano => volcano,
    BackdropStyle.sunTemple => sunTemple,
    BackdropStyle.castle => castle,
    BackdropStyle.harbor => harbor,
    BackdropStyle.foundry => foundry,
    BackdropStyle.city => city,
    BackdropStyle.future => future,
    BackdropStyle.brimstone => brimstone,
    BackdropStyle.netherRiver => netherRiver,
    BackdropStyle.judgmentHalls => judgmentHalls,
    BackdropStyle.fireSea => fireSea,
    BackdropStyle.soulFoundry => soulFoundry,
    BackdropStyle.steelPrison => steelPrison,
    BackdropStyle.voidAbyss => voidAbyss,
  };

  static const plains = BackdropTheme(
    skyTop: Color(0xFF7CC3D6),
    skyBottom: Color(0xFFF3E3B8),
    sun: Color(0xFFFFF1C4),
    landmark: Color(0xFF9DB0A6),
    landmarkLight: Color(0xFFE9E3D2),
    hillFar: Color(0xFF9DB7A0),
    hillMid: Color(0xFF7FA07A),
    hillNear: Color(0xFF5E7F4E),
    foliage: Color(0xFF4E7342),
    mote: Color(0xFFFFFFFF),
    moteRise: 4,
  );

  /// Thời 01: a warm, hazy valley under smoking volcanoes; embers drift up.
  static const volcano = BackdropTheme(
    skyTop: Color(0xFF86B9C9),
    skyBottom: Color(0xFFF7D2A0),
    sun: Color(0xFFFFE2B0),
    landmark: Color(0xFFADA79C),
    landmarkLight: Color(0xFFE3DED4),
    hillFar: Color(0xFFA5A88F),
    hillMid: Color(0xFF86996F),
    hillNear: Color(0xFF5E7F4E),
    foliage: Color(0xFF55703F),
    mote: Color(0xFFFF8A3D),
    moteRise: 22,
  );

  /// Thời 02: bright golden plains with sun temples; golden dust.
  static const sunTemple = BackdropTheme(
    skyTop: Color(0xFF79C6DE),
    skyBottom: Color(0xFFF8E6B0),
    sun: Color(0xFFFFF3C0),
    landmark: Color(0xFFD3C7A3),
    landmarkLight: Color(0xFFFFE38A),
    hillFar: Color(0xFFB5B48E),
    hillMid: Color(0xFF94A676),
    hillNear: Color(0xFF6A8650),
    foliage: Color(0xFF5D7A43),
    mote: Color(0xFFFFD866),
    moteRise: 5,
  );

  /// Thời 04: the sea on the horizon, sailing ships and a lighthouse; wisps
  /// of powder smoke. The landmark colour is the sea.
  static const harbor = BackdropTheme(
    skyTop: Color(0xFF6DB8DA),
    skyBottom: Color(0xFFEAF0E2),
    sun: Color(0xFFFFF4D2),
    landmark: Color(0xFF6FAFCB),
    landmarkLight: Color(0xFFF7F4EC),
    hillFar: Color(0xFF97AE97),
    hillMid: Color(0xFF7A9C72),
    hillNear: Color(0xFF5F8350),
    foliage: Color(0xFF4F7543),
    mote: Color(0xFFE6E4DE),
    moteRise: 6,
  );

  /// Thời 05: a hazy, smoky sky over factories and a railway viaduct; soot
  /// drifts in the air. The landmark light is furnace glow.
  static const foundry = BackdropTheme(
    skyTop: Color(0xFF8DAFC0),
    skyBottom: Color(0xFFEBD8B6),
    sun: Color(0xFFFFE7BC),
    landmark: Color(0xFF8A8079),
    landmarkLight: Color(0xFFFFB45A),
    hillFar: Color(0xFF9DA28C),
    hillMid: Color(0xFF7F8C6A),
    hillNear: Color(0xFF61744A),
    foliage: Color(0xFF52683E),
    mote: Color(0xFF6A625C),
    moteRise: 7,
  );

  /// Thời 06: a clear, dusty sky over a city skyline, tower blocks with lit
  /// windows and a TV tower; concrete dust in the air. The landmark light
  /// is lit windows.
  static const city = BackdropTheme(
    skyTop: Color(0xFF7FA9CC),
    skyBottom: Color(0xFFE6DCC8),
    sun: Color(0xFFFFF0CF),
    landmark: Color(0xFF8E98A3),
    landmarkLight: Color(0xFFFFE6A0),
    hillFar: Color(0xFF9AA391),
    hillMid: Color(0xFF7E8B6C),
    hillNear: Color(0xFF667451),
    foliage: Color(0xFF55663F),
    mote: Color(0xFFB9B4A8),
    moteRise: 5,
  );

  /// Thời 07: a lavender sky over the spires of a megacity, skyways of
  /// hover traffic and a space elevator; violet sparks drift up. The
  /// landmark light is the violet glow of the towers.
  /// Địa Ngục, Thời 01: a blood-red sky over black crags and a river of
  /// lava on the horizon; scorched rock underfoot, dead grass, charred
  /// trees, smoke for clouds, embers rising fast.
  static const brimstone = BackdropTheme(
    skyTop: Color(0xFF2A0E14),
    skyBottom: Color(0xFFA8452A),
    sun: Color(0xFFFF7A3A),
    landmark: Color(0xFF2A2026),
    landmarkLight: Color(0xFF8E7F86),
    hillFar: Color(0xFF55303A),
    hillMid: Color(0xFF41262E),
    hillNear: Color(0xFF301C22),
    foliage: Color(0xFF3B2A30),
    mote: Color(0xFFFF8A3D),
    moteRise: 30,
    ground: Color(0xFF4A3438),
    groundDark: Color(0xFF33242A),
    grass: Color(0xFF5A3A30),
    blade: Color(0xFF8A5A3C),
    bladeDark: Color(0xFF5E3A2C),
    trunk: Color(0xFF241A1E),
    cloud: Color(0xFF6A4A50),
  );

  /// Địa Ngục Thời 02: a violet dusk over the river of oblivion; pale soul
  /// lights drift up from the water.
  static const netherRiver = BackdropTheme(
    skyTop: Color(0xFF1C1330),
    skyBottom: Color(0xFF7A5274),
    sun: Color(0xFFE9E2FF),
    landmark: Color(0xFF241C2A),
    landmarkLight: Color(0xFFB9A8E8),
    hillFar: Color(0xFF45345A),
    hillMid: Color(0xFF362846),
    hillNear: Color(0xFF281E34),
    foliage: Color(0xFF2E2436),
    mote: Color(0xFFE9E2FF),
    moteRise: 16,
    ground: Color(0xFF3F3644),
    groundDark: Color(0xFF2C2530),
    grass: Color(0xFF4C4454),
    blade: Color(0xFF9A92A4),
    bladeDark: Color(0xFF68606F),
    trunk: Color(0xFF1E1822),
    cloud: Color(0xFF5E4C6C),
  );

  /// Địa Ngục Thời 03: the black halls of the ten courts under a dark
  /// crimson dusk, their windows lit like lanterns; embers drift.
  static const judgmentHalls = BackdropTheme(
    skyTop: Color(0xFF241018),
    skyBottom: Color(0xFF8A3A3A),
    sun: Color(0xFFFF9A5A),
    landmark: Color(0xFF1E161C),
    landmarkLight: Color(0xFFFF9A3D),
    hillFar: Color(0xFF4A2A34),
    hillMid: Color(0xFF3A2128),
    hillNear: Color(0xFF2C181E),
    foliage: Color(0xFF35222A),
    mote: Color(0xFFFF8A3D),
    moteRise: 14,
    ground: Color(0xFF463438),
    groundDark: Color(0xFF30242A),
    grass: Color(0xFF5A3E40),
    blade: Color(0xFF8A6A5C),
    bladeDark: Color(0xFF5E463E),
    trunk: Color(0xFF1E1418),
    cloud: Color(0xFF5E3A44),
  );

  /// Địa Ngục Thời 04: a sea of lava with ghost ships and a lighthouse
  /// under a smoky orange sky.
  static const fireSea = BackdropTheme(
    skyTop: Color(0xFF2A1010),
    skyBottom: Color(0xFFC2552A),
    sun: Color(0xFFFF8A3A),
    landmark: Color(0xFFD8441E),
    landmarkLight: Color(0xFFFFD27A),
    hillFar: Color(0xFF5A3030),
    hillMid: Color(0xFF452428),
    hillNear: Color(0xFF331A1E),
    foliage: Color(0xFF3B2A2C),
    mote: Color(0xFFFF8A3D),
    moteRise: 26,
    ground: Color(0xFF4A3436),
    groundDark: Color(0xFF332426),
    grass: Color(0xFF5E3A2E),
    blade: Color(0xFF8E5A3A),
    bladeDark: Color(0xFF603A2A),
    trunk: Color(0xFF241A1C),
    cloud: Color(0xFF6A3A34),
  );

  /// Địa Ngục Thời 05: soul furnaces breathing violet smoke into a sooty
  /// mauve sky; cinders drift.
  static const soulFoundry = BackdropTheme(
    skyTop: Color(0xFF1E1426),
    skyBottom: Color(0xFF6E4050),
    sun: Color(0xFFFFB27A),
    landmark: Color(0xFF231C26),
    landmarkLight: Color(0xFFFF8A2B),
    hillFar: Color(0xFF4A3646),
    hillMid: Color(0xFF3A2A38),
    hillNear: Color(0xFF2A1E2A),
    foliage: Color(0xFF2E2430),
    mote: Color(0xFFC9B8F5),
    moteRise: 18,
    ground: Color(0xFF433A40),
    groundDark: Color(0xFF2E282C),
    grass: Color(0xFF4E4448),
    blade: Color(0xFF8A7E84),
    bladeDark: Color(0xFF5E5458),
    trunk: Color(0xFF1E181E),
    cloud: Color(0xFF5A4656),
  );

  /// Địa Ngục Thời 06: prison towers of steel in sulphur smoke, a few
  /// windows lit; ash drifts.
  static const steelPrison = BackdropTheme(
    skyTop: Color(0xFF1A1620),
    skyBottom: Color(0xFF6A5060),
    sun: Color(0xFFE8D25A),
    landmark: Color(0xFF2A262E),
    landmarkLight: Color(0xFFE8D25A),
    hillFar: Color(0xFF443C48),
    hillMid: Color(0xFF363040),
    hillNear: Color(0xFF28222E),
    foliage: Color(0xFF2C2632),
    mote: Color(0xFFB8B0A8),
    moteRise: 8,
    ground: Color(0xFF423E42),
    groundDark: Color(0xFF2E2A2E),
    grass: Color(0xFF4C4848),
    blade: Color(0xFF86807E),
    bladeDark: Color(0xFF5A5654),
    trunk: Color(0xFF1C1A1E),
    cloud: Color(0xFF524A58),
  );

  /// Địa Ngục Thời 07: black spires veined with violet around the abyss,
  /// under a starless void; violet motes rise.
  static const voidAbyss = BackdropTheme(
    skyTop: Color(0xFF0E0A16),
    skyBottom: Color(0xFF3E2858),
    sun: Color(0xFFC9B8F5),
    landmark: Color(0xFF1A1424),
    landmarkLight: Color(0xFF9A6CF0),
    hillFar: Color(0xFF2E2440),
    hillMid: Color(0xFF241C34),
    hillNear: Color(0xFF1A1428),
    foliage: Color(0xFF221A30),
    mote: Color(0xFF9A6CF0),
    moteRise: 22,
    ground: Color(0xFF34303C),
    groundDark: Color(0xFF24202A),
    grass: Color(0xFF3E3848),
    blade: Color(0xFF7E7490),
    bladeDark: Color(0xFF544C62),
    trunk: Color(0xFF16121C),
    cloud: Color(0xFF3A2E4E),
  );

  static const future = BackdropTheme(
    skyTop: Color(0xFF7686D0),
    skyBottom: Color(0xFFEADFF2),
    sun: Color(0xFFFFF3E6),
    landmark: Color(0xFFA3A9C4),
    landmarkLight: Color(0xFFB98CFF),
    hillFar: Color(0xFF97A5A6),
    hillMid: Color(0xFF7C9180),
    hillNear: Color(0xFF62785C),
    foliage: Color(0xFF4F6B50),
    mote: Color(0xFFC9A8FF),
    moteRise: 10,
  );

  /// Thời 03: cooler air, stone castles on the ridges; pale pollen.
  static const castle = BackdropTheme(
    skyTop: Color(0xFF6FAFD0),
    skyBottom: Color(0xFFE5E6D6),
    sun: Color(0xFFFFF6DA),
    landmark: Color(0xFFA2AEB5),
    landmarkLight: Color(0xFFE2B24A),
    hillFar: Color(0xFF8FA9A6),
    hillMid: Color(0xFF6F9576),
    hillNear: Color(0xFF557A4B),
    foliage: Color(0xFF3F6A3F),
    mote: Color(0xFFF4F1EA),
    moteRise: 3,
  );
}
