import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where small settings are kept. The app uses the device's preferences
/// ([SharedPreferenceStore]); tests and devices where that fails use memory.
abstract interface class PreferenceStore {
  bool? getBool(String key);
  Future<void> setBool(String key, bool value);
}

/// The device's preferences, read once at start and cached.
class SharedPreferenceStore implements PreferenceStore {
  SharedPreferenceStore._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SharedPreferenceStore> open(Set<String> keys) async => SharedPreferenceStore._(
    await SharedPreferencesWithCache.create(cacheOptions: SharedPreferencesWithCacheOptions(allowList: keys)),
  );

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
}

/// Settings kept only while the app runs.
class MemoryPreferenceStore implements PreferenceStore {
  MemoryPreferenceStore([Map<String, bool>? values]) : _values = {...?values};

  final Map<String, bool> _values;

  @override
  bool? getBool(String key) => _values[key];

  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;
}

/// The player's interface choices that outlive the app: for now, whether the
/// battle's bottom bar is folded into one low row.
class UiPreferences {
  UiPreferences(this._store);

  static const compactHudKey = 'hud.compact';

  /// Every key this class reads or writes.
  static const keys = {compactHudKey};

  final PreferenceStore _store;

  /// Opens the device's preferences; if that fails (no plugin, storage
  /// error) the choices are kept in memory for this run only.
  static Future<UiPreferences> open() async {
    try {
      return UiPreferences(await SharedPreferenceStore.open(keys));
    } catch (error) {
      debugPrint('Preferences unavailable, keeping them in memory: $error');
      return UiPreferences(MemoryPreferenceStore());
    }
  }

  bool get compactHud => _store.getBool(compactHudKey) ?? false;

  Future<void> setCompactHud(bool value) => _store.setBool(compactHudKey, value);

  /// Starts [notifier] from the saved choice, then saves every change to it.
  void bindCompactHud(ValueNotifier<bool> notifier) {
    notifier.value = compactHud;
    notifier.addListener(() {
      if (notifier.value != compactHud) setCompactHud(notifier.value);
    });
  }
}
