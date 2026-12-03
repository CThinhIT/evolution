import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/preferences/ui_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('the folded battle bar', () {
    test('starts unfolded when nothing was saved', () {
      final preferences = UiPreferences(MemoryPreferenceStore());
      final notifier = ValueNotifier(true);

      preferences.bindCompactHud(notifier);

      expect(notifier.value, isFalse);
      expect(preferences.compactHud, isFalse);
    });

    test('is saved when the player folds it, and comes back after a restart', () async {
      final store = MemoryPreferenceStore();
      final firstRun = ValueNotifier(false);
      UiPreferences(store).bindCompactHud(firstRun);

      firstRun.value = true;
      await Future<void>.delayed(Duration.zero);
      expect(store.getBool(UiPreferences.compactHudKey), isTrue);

      final secondRun = ValueNotifier(false);
      UiPreferences(store).bindCompactHud(secondRun);
      expect(secondRun.value, isTrue);

      secondRun.value = false;
      await Future<void>.delayed(Duration.zero);
      expect(UiPreferences(store).compactHud, isFalse);
    });

    test('is kept in the device preferences', () async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      final notifier = ValueNotifier(false);
      (await UiPreferences.open()).bindCompactHud(notifier);
      expect(notifier.value, isFalse);

      notifier.value = true;
      await Future<void>.delayed(Duration.zero);

      final afterRestart = ValueNotifier(false);
      (await UiPreferences.open()).bindCompactHud(afterRestart);
      expect(afterRestart.value, isTrue);
    });
  });
}
