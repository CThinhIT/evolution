abstract final class AppRoutes {
  static const home = '/';
  static const stages = '/stages';
  static const battle = '/battle';
  static const army = '/army';
  static const settings = '/settings';
}

/// Arguments for [AppRoutes.battle].
class BattleRouteArgs {
  const BattleRouteArgs({required this.stageId, required this.difficultyId});

  final String stageId;
  final String difficultyId;
}
