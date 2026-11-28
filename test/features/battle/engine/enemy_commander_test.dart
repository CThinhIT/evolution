import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/ai_profile_config.dart';
import 'package:project_evolution/data/config/models/stage_config.dart';
import 'package:project_evolution/data/config/models/unit_config.dart';
import 'package:project_evolution/features/battle/domain/services/summon_policy.dart';
import 'package:project_evolution/features/battle/engine/ai/enemy_commander.dart';

import '../../../helpers/test_catalog.dart';

/// A battle the commander can act on, reduced to gold and head counts.
class _FakeHooks implements EnemyCommandHooks {
  _FakeHooks(this.roster);

  @override
  final List<UnitConfig> roster;

  int gold = 0;
  int army = 0;
  int threats = 0;
  bool ready = false;
  final summoned = <String>[];
  var abilityUses = 0;
  var builds = 0;

  @override
  SummonBlock check(UnitConfig unit) => gold >= unit.summonCost ? SummonBlock.none : SummonBlock.notEnoughGold;

  @override
  SummonBlock summon(UnitConfig unit) {
    final block = check(unit);
    if (block == SummonBlock.none) {
      gold -= unit.summonCost;
      army += 1;
      summoned.add(unit.id);
    }
    return block;
  }

  @override
  bool tryEvolve() => false;

  @override
  bool get abilityReady => ready;

  @override
  bool useAbility() {
    abilityUses += 1;
    ready = false;
    return true;
  }

  @override
  int threatsWithin(double range) => threats;

  @override
  int get armySize => army;

  @override
  bool tryBuild() {
    builds += 1;
    return true;
  }
}

void main() {
  late GameCatalog catalog;
  late List<UnitConfig> roster;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    roster = catalog.rosterOf(catalog.findEra('mortal_era01')!);
  });

  EnemyCommander commander(_FakeHooks hooks, {double superChance = 0, double superSaveChance = 0}) => EnemyCommander(
    profile: AiProfileConfig(
      profile: AiProfile.balanced,
      buildChance: 0,
      superChance: superChance,
      superSaveChance: superSaveChance,
      saveMinArmy: 5,
      abilityMinThreats: 3,
      threatRange: 900,
      roleWeights: {for (final role in UnitRole.values) role: 1},
    ),
    decisionInterval: 2,
    random: math.Random(1),
    hooks: hooks,
  );

  group('era ability', () {
    test('fires when enough player units are close to its base', () {
      final hooks = _FakeHooks(roster)
        ..ready = true
        ..threats = 3;
      commander(hooks).decide();
      expect(hooks.abilityUses, 1);
    });

    test('holds it while fewer player units are close', () {
      final hooks = _FakeHooks(roster)
        ..ready = true
        ..threats = 2;
      commander(hooks).decide();
      expect(hooks.abilityUses, 0);
    });
  });

  group('super unit', () {
    test('saves gold for it while keeping a minimum army on the field', () {
      final hooks = _FakeHooks(roster)
        ..gold = 200
        ..army = 5;
      final ai = commander(hooks, superSaveChance: 1);

      ai.decide();
      expect(ai.saving, isTrue);
      expect(hooks.summoned, isEmpty, reason: 'five units are enough, the gold is kept');

      hooks.army = 2;
      ai.decide();
      expect(hooks.summoned, hasLength(1), reason: 'too few units: it still defends');
      expect(ai.saving, isTrue);

      hooks.gold = 900;
      ai.decide();
      expect(hooks.summoned.last, 'mammoth_king', reason: 'saved up, it calls the super unit at once');
      expect(ai.saving, isFalse);
    });

    test('never saves with a zero saving chance', () {
      final hooks = _FakeHooks(roster)
        ..gold = 200
        ..army = 5;
      final ai = commander(hooks);

      ai.decide();
      expect(ai.saving, isFalse);
      expect(hooks.summoned, hasLength(1));
    });
  });
}
