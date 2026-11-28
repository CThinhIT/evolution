import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_side.dart';
import 'package:project_evolution/features/battle/domain/entities/combat_stats.dart';
import 'package:project_evolution/features/battle/engine/ai/unit_brain.dart';
import 'package:project_evolution/features/battle/engine/entities/combat_target.dart';

class _Dummy implements CombatTarget {
  bool alive = true;

  @override
  BattleSide get side => BattleSide.enemy;

  @override
  bool get isAlive => alive;

  @override
  double get frontX => 0;

  @override
  double get aimY => 0;

  @override
  int get defense => 0;

  @override
  double get defenseScaling => 50;

  @override
  int receiveDamage(int amount, {bool ranged = false}) => 0;
}

void main() {
  const stats = CombatStats(
    maxHp: 100,
    damage: 10,
    defense: 0,
    defenseScaling: 50,
    moveSpeed: 50,
    attackInterval: 1,
    attackRange: 30,
    attackWindup: 0.2,
  );
  late UnitBrain brain;
  late _Dummy target;

  setUp(() {
    brain = UnitBrain(stats);
    target = _Dummy();
  });

  void think(double dt, {double gap = 500, double free = double.infinity, CombatTarget? to}) =>
      brain.think(dt, target: to ?? target, gapToTarget: gap, freeSpaceAhead: free);

  test('walks toward a distant target at its move speed', () {
    think(0.1);

    expect(brain.state, UnitState.move);
    expect(brain.advance, closeTo(5, 1e-9));
    expect(brain.attackTarget, isNull);
  });

  test('stops exactly at attack range instead of overshooting', () {
    think(1, gap: 32);

    expect(brain.advance, closeTo(2, 1e-9));
  });

  test('attacks at once when in range, then waits for the cooldown', () {
    think(0.016, gap: 20);
    expect(brain.state, UnitState.attack);
    expect(brain.attackTarget, same(target));

    think(0.5, gap: 20);
    expect(brain.attackTarget, isNull);
    expect(brain.state, UnitState.attack);

    think(0.5, gap: 20);
    expect(brain.attackTarget, same(target));
  });

  test('waits idle when an ally blocks the way', () {
    think(0.1, free: 0);

    expect(brain.state, UnitState.idle);
    expect(brain.advance, 0);
  });

  test('only walks as far as the space behind the ally ahead', () {
    think(1, free: 7);

    expect(brain.advance, closeTo(7, 1e-9));
  });

  test('looks for the next target once the current one dies', () {
    think(0.016, gap: 20);
    target.alive = false;

    final next = _Dummy();
    think(0.016, gap: 200, to: next);

    expect(brain.state, UnitState.move);
  });

  test('a stunned unit neither walks nor attacks, and its attack timer waits', () {
    think(0.016, gap: 20);
    expect(brain.attackTarget, same(target));

    brain.think(0.9, target: target, gapToTarget: 20, freeSpaceAhead: double.infinity, stunned: true);
    expect(brain.state, UnitState.stunned);
    expect(brain.attackTarget, isNull);
    expect(brain.attackCooldown, closeTo(1, 1e-9), reason: 'the timer froze during the stun');

    brain.think(1, target: target, gapToTarget: 500, freeSpaceAhead: double.infinity, stunned: true);
    expect(brain.advance, 0);
  });

  test('a faster attack rate shortens the wait, but never below the swing', () {
    brain.think(0.016, target: target, gapToTarget: 20, freeSpaceAhead: double.infinity, attackSpeedMultiplier: 2);
    expect(brain.attackCooldown, closeTo(0.5, 1e-9));

    final quick = UnitBrain(stats);
    quick.think(0.016, target: target, gapToTarget: 20, freeSpaceAhead: double.infinity, attackSpeedMultiplier: 10);
    expect(quick.attackCooldown, closeTo(stats.attackWindup + 0.05, 1e-9));
  });

  test('haste makes the unit walk faster', () {
    brain.think(0.1, target: target, gapToTarget: 500, freeSpaceAhead: double.infinity, speedMultiplier: 1.2);

    expect(brain.advance, closeTo(6, 1e-9));
  });

  test('stays idle with no target and does nothing once dead', () {
    brain.think(0.1, target: null, gapToTarget: double.infinity, freeSpaceAhead: double.infinity);
    expect(brain.state, UnitState.idle);

    brain.kill();
    think(0.1, gap: 10);
    expect(brain.state, UnitState.dead);
    expect(brain.attackTarget, isNull);
    expect(brain.advance, 0);
  });
}
