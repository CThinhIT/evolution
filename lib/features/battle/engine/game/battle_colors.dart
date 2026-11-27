import 'dart:ui';

import '../../../../core/theme/game_palette.dart';
import '../../domain/entities/battle_side.dart';

/// Team colours: teal for the player, crimson for the enemy, matching the
/// team-colour mask in the character design.
extension BattleSideColors on BattleSide {
  Color get teamColor => this == BattleSide.player ? GamePalette.playerTeam : GamePalette.enemyTeam;

  Color get teamDarkColor => this == BattleSide.player ? GamePalette.playerTeamDark : GamePalette.enemyTeamDark;
}
