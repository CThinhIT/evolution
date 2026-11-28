import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../data/config/game_catalog.dart';
import '../../data/config/models/stage_config.dart';
import '../../features/army/presentation/army_screen.dart';
import '../../features/battle/domain/usecases/prepare_battle.dart';
import '../../features/battle/presentation/battle_screen.dart';
import '../../features/home/presentation/main_menu_screen.dart';
import '../../features/realm/presentation/realm_select_screen.dart';
import '../../features/realm/presentation/trial_select_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../shared/widgets/coming_soon_view.dart';
import '../../shared/widgets/screen_frame.dart';
import 'app_routes.dart';
import 'game_page_route.dart';

/// Builds every screen with its dependencies, so screens stay free of the
/// service locator and are easy to test.
class AppRouter {
  const AppRouter({required GameCatalog catalog, required PrepareBattle prepareBattle})
    : _catalog = catalog,
      _prepareBattle = prepareBattle;

  final GameCatalog _catalog;
  final PrepareBattle _prepareBattle;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return GamePageRoute<void>(settings: settings, builder: (_) => _screenFor(settings));
  }

  Widget _screenFor(RouteSettings settings) {
    final realm = _catalog.firstPlayableRealm;
    switch (settings.name) {
      case AppRoutes.realms:
        final args = settings.arguments;
        return RealmSelectScreen(catalog: _catalog, mode: args is RealmsRouteArgs ? args.mode : StageMode.match);
      case AppRoutes.trials:
        final args = settings.arguments;
        final trialRealm = args is TrialsRouteArgs ? _catalog.findRealm(args.realmId) : null;
        if (trialRealm == null || !_catalog.canPlay(trialRealm)) return _unavailable('Unknown realm');
        return TrialSelectScreen(catalog: _catalog, realm: trialRealm);
      case AppRoutes.battle:
        final args = settings.arguments;
        if (args is! BattleRouteArgs) return _unavailable('Missing battle arguments');
        try {
          return BattleScreen(
            setup: _prepareBattle(stageId: args.stageId, difficultyId: args.difficultyId),
            routeArgs: args,
          );
        } on BattleSetupException catch (error) {
          return _unavailable(error.message);
        }
      case AppRoutes.army when realm != null:
        return ArmyScreen(catalog: _catalog, realm: realm);
      case AppRoutes.settings:
        return const SettingsScreen();
      default:
        return MainMenuScreen(
          tagline: realm == null ? '' : AppStrings.realmTagline(realm.name, realm.eraIds.length),
          canPlay: realm != null && _catalog.canPlay(realm),
        );
    }
  }

  Widget _unavailable(String reason) => ScreenFrame(
    title: AppStrings.battleUnavailable,
    child: ComingSoonView(icon: Icons.error_outline_rounded, title: AppStrings.battleUnavailable, message: reason),
  );
}
