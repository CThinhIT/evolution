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
