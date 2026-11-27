import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/errors/config_exception.dart';

/// Where config JSON comes from. Bundled assets today; a remote or cached
/// source can implement the same interface later.
abstract interface class ConfigSource {
  Future<Map<String, dynamic>> load(String path);
}

class AssetConfigSource implements ConfigSource {
  const AssetConfigSource(this._bundle);

  final AssetBundle _bundle;

  @override
  Future<Map<String, dynamic>> load(String path) async {
    final String raw;
    try {
      raw = await _bundle.loadString(path);
    } catch (error) {
      throw ConfigException('Cannot read $path', cause: error);
    }
    return decodeConfigJson(path, raw);
  }
}

/// Decodes [raw] and checks that the root is a JSON object.
Map<String, dynamic> decodeConfigJson(String path, String raw) {
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException catch (error) {
    throw ConfigException('$path is not valid JSON', cause: error);
  }
  if (decoded is! Map<String, dynamic>) {
    throw ConfigException('$path: the root must be a JSON object');
  }
  return decoded;
}
