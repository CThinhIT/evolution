import '../../../../data/config/models/turret_config.dart';
import '../systems/base_build_system.dart';

/// What the build panel needs from the game: read the player's base and ask
/// for changes. Implemented by the battle game; the panel re-reads it when
/// `BattleHudModel.baseRevision` or the gold changes.
abstract interface class BaseBuildController {
  /// Name of the player's base in its current era.
  String get baseName;

  int get baseLevels;
  int get maxBaseLevels;

  /// Price of the next floor, or null at full height.
  int? get nextFloorCost;

  /// Turrets of the player's era.
  List<TurretConfig> get turretOptions;

  TurretConfig? turretAt(int level);

  int sellValue(TurretConfig turret);

  BuildBlock buildFloor();

  BuildBlock buildTurret(int level, TurretConfig turret);

  BuildBlock sellTurret(int level);
}
