import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/core/errors/config_exception.dart';
import 'package:project_evolution/data/config/config_paths.dart';
import 'package:project_evolution/data/config/game_config_repository.dart';
import 'package:project_evolution/data/config/models/era_config.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';

import '../../helpers/test_catalog.dart';

void main() {
  group('bundled config', () {
    test('loads realms, eras and units from the shipped files', () async {
      final catalog = await loadBundledCatalog();

      expect(catalog.realms.map((r) => r.id), ['mortal_realm', 'celestial_realm', 'infernal_realm']);
      final mortal = catalog.firstPlayableRealm!;
      expect(mortal.id, 'mortal_realm');

      final eras = catalog.erasOf(mortal);
      expect(eras, hasLength(7));
      expect(eras.first.name, 'Nguyên Thủy');
      expect(eras.last.isFinalEra, isTrue);
      expect(eras.where((e) => e.designed).map((e) => e.id), ['mortal_era01', 'mortal_era02', 'mortal_era03']);
      expect(catalog.rosterOf(eras[2]).map((u) => u.id), [
        'steel_swordsman',
        'longbowman',
        'lance_knight',
        'bell_monk',
        'bulwark_knight',
        'siege_tower',
      ]);
      expect(catalog.turretsOf(eras[2]).map((t) => t.id), ['arbalest', 'ballista', 'trebuchet']);
      expect(catalog.abilityOf(eras[2])?.id, 'steel_falcons');
      expect(eras.take(3).map((e) => e.backdrop), [BackdropStyle.volcano, BackdropStyle.sunTemple, BackdropStyle.castle]);
      expect(eras.last.backdrop, BackdropStyle.plains, reason: 'undesigned eras use the neutral scenery');

      final roster = catalog.rosterOf(eras.first);
      expect(roster.map((u) => u.id), [
        'stone_warrior',
        'tribal_hunter',
        'wild_beast',
        'tribal_shaman',
        'mammoth_guardian',
        'mammoth_king',
      ]);
      expect(roster.last.isSuper, isTrue);
      expect(roster.last.sizeClass, UnitSizeClass.huge);
      expect(roster.first.stats.hp, 150);
    });

    test('keeps difficulty order and reward multipliers from the design', () async {
      final catalog = await loadBundledCatalog();

      expect(catalog.difficulties.map((d) => d.id), ['easy', 'normal', 'hard', 'nightmare']);
      expect(catalog.difficulties.map((d) => d.rewardMultiplier), [0.8, 1.0, 1.5, 2.2]);
      expect(catalog.defaultDifficulty.id, 'normal');
      expect(catalog.rules.regularUnitsPerEra, 5);
    });
  });

  group('invalid config', () {
    late Map<String, Map<String, dynamic>> files;

    setUp(() => files = readShippedConfigs());

    Future<ConfigException> loadExpectingError() async {
      try {
        await GameConfigRepository(MapConfigSource(files)).load();
      } on ConfigException catch (error) {
        return error;
      }
      fail('Expected a ConfigException');
    }

    List<dynamic> list(String path, String key) => files[path]![key] as List<dynamic>;
    Map<String, dynamic> item(String path, String key, int index) =>
        list(path, key)[index] as Map<String, dynamic>;
    Map<String, dynamic> byId(String path, String key, String id) =>
        list(path, key).cast<Map<String, dynamic>>().firstWhere((m) => m['id'] == id);

    test('reports an era that lists an unknown unit', () async {
      (item(ConfigPaths.eras, 'eras', 0)['unitIds'] as List<dynamic>)[0] = 'ghost';

      final error = await loadExpectingError();

      expect(error.details, contains('Era "mortal_era01" lists unknown unit "ghost"'));
    });

    test('reports a designed era with the wrong number of regular units', () async {
      (item(ConfigPaths.eras, 'eras', 1)['unitIds'] as List<dynamic>).removeLast();

      final error = await loadExpectingError();

      expect(error.details, contains('Era "mortal_era02" has 4 regular units, expected 5'));
    });

    test('requires the last era of a realm to have no evolve threshold', () async {
      item(ConfigPaths.eras, 'eras', 6)['xpToEvolve'] = 30000;

      final error = await loadExpectingError();

      expect(error.details.any((d) => d.contains('last era of "mortal_realm"')), isTrue);
    });

    test('names the file and field when a value has the wrong type', () async {
      (item(ConfigPaths.units, 'units', 0)['stats'] as Map<String, dynamic>)['hp'] = 'lots';

      final error = await loadExpectingError();

      expect(error.message, contains('units.json.units[0].stats'));
      expect(error.message, contains('"hp"'));
    });

    test('rejects an unknown enum value', () async {
      item(ConfigPaths.units, 'units', 0)['role'] = 'wizard';

      final error = await loadExpectingError();

      expect(error.message, contains('unknown value "wizard"'));
    });

    test('rejects a default difficulty that does not exist', () async {
      files[ConfigPaths.difficulties]!['defaultDifficultyId'] = 'impossible';

      final error = await loadExpectingError();

      expect(error.details, contains('defaultDifficultyId "impossible" is not a known difficulty'));
    });

    test('rejects an era ability that does not exist', () async {
      item(ConfigPaths.eras, 'eras', 0)['abilityId'] = 'ghost';

      final error = await loadExpectingError();

      expect(error.details, contains('Era "mortal_era01" has unknown ability "ghost"'));
    });

    test('reports a unit skill that does not exist', () async {
      (item(ConfigPaths.units, 'units', 0)['skillIds'] as List<dynamic>)[0] = 'ghost';

      final error = await loadExpectingError();

      expect(error.details, contains('Unit "stone_warrior" has unknown skill "ghost"'));
    });

    test('rejects an every-Nth strike skill without a count', () async {
      item(ConfigPaths.skills, 'skills', 0)['every'] = 0;

      final error = await loadExpectingError();

      expect(error.details, contains('Skill "rock_smash" fires on every Nth attack and needs every of at least 1'));
    });

    test('rejects a volley skill that shoots nothing', () async {
      byId(ConfigPaths.skills, 'skills', 'tower_archers')['count'] = 0;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains('Skill "tower_archers" is a volley and needs a positive interval, range and damage, and a count of at least 1'),
      );
    });

    test('only lets opening strikes re-arm', () async {
      byId(ConfigPaths.skills, 'skills', 'armor_breaker')['rearmSeconds'] = 2;

      final error = await loadExpectingError();

      expect(error.details, contains('Skill "armor_breaker" uses rearmSeconds, which only applies to opening strikes'));
    });

    test('keeps the AI evolve lead between 0 and 1', () async {
      item(ConfigPaths.difficulties, 'difficulties', 0)['aiEvolveLeadAt'] = 1.5;

      final error = await loadExpectingError();

      expect(error.details, contains('Difficulty "easy": aiEvolveLeadAt must be above 0 and at most 1'));
    });

    test('requires every AI profile a stage can use', () async {
      list(ConfigPaths.aiProfiles, 'profiles').removeWhere((p) => (p as Map)['id'] == 'rusher');

      final error = await loadExpectingError();

      expect(error.details, contains('ai_profiles.json has no "rusher" profile'));
    });
  });
}
