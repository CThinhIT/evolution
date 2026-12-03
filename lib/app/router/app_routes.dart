import '../../data/config/models/stage_config.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const realms = '/realms';
  static const trials = '/trials';
  static const battle = '/battle';
  static const army = '/army';
  static const settings = '/settings';
}

/// Arguments for [AppRoutes.realms]: which play mode the realm map opens.
class RealmsRouteArgs {
  const RealmsRouteArgs({required this.mode});

  final StageMode mode;
}

/// Arguments for [AppRoutes.trials]: the realm whose era trials to list.
class TrialsRouteArgs {
  const TrialsRouteArgs({required this.realmId});

  final String realmId;
}

/// Arguments for [AppRoutes.battle].
class BattleRouteArgs {
  const BattleRouteArgs({required this.stageId, required this.difficultyId});

  final String stageId;
  final String difficultyId;
}
