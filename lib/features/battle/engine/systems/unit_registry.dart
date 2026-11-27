import '../../domain/entities/battle_side.dart';
import '../entities/unit_component.dart';

/// Living units per side. Dead units are removed at once so nothing targets
/// them, while their component stays in the world to play the death fade.
class UnitRegistry {
  final Map<BattleSide, List<UnitComponent>> _units = {
    BattleSide.player: <UnitComponent>[],
    BattleSide.enemy: <UnitComponent>[],
  };

  /// Living units of [side]. After [sortByProgress], the first one is the
  /// furthest forward.
  List<UnitComponent> aliveOf(BattleSide side) => _units[side]!;

  void add(UnitComponent unit) => _units[unit.side]!.add(unit);

  void remove(UnitComponent unit) => _units[unit.side]!.remove(unit);

  int count(BattleSide side) => _units[side]!.length;

  int countOf(BattleSide side, String unitId) {
    var count = 0;
    for (final unit in _units[side]!) {
      if (unit.config.id == unitId) count++;
    }
    return count;
  }

  /// Orders each side from frontline to rear.
  void sortByProgress() {
    _units[BattleSide.player]!.sort(_playerOrder);
    _units[BattleSide.enemy]!.sort(_enemyOrder);
  }

  /// The unit furthest forward on [side], i.e. the first one its opponents meet.
  UnitComponent? frontline(BattleSide side) {
    final units = _units[side]!;
    return units.isEmpty ? null : units.first;
  }

  static int _playerOrder(UnitComponent a, UnitComponent b) => b.x.compareTo(a.x);
  static int _enemyOrder(UnitComponent a, UnitComponent b) => a.x.compareTo(b.x);
}
