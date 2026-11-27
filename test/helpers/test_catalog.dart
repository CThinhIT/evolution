import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/core/errors/config_exception.dart';
import 'package:project_evolution/data/config/config_paths.dart';
import 'package:project_evolution/data/config/config_source.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/game_config_repository.dart';

/// Loads the real bundled configs, so tests exercise the data that ships.
/// Call from `setUpAll`, outside widget-test fake async.
Future<GameCatalog> loadBundledCatalog() {
  TestWidgetsFlutterBinding.ensureInitialized();
  return GameConfigRepository(AssetConfigSource(rootBundle)).load();
}

const allConfigPaths = [
  ConfigPaths.realms,
  ConfigPaths.eras,
  ConfigPaths.units,
  ConfigPaths.difficulties,
  ConfigPaths.stages,
  ConfigPaths.battleRules,
  ConfigPaths.turrets,
  ConfigPaths.animations,
  ConfigPaths.abilities,
  ConfigPaths.aiProfiles,
  ConfigPaths.skills,
];

/// Decoded copies of the shipped config files, keyed by asset path, for tests
/// that edit one value and check how loading reacts.
Map<String, Map<String, dynamic>> readShippedConfigs() => {
  for (final path in allConfigPaths)
    path: jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
};

/// In-memory [ConfigSource] backed by already-decoded JSON maps.
class MapConfigSource implements ConfigSource {
  MapConfigSource(this.files);

  final Map<String, Map<String, dynamic>> files;

  @override
  Future<Map<String, dynamic>> load(String path) async {
    final json = files[path];
    if (json == null) throw ConfigException('No test file for $path');
    // Round-trip through text so the maps have the same runtime types as
    // real decoded assets.
    return decodeConfigJson(path, jsonEncode(json));
  }
}
