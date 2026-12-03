import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/features/battle/domain/services/damage_calculator.dart';

void main() {
  const calculator = DamageCalculator(minimumDamage: 1);

  test('deals full damage against zero defense', () {
    expect(calculator.compute(attack: 18, defense: 0, defenseScaling: 50), 18);
  });

  test('halves damage when defense equals the scaling constant', () {
    expect(calculator.compute(attack: 20, defense: 50, defenseScaling: 50), 10);
  });

  test('reduces damage smoothly with defense', () {
    // 18 × 50 / 58 = 15.5 → 16
    expect(calculator.compute(attack: 18, defense: 8, defenseScaling: 50), 16);
    // 60 × 50 / 72 = 41.7 → 42
    expect(calculator.compute(attack: 60, defense: 22, defenseScaling: 50), 42);
  });

  test('never goes below the minimum damage', () {
    expect(calculator.compute(attack: 1, defense: 1000, defenseScaling: 50), 1);
  });

  test('treats negative defense as zero', () {
    expect(calculator.compute(attack: 10, defense: -20, defenseScaling: 50), 10);
  });

  test("uses the target's own scaling, so defense weighs the same in every era", () {
    // Era 01 melee vs era 01 melee: 18 × 50 / (50 + 8) = 15.5 → 16 (86%).
    // Era 07 melee vs era 07 melee: 365 × 839 / (839 + 150) = 309.6 → 310 (85%).
    expect(calculator.compute(attack: 365, defense: 150, defenseScaling: 839), 310);
    // With the era 01 scaling the same armour would stop three quarters.
    expect(calculator.compute(attack: 365, defense: 150, defenseScaling: 50), 91);
  });

  test('deals nothing when attack is zero', () {
    expect(calculator.compute(attack: 0, defense: 0, defenseScaling: 50), 0);
  });
}
