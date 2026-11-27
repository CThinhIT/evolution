import '../../../../data/config/models/battle_rules_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../components/base_component.dart';
import '../entities/turret_component.dart';
import 'battle_side_state.dart';

/// Why a build action was refused; [none] means it went through.
enum BuildBlock { none, notEnoughGold, maxLevel, slotLocked, slotOccupied, slotEmpty, notInEra, unavailable }

/// Floors and turrets on a base, paid in Battle Gold.
///
/// Level 1 comes with the base. Each extra floor costs `turretSlotCosts[i]`
/// from battle_rules.json and adds one turret slot. Selling a turret refunds
/// `turretSellRefundRatio` of its price.
class BaseBuildSystem {
  BaseBuildSystem({required BattleRulesConfig rules, required this.createTurret, required this.spawn})
    : _rules = rules;

  final BattleRulesConfig _rules;
  final TurretComponent Function(TurretConfig config, BaseComponent base, int level) createTurret;
  final void Function(TurretComponent turret) spawn;

  int get maxLevels => _rules.turretSlotCosts.length;

  /// Price of the next floor, or null when the base is at full height.
  int? nextFloorCost(BaseComponent base) =>
      base.levels < maxLevels ? _rules.turretSlotCosts[base.levels] : null;

  int sellValue(TurretConfig turret) => (turret.cost * _rules.turretSellRefundRatio).floor();

  BuildBlock checkFloor(BattleSideState state, BaseComponent base) {
    final cost = nextFloorCost(base);
    if (cost == null) return BuildBlock.maxLevel;
    if (state.wallet.gold < cost) return BuildBlock.notEnoughGold;
    return BuildBlock.none;
  }

  BuildBlock buildFloor(BattleSideState state, BaseComponent base) {
    final block = checkFloor(state, base);
    if (block != BuildBlock.none) return block;
    state.wallet.trySpend(nextFloorCost(base)!);
    base.addLevel();
    return BuildBlock.none;
  }

  BuildBlock checkTurret(BattleSideState state, BaseComponent base, int level, TurretConfig turret) {
    if (!state.turrets.contains(turret)) return BuildBlock.notInEra;
    if (level < 0 || level >= base.levels) return BuildBlock.slotLocked;
    if (base.turrets[level] != null) return BuildBlock.slotOccupied;
    if (state.wallet.gold < turret.cost) return BuildBlock.notEnoughGold;
    return BuildBlock.none;
  }

  BuildBlock buildTurret(BattleSideState state, BaseComponent base, int level, TurretConfig turret) {
    final block = checkTurret(state, base, level, turret);
    if (block != BuildBlock.none) return block;
    state.wallet.trySpend(turret.cost);
    final component = createTurret(turret, base, level);
    base.turrets[level] = component;
    spawn(component);
    return BuildBlock.none;
  }

  BuildBlock sellTurret(BattleSideState state, BaseComponent base, int level) {
    if (level < 0 || level >= base.levels) return BuildBlock.slotLocked;
    final turret = base.turrets[level];
    if (turret == null) return BuildBlock.slotEmpty;
    base.turrets[level] = null;
    turret.retire();
    state.wallet.earn(sellValue(turret.config).toDouble());
    return BuildBlock.none;
  }
}
