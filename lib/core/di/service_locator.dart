import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../app/router/app_router.dart';
import '../../data/config/config_source.dart';
import '../../data/config/game_catalog.dart';
import '../../data/config/game_config_repository.dart';
import '../../data/preferences/ui_preferences.dart';
import '../../features/battle/domain/usecases/prepare_battle.dart';
import '../../features/battle/presentation/widgets/battle_hud.dart';

final GetIt sl = GetIt.instance;

/// Loads the game config and the player's saved interface choices, and
/// registers app-wide services.
/// Throws a ConfigException when the bundled config is missing or invalid.
Future<void> configureDependencies({AssetBundle? bundle}) async {
  final catalog = await GameConfigRepository(AssetConfigSource(bundle ?? rootBundle)).load();
  final preferences = await UiPreferences.open();
  preferences.bindCompactHud(BattleHud.compact);
  sl
    ..registerSingleton<GameCatalog>(catalog)
    ..registerSingleton<UiPreferences>(preferences)
    ..registerLazySingleton<PrepareBattle>(() => PrepareBattle(sl<GameCatalog>()))
    ..registerLazySingleton<AppRouter>(() => AppRouter(catalog: sl<GameCatalog>(), prepareBattle: sl<PrepareBattle>()));
}
