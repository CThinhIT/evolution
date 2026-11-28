import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/models/skill_config.dart';
import 'package:project_evolution/features/battle/domain/entities/status_effects.dart';
import 'package:project_evolution/features/battle/domain/entities/unit_skills.dart';

import '../../../helpers/test_catalog.dart';

void main() {
  group('StatusEffects', () {
    test('a stun wears off, and immune units ignore it', () {
      final status = StatusEffects();
      expect(status.stun(0.6), isTrue);
      status.tick(0.5);
      expect(status.stunned, isTrue);
      status.tick(0.2);
      expect(status.stunned, isFalse);

      final immune = StatusEffects(ccImmune: true);
      expect(immune.stun(5), isFalse);
      expect(immune.stunned, isFalse);
    });

    test('a burn deals its damage in half-second chunks', () {
      final status = StatusEffects()..burn(6, 3);
      var total = 0;
      var chunks = 0;
      for (var t = 0.0; t < 4; t += 1 / 30) {
        final damage = status.tick(1 / 30);
        if (damage > 0) chunks++;
        total += damage;
      }
      expect(total, 18);
      expect(chunks, 6);
      expect(status.burning, isFalse);
    });

    test('a ready block stops one projectile, then needs its cooldown', () {
      final status = StatusEffects(blockInterval: 3);
      expect(status.mitigate(40, ranged: false), 40, reason: 'melee is never blocked');
      expect(status.mitigate(40, ranged: true), -1);
      expect(status.mitigate(40, ranged: true), 40);
      status.tick(3);
      expect(status.mitigate(40, ranged: true), -1);
    });

    test('ranged reduction and guard cut damage, the shield soaks the rest', () {
      final bronze = StatusEffects(rangedReduction: 0.3);
      expect(bronze.mitigate(100, ranged: true), 70);
      expect(bronze.mitigate(100, ranged: false), 100);

      final guarded = StatusEffects()..guard(0.4, 4);
      expect(guarded.mitigate(100, ranged: false), 60);
      expect(guarded.mitigate(1, ranged: false), 1, reason: 'never below 1');

      final shielded = StatusEffects()..addShield(60);
      expect(shielded.mitigate(45, ranged: false), 0);
      expect(shielded.shield, 15);
      expect(shielded.mitigate(45, ranged: false), 30);
      expect(shielded.shield, 0);
    });

    test('war drums and a frenzy add up to faster attacks', () {
      final status = StatusEffects()..rally(0.3, 4);
      expect(status.attackSpeedMultiplier, closeTo(1.3, 1e-9));
      status.frenzyBonus = 0.5;
      expect(status.attackSpeedMultiplier, closeTo(1.8, 1e-9));
      status.tick(4.01);
      expect(status.attackSpeedMultiplier, closeTo(1.5, 1e-9));
    });

    test('plating takes a flat share off every hit, after guard, never below 1', () {
      final plated = StatusEffects(plating: 30)..guard(0.5, 4);
      expect(plated.mitigate(100, ranged: false), 20);
      expect(plated.mitigate(40, ranged: false), 1);
    });

    test('suppression slows attacks without stacking, never below a fifth', () {
      final status = StatusEffects()
        ..suppress(0.25, 1.5)
        ..suppress(0.1, 1);
      expect(status.suppressed, isTrue);
      expect(status.attackSpeedMultiplier, closeTo(0.75, 1e-9));
      status.suppress(0.95, 1);
      expect(status.attackSpeedMultiplier, closeTo(StatusEffects.minAttackSpeed, 1e-9));
      status.tick(1.6);
      expect(status.suppressed, isFalse);
      expect(status.attackSpeedMultiplier, 1);
    });

    test('smoke cover cuts shots only, and a hovering unit shrugs off blows', () {
      final smoke = StatusEffects()..cover(0.4, 5);
      expect(smoke.mitigate(100, ranged: true), 60);
      expect(smoke.mitigate(100, ranged: false), 100);
      smoke.tick(5.1);
      expect(smoke.covered, isFalse);
      expect(smoke.mitigate(100, ranged: true), 100);

      final hovering = StatusEffects(airborne: true, meleeReduction: 0.5);
      expect(hovering.mitigate(100, ranged: false), 50);
      expect(hovering.mitigate(100, ranged: true), 100);
    });

    test('a target lock makes every hit land harder; an EMP jams all but the immune', () {
      final status = StatusEffects()..expose(0.2, 4);
      expect(status.mitigate(100, ranged: false), 120);
      expect(status.mitigate(100, ranged: true), 120);
      expect(status.jam(3), isTrue);
      expect(status.jammed, isTrue);
      status.tick(4.1);
      expect(status.exposed, isFalse);
      expect(status.jammed, isFalse);
      expect(StatusEffects(ccImmune: true).jam(3), isFalse);
    });

    test('remembers how long it has been since the last hit', () {
      final status = StatusEffects();
      expect(status.sinceHit, double.infinity);
      status.mitigate(10, ranged: false);
      expect(status.sinceHit, 0);
      status.tick(2.5);
      expect(status.sinceHit, closeTo(2.5, 1e-9));
    });

    test('regeneration heals in whole points and stops when it runs out', () {
      final status = StatusEffects()..regen(35, 2);
      var healed = 0;
      for (var t = 0.0; t < 3; t += 1 / 30) {
        status.tick(1 / 30);
        healed += status.takeHealing();
      }
      expect(healed, inInclusiveRange(69, 70));
      expect(status.regenerating, isFalse);
    });

    test('buffs raise damage and speed while they last', () {
      final status = StatusEffects()
        ..boostDamage(0.2, 6)
        ..hasten(0.2, 3);
      expect(status.damageMultiplier, closeTo(1.2, 1e-9));
      expect(status.speedMultiplier, closeTo(1.2, 1e-9));
      status.tick(3.01);
      expect(status.speedMultiplier, 1);
      expect(status.damageMultiplier, closeTo(1.2, 1e-9));
      status.tick(3);
      expect(status.damageMultiplier, 1);
    });
  });

  group('UnitSkills', () {
    late GameCatalog catalog;

    setUpAll(() async => catalog = await loadBundledCatalog());

    UnitSkills skillsOf(String unitId) => UnitSkills(catalog.skillsOf(catalog.findUnit(unitId)!));

    test('every unit of the designed eras has its skills from the design', () {
      final ids = {for (final unit in catalog.units) unit.id: catalog.skillsOf(unit).map((s) => s.localName).toList()};
      expect(ids['stone_warrior'], ['Đập Đá']);
      expect(ids['mammoth_king'], ['Dậm Đất', 'Tiếng Gầm Cổ Đại']);
      expect(ids['bronze_colossus'], ['Tia Mặt Trời', 'Thân Đồng']);
      expect(ids.values.every((skills) => skills.isNotEmpty), isTrue);
    });

    test('an every-4th strike fires on attacks 4 and 8 only', () {
      final skills = skillsOf('stone_warrior');
      final bonus = StrikeBonus();
      final fired = <int>[];
      for (var attack = 1; attack <= 8; attack++) {
        skills.nextAttack(bonus);
        if (bonus.triggered) fired.add(attack);
      }
      expect(fired, [4, 8]);
      skills.nextAttack(bonus);
      expect(bonus.stunSeconds, 0, reason: 'the bonus is reset between attacks');
    });

    test('an opening strike fires once', () {
      final skills = skillsOf('war_chariot');
      final bonus = StrikeBonus();
      skills.nextAttack(bonus);
      expect(bonus.damageMultiplier, 2);
      expect(bonus.knockback, 60);
      skills.nextAttack(bonus);
      expect(bonus.triggered, isFalse);
      expect(bonus.damageMultiplier, 1);
    });

    test('passive skills set up the unit status', () {
      final colossus = skillsOf('bronze_colossus').createStatus();
      expect(colossus.ccImmune, isTrue);
      expect(colossus.rangedReduction, closeTo(0.3, 1e-9));
      expect(skillsOf('bastion_guard').createStatus().blockInterval, 3);
      expect(skillsOf('wild_beast').killHasteSkill?.kind, SkillKind.strike);
      final gunship = skillsOf('gunship').createStatus();
      expect(gunship.airborne, isTrue);
      expect(gunship.meleeReduction, closeTo(0.5, 1e-9));
    });

    test('a deflector and an EMP strike come from their skills', () {
      expect(skillsOf('mech_walker').rangedReflect, closeTo(0.3, 1e-9));
      expect(skillsOf('mech_walker').thornsReflect, 0);
      final bonus = StrikeBonus();
      skillsOf('hover_bike').nextAttack(bonus);
      expect(bonus.jamSeconds, 3);
      expect(bonus.damageMultiplier, closeTo(1.8, 1e-9));
    });

    test('suppressive fire rides on every shot', () {
      final skills = skillsOf('machine_gunner');
      final bonus = StrikeBonus();
      for (var shot = 0; shot < 3; shot++) {
        skills.nextAttack(bonus);
        expect(bonus.suppress, closeTo(0.25, 1e-9));
        expect(bonus.suppressSeconds, 1.5);
      }
    });
  });
}
