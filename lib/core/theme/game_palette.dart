import 'dart:ui';

/// Colour tokens shared by the Flutter UI and the Flame battlefield.
/// Values follow docs/design/mortal_realm/era01_primitive.md.
abstract final class GamePalette {
  static const ink = Color(0xFF2A1B12);
  static const night = Color(0xFF16201F);
  static const textLight = Color(0xFFFFF8EA);
  static const textMuted = Color(0xFFD9CDB4);

  static const parchment = Color(0xFFF6EBD2);
  static const parchmentDark = Color(0xFFE2CFA6);
  static const wood = Color(0xFFA06C3E);
  static const woodDark = Color(0xFF74492A);
  static const hide = Color(0xFFC8955C);
  static const bone = Color(0xFFF2E7CF);

  static const amber = Color(0xFFFFB23E);
  static const amberLight = Color(0xFFFFE38A);
  static const amberDark = Color(0xFFD9831F);
  static const ember = Color(0xFFFF6A2B);

  static const playerTeam = Color(0xFF2FB5A8);
  static const playerTeamLight = Color(0xFF6FD6CB);
  static const playerTeamDark = Color(0xFF1D7F77);
  static const enemyTeam = Color(0xFFD9483B);
  static const enemyTeamLight = Color(0xFFF07F73);
  static const enemyTeamDark = Color(0xFF9C2B22);

  static const skyTop = Color(0xFF7CC3D6);
  static const skyBottom = Color(0xFFF3E3B8);
  static const sun = Color(0xFFFFF1C4);
  static const hillFar = Color(0xFF9DB7A0);
  static const hillMid = Color(0xFF7FA07A);
  static const hillNear = Color(0xFF5E7F4E);
  static const grass = Color(0xFF6E8E3D);
  static const ground = Color(0xFF8A6842);
  static const groundDark = Color(0xFF6B4F31);

  static const heal = Color(0xFF7BD66A);
  static const ward = Color(0xFF8FD8FF);

  /// Ghost light of the underworld: soul drain, soul fire, ghost water.
  static const soul = Color(0xFFB9A8E8);
  static const soulLight = Color(0xFFE9E2FF);
  static const bronze = Color(0xFFD19A4A);

  static const disabled = Color(0xFFB9AE98);
  static const disabledDark = Color(0xFF8C826F);
  static const scrim = Color(0xB3101614);
}
