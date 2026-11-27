import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/features/battle/domain/services/damage_calculator.dart';

void main() {
  const calculator = DamageCalculator(defenseScaling: 50, minimumDamage: 1);

  test('deals full damage against zero defense', () {
    expect(calculator.compute(attack: 18, defense: 0), 18);
  });

  test('halves damage when defense equals the scaling constant', () {
    expect(calculator.compute(attack: 20, defense: 50), 10);
  });

  test('reduces damage smoothly with defense', () {
    // 18 × 50 / 58 = 15.5 → 16
    expect(calculator.compute(attack: 18, defense: 8), 16);
    // 60 × 50 / 72 = 41.7 → 42
    expect(calculator.compute(attack: 60, defense: 22), 42);
  });

  test('never goes below the minimum damage', () {
    expect(calculator.compute(attack: 1, defense: 1000), 1);
  });

  test('treats negative defense as zero', () {
    expect(calculator.compute(attack: 10, defense: -20), 10);
  });

  test('deals nothing when attack is zero', () {
    expect(calculator.compute(attack: 0, defense: 0), 0);
  });
}
