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
    });
  });
}
