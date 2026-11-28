import 'dart:ui';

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

  static BackdropTheme of(BackdropStyle style) => switch (style) {
    BackdropStyle.plains => plains,
    BackdropStyle.volcano => volcano,
    BackdropStyle.sunTemple => sunTemple,
    BackdropStyle.castle => castle,
    BackdropStyle.harbor => harbor,
    BackdropStyle.foundry => foundry,
    BackdropStyle.city => city,
    BackdropStyle.future => future,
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
