import '../../core/errors/config_exception.dart';

/// Typed accessors over a decoded JSON object that fail with a
/// [ConfigException] naming the file and field, instead of a bare cast error.
class JsonReader {
  JsonReader(this._json, this.context);

  final Map<String, dynamic> _json;

  /// Where this object lives, e.g. `units.json.units[3]`.
  final String context;

  String string(String key) => _require<String>(key);

  String? optionalString(String key) => _optional<String>(key);

  bool boolean(String key) => _require<bool>(key);

  double number(String key) => _require<num>(key).toDouble();

  int integer(String key) => _toInt(key, _require<num>(key));

  int? optionalInteger(String key) {
    final value = _optional<num>(key);
    return value == null ? null : _toInt(key, value);
  }

  /// [key] as a number, or [fallback] when it is absent or null.
  double numberOr(String key, double fallback) => _optional<num>(key)?.toDouble() ?? fallback;

  int integerOr(String key, int fallback) => optionalInteger(key) ?? fallback;

  bool booleanOr(String key, bool fallback) => _optional<bool>(key) ?? fallback;

  List<String> stringList(String key) => [
    for (final item in _list(key)) item is String ? item : throw _typeError('$key[]', 'a string', item),
  ];

  List<int> integerList(String key) => [
    for (final item in _list(key))
      item is num ? _toInt('$key[]', item) : throw _typeError('$key[]', 'an integer', item),
  ];

  /// Keys of this object, for maps keyed by name (e.g. animation sets).
  Iterable<String> get keys => _json.keys;

  bool has(String key) => _json[key] != null;

  /// A list of number lists, e.g. keyframes `[[0, 1.5], [1, 3]]`.
  List<List<double>> numberTuples(String key) {
    final items = _list(key);
    return [
      for (var i = 0; i < items.length; i++)
        switch (items[i]) {
          final List<dynamic> tuple when tuple.every((v) => v is num) => [for (final v in tuple) (v as num).toDouble()],
          final other => throw _typeError('$key[$i]', 'a list of numbers', other),
        },
    ];
  }

  JsonReader object(String key) => JsonReader(_require<Map<String, dynamic>>(key), '$context.$key');

  List<JsonReader> objectList(String key) {
    final items = _list(key);
    return [
      for (var i = 0; i < items.length; i++)
        switch (items[i]) {
          final Map<String, dynamic> map => JsonReader(map, '$context.$key[$i]'),
          final other => throw _typeError('$key[$i]', 'an object', other),
        },
    ];
  }

  T enumByName<T extends Enum>(String key, List<T> values) {
    final name = string(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    final allowed = values.map((value) => value.name).join(', ');
    throw ConfigException('$context: "$key" has unknown value "$name" (allowed: $allowed)');
  }

  List<dynamic> _list(String key) => _require<List<dynamic>>(key);

  T _require<T>(String key) {
    if (!_json.containsKey(key)) {
      throw ConfigException('$context: missing "$key"');
    }
    final value = _json[key];
    if (value is T) return value;
    throw _typeError(key, T.toString(), value);
  }

  T? _optional<T>(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is T) return value;
    throw _typeError(key, T.toString(), value);
  }

  int _toInt(String key, num value) {
    if (value is int) return value;
    if (value == value.truncateToDouble()) return value.toInt();
    throw _typeError(key, 'an integer', value);
  }

  ConfigException _typeError(String key, String expected, Object? actual) =>
      ConfigException('$context: "$key" must be $expected, got ${actual.runtimeType} ($actual)');
}
