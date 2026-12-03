import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/core/errors/config_exception.dart';
import 'package:project_evolution/data/config/config_paths.dart';
import 'package:project_evolution/data/config/game_config_repository.dart';
import 'package:project_evolution/data/config/models/ability_config.dart';
import 'package:project_evolution/data/config/models/era_config.dart';
import 'package:project_evolution/data/config/models/stage_config.dart';
import 'package:project_evolution/data/config/models/realm_config.dart';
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
      expect(eras.where((e) => e.designed).map((e) => e.id), [
        'mortal_era01',
        'mortal_era02',
        'mortal_era03',
        'mortal_era04',
        'mortal_era05',
        'mortal_era06',
        'mortal_era07',
      ]);
      expect(catalog.rosterOf(eras[6]).map((u) => u.id), [
        'plasma_droid',
        'laser_trooper',
        'hover_bike',
        'repair_drone',
        'mech_walker',
        'quantum_titan',
      ]);
      expect(catalog.turretsOf(eras[6]).map((t) => t.id), ['laser_turret', 'tesla_coil', 'railgun']);
      expect(catalog.abilityOf(eras[6])?.id, 'orbital_lance');
      expect(eras[6].baseName, 'Pháo Đài Lượng Tử');
      expect(catalog.rosterOf(eras[5]).map((u) => u.id), [
        'shield_trooper',
        'machine_gunner',
        'scout_jeep',
        'radio_operator',
        'battle_tank',
        'gunship',
      ]);
      expect(catalog.turretsOf(eras[5]).map((t) => t.id), ['autocannon', 'rocket_battery', 'guided_missile']);
      expect(catalog.abilityOf(eras[5])?.id, 'airborne_drop');
      expect(catalog.abilityOf(eras[5])?.unitId, 'machine_gunner');
      expect(eras[5].baseName, 'Căn Cứ Bê Tông');
      expect(catalog.rosterOf(eras[4]).map((u) => u.id), [
        'sapper',
        'rifleman',
        'steam_rider',
        'field_medic',
        'steam_armor',
        'land_ironclad',
      ]);
      expect(catalog.turretsOf(eras[4]).map((t) => t.id), ['gatling', 'flame_projector', 'howitzer']);
      expect(catalog.abilityOf(eras[4])?.id, 'minefield');
      expect(eras[4].baseName, 'Xưởng Thép');
      expect(catalog.rosterOf(eras[3]).map((u) => u.id), [
        'bayonet_infantry',
        'musketeer',
        'dragoon',
        'war_drummer',
        'grenadier',
        'great_bombard',
      ]);
      expect(catalog.turretsOf(eras[3]).map((t) => t.id), ['organ_gun', 'naval_cannon', 'mortar']);
      expect(catalog.abilityOf(eras[3])?.id, 'broadside');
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
      expect(eras.map((e) => e.backdrop), [
        BackdropStyle.volcano,
        BackdropStyle.sunTemple,
        BackdropStyle.castle,
        BackdropStyle.harbor,
        BackdropStyle.foundry,
        BackdropStyle.city,
        BackdropStyle.future,
      ]);

      expect(catalog.realms.map((r) => r.theme), [RealmTheme.mortal, RealmTheme.celestial, RealmTheme.infernal]);
      expect(catalog.realms.every((r) => r.description.isNotEmpty), isTrue);
      expect(catalog.canPlay(mortal), isTrue);
      expect(catalog.canPlay(catalog.findRealm('celestial_realm')!), isFalse);
      expect(catalog.matchOf(mortal)?.id, 'mortal_match');
      expect(catalog.matchOf(mortal)?.playerStartEra, 1);
      final trials = catalog.trialsOf(mortal);
      expect(trials.map((s) => s.playerStartEra), [1, 2, 3, 4, 5, 6, 7]);
      expect(trials.every((s) => s.mode == StageMode.trial), isTrue);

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

    test('opens the underworld with all seven eras designed', () async {
      final catalog = await loadBundledCatalog();
      final infernal = catalog.findRealm('infernal_realm')!;

      expect(catalog.canPlay(infernal), isTrue);
      expect(catalog.matchOf(infernal)?.id, 'infernal_match');
      expect(catalog.trialsOf(infernal).map((s) => s.id), [
        'infernal_stage01',
        for (var n = 2; n <= 7; n++) 'infernal_stage_era0${n}_trial',
      ]);
      expect(catalog.trialsOf(infernal).map((s) => s.playerStartEra), [1, 2, 3, 4, 5, 6, 7]);
      final eras = catalog.erasOf(infernal);
      expect(eras.map((e) => e.name), [
        'Hồng Hoang Ngục',
        'Âm Phủ Cổ',
        'Thập Điện',
        'Hỏa Ngục',
        'Lò Luyện Ngục',
        'Ngục Thép',
        'Vực Hư Không',
      ]);
      expect(eras.every((e) => e.designed), isTrue);
      expect(eras.last.isFinalEra, isTrue);
      expect(eras.map((e) => e.backdrop), [
        BackdropStyle.brimstone,
        BackdropStyle.netherRiver,
        BackdropStyle.judgmentHalls,
        BackdropStyle.fireSea,
        BackdropStyle.soulFoundry,
        BackdropStyle.steelPrison,
        BackdropStyle.voidAbyss,
      ]);
      expect(eras.map((e) => catalog.superUnitOf(e)?.id), [
        'lava_behemoth',
        'nai_ha_ferry',
        'yama_king',
        'ghost_galleon',
        'walking_furnace',
        'bat_gunship',
        'void_titan',
      ]);
      expect(eras.map((e) => catalog.abilityOf(e)?.kind), [
        AbilityKind.eruption,
        AbilityKind.tide,
        AbilityKind.falconDive,
        AbilityKind.broadside,
        AbilityKind.minefield,
        AbilityKind.airdrop,
        AbilityKind.singularity,
      ]);
      expect(catalog.abilityOf(eras[5])?.unitId, 'hellfire_gunner');
      expect(eras.last.baseName, 'Tháp Hư Không');
      expect(catalog.rosterOf(eras.first).map((u) => u.id), [
        'pit_imp',
        'ember_flinger',
        'hellhound',
        'soul_wisp',
        'magma_golem',
        'lava_behemoth',
      ]);
      expect(catalog.turretsOf(eras.first).map((t) => t.id), ['skull_spitter', 'brimstone_cauldron', 'lava_spout']);
      expect(catalog.abilityOf(eras.first)?.kind, AbilityKind.eruption);
      expect(eras.first.baseName, 'Hang Quỷ Hồng Hoang');
      expect(catalog.rosterOf(eras[1]).map((u) => u.id), [
        'bone_spearman',
        'bone_archer',
        'bone_chariot',
        'soul_medium',
        'ox_head_warden',
        'nai_ha_ferry',
      ]);
      expect(catalog.turretsOf(eras[1]).map((t) => t.id), ['bone_ballista', 'soul_lantern', 'skull_catapult']);
      expect(catalog.abilityOf(eras[1])?.kind, AbilityKind.tide);
      expect(eras[1].baseName, 'Thành Xương Nại Hà');

      // The underworld follows the mortal economy and armour curve era by era.
      final mortal = catalog.erasOf(catalog.findRealm('mortal_realm')!);
      expect(eras.map((e) => e.defenseScaling), mortal.map((e) => e.defenseScaling));
      expect(eras.map((e) => e.passiveGoldPerSecond), mortal.map((e) => e.passiveGoldPerSecond));
      expect(eras.map((e) => e.baseMaxHp), mortal.map((e) => e.baseMaxHp));
      // From era 03 on, each era's army and turrets cost what the mortal ones do,
      // so the main battle keeps the pace it was balanced for.
      for (var i = 2; i < 7; i++) {
        expect(
          catalog.rosterOf(eras[i]).map((u) => u.summonCost),
          catalog.rosterOf(mortal[i]).map((u) => u.summonCost),
        );
        expect(catalog.turretsOf(eras[i]).map((t) => t.cost), catalog.turretsOf(mortal[i]).map((t) => t.cost));
        expect(catalog.abilityOf(eras[i])?.xpCost, catalog.abilityOf(mortal[i])?.xpCost);
      }
    });

    test('keeps difficulty order and reward multipliers from the design', () async {
      final catalog = await loadBundledCatalog();

      expect(catalog.difficulties.map((d) => d.id), ['easy', 'normal', 'hard', 'nightmare']);
      expect(catalog.difficulties.map((d) => d.rewardMultiplier), [0.8, 1.0, 1.5, 2.2]);
      expect(catalog.defaultDifficulty.id, 'normal');
      expect(catalog.rules.regularUnitsPerEra, 5);
      expect(catalog.difficulties.map((d) => d.aiMaxEraLead), [1, 1, 1, 2]);
    });

    test('grows income and defense scaling with the eras, as unit costs and armour grow', () async {
      final catalog = await loadBundledCatalog();
      final eras = catalog.erasOf(catalog.findRealm('mortal_realm')!);

      expect(eras.map((e) => e.defenseScaling), [50, 80, 128, 205, 328, 524, 839]);
      expect(eras.map((e) => e.passiveGoldPerSecond), [3, 7, 12, 20, 34, 55, 89]);
      for (var i = 1; i < eras.length; i++) {
        final growth = eras[i].defenseScaling / eras[i - 1].defenseScaling;
        expect(growth, closeTo(1.6, 0.02), reason: 'era ${eras[i].order} keeps the x1.6 step of base HP');
      }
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
    Map<String, dynamic> item(String path, String key, int index) => list(path, key)[index] as Map<String, dynamic>;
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

    test('rejects an era ability that costs a whole era of XP or more', () async {
      item(ConfigPaths.abilities, 'abilities', 0)['xpCost'] = 1000;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains('Ability "volcanic_hail" costs 1000 XP, which must be below the 1000 XP its era needs to evolve'),
      );
    });

    test('rejects a secondary-motion spring that cannot work', () async {
      final parts =
          (files[ConfigPaths.animations]!['secondary'] as Map<String, dynamic>)['parts'] as Map<String, dynamic>;
      (parts['head'] as Map<String, dynamic>)['follow'] = 2;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'animations.json secondary part "head" needs a positive frequency, a damping and max of at least 0, '
          'and a follow between 0 and 1',
        ),
      );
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
        contains(
          'Skill "tower_archers" is a volley and needs a positive interval, range and damage, and a count of at least 1',
        ),
      );
    });

    test('rejects an airdrop that lands a unit of another era', () async {
      byId(ConfigPaths.abilities, 'abilities', 'airborne_drop')['unitId'] = 'sapper';

      final error = await loadExpectingError();

      expect(
        error.details,
        contains('Ability "airborne_drop" drops "sapper", which must be a regular unit of era "mortal_era06"'),
      );
    });

    test('rejects an eruption that burns without a duration', () async {
      byId(ConfigPaths.abilities, 'abilities', 'magma_eruption')['burnSeconds'] = 0;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'Ability "magma_eruption" is an eruption and needs a positive radius and length, a knockback of at least 0, '
          'and burnDps and burnSeconds both positive or both 0',
        ),
      );
    });

    test('rejects a tide without waves', () async {
      byId(ConfigPaths.abilities, 'abilities', 'vong_xuyen_tide')['count'] = 0;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'Ability "vong_xuyen_tide" is a tide and needs a positive speed, at least one wave, and a knockback and '
          'stunSeconds of at least 0',
        ),
      );
    });

    test('rejects a reassemble that brings back more than full HP, and a lifesteal above 1', () async {
      byId(ConfigPaths.skills, 'skills', 'reassemble')['amount'] = 1.5;
      byId(ConfigPaths.skills, 'skills', 'devour_soul')['lifesteal'] = 2;

      final error = await loadExpectingError();

      expect(
        error.details,
        containsAll([
          'Skill "reassemble" is a reassemble and needs a positive delay and an amount in (0, 1]',
          'Skill "devour_soul" needs a lifesteal in [0, 1]',
        ]),
      );
    });

    test('rejects a salvo turret that fires a single shot', () async {
      byId(ConfigPaths.turrets, 'turrets', 'rocket_battery')['salvoCount'] = 1;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'Turret "rocket_battery" uses salvo mode and needs salvoCount of at least 2 and a positive splashRadius',
        ),
      );
    });

    test('needs a duration for suppressive fire', () async {
      byId(ConfigPaths.skills, 'skills', 'suppressive_fire').remove('suppressSeconds');

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'Skill "suppressive_fire" needs a suppress in [0, 1), with suppressSeconds exactly when suppress is set',
        ),
      );
    });

    test('needs exactly one main battle per playable realm, starting in era 1', () async {
      byId(ConfigPaths.stages, 'stages', 'mortal_match')['playerStartEra'] = 2;
      byId(ConfigPaths.stages, 'stages', 'mortal_stage01')['mode'] = 'match';

      final error = await loadExpectingError();

      expect(error.details, contains('Stage "mortal_match" is a main battle, so both sides must start in era 1'));
      expect(
        error.details,
        contains('Playable realm "mortal_realm" needs exactly one main battle (stage mode "match"), found 2'),
      );
    });

    test('rejects a chain turret that cannot jump', () async {
      byId(ConfigPaths.turrets, 'turrets', 'tesla_coil')['chainRange'] = 0;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains(
          'Turret "tesla_coil" uses chain mode and needs chainCount of at least 1, a positive chainRange and a chainFalloff in (0, 1]',
        ),
      );
    });

    test('rejects a barrier that never refills and a target lock without a duration', () async {
      byId(ConfigPaths.skills, 'skills', 'energy_barrier')['delay'] = 0;
      byId(ConfigPaths.skills, 'skills', 'target_lock').remove('exposeSeconds');

      final error = await loadExpectingError();

      expect(error.details, contains('Skill "energy_barrier" is a barrier and needs a positive amount and delay'));
      expect(
        error.details,
        contains('Skill "target_lock" needs exposeSeconds exactly when expose is set, and no negative jamSeconds'),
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

    test('needs a positive defense scaling and no negative income in every era', () async {
      byId(ConfigPaths.eras, 'eras', 'mortal_era03')['defenseScaling'] = 0;
      byId(ConfigPaths.eras, 'eras', 'mortal_era04')['passiveGoldPerSecond'] = -1;

      final error = await loadExpectingError();

      expect(error.details, contains('Era "mortal_era03" needs a positive defenseScaling'));
      expect(error.details, contains('Era "mortal_era04" must not have a negative passiveGoldPerSecond'));
    });

    test('lets the AI lead by at least one era', () async {
      item(ConfigPaths.difficulties, 'difficulties', 1)['aiMaxEraLead'] = 0;

      final error = await loadExpectingError();

      expect(
        error.details,
        contains('Difficulty "normal": aiMaxEraLead must be at least 1, the AI always evolves first'),
      );
    });

    test('keeps the AI saving chance between 0 and 1', () async {
      byId(ConfigPaths.aiProfiles, 'profiles', 'balanced')['superSaveChance'] = 2;
      byId(ConfigPaths.aiProfiles, 'profiles', 'rusher')['saveMinArmy'] = -1;

      final error = await loadExpectingError();

      expect(error.details, contains('AI profile "balanced": superSaveChance must be between 0 and 1'));
      expect(error.details, contains('AI profile "rusher": saveMinArmy must not be negative'));
    });

    test('requires every AI profile a stage can use', () async {
      list(ConfigPaths.aiProfiles, 'profiles').removeWhere((p) => (p as Map)['id'] == 'rusher');

      final error = await loadExpectingError();

      expect(error.details, contains('ai_profiles.json has no "rusher" profile'));
    });
  });
}
