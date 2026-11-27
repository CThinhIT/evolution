import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../app/router/app_router.dart';
import '../../data/config/config_source.dart';
import '../../data/config/game_catalog.dart';
import '../../data/config/game_config_repository.dart';
import '../../features/battle/domain/usecases/prepare_battle.dart';

final GetIt sl = GetIt.instance;

/// Loads the game config and registers app-wide services.
/// Throws a ConfigException when the bundled config is missing or invalid.
Future<void> configureDependencies({AssetBundle? bundle}) async {
  final catalog = await GameConfigRepository(AssetConfigSource(bundle ?? rootBundle)).load();
  sl
    ..registerSingleton<GameCatalog>(catalog)
    ..registerLazySingleton<PrepareBattle>(() => PrepareBattle(sl<GameCatalog>()))
    ..registerLazySingleton<AppRouter>(
      () => AppRouter(catalog: sl<GameCatalog>(), prepareBattle: sl<PrepareBattle>()),
    );
}
