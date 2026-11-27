import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_panel.dart';
import '../../engine/game/art_library.dart';
import '../../engine/game/base_build_controller.dart';
import '../../engine/game/battle_hud_model.dart';

/// Lets the player add floors to the base and put a turret on each floor.
/// The game keeps running while it is open, as in the rest of the HUD.
class BuildPanel extends StatelessWidget {
  const BuildPanel({
    super.key,
    required this.controller,
    required this.hud,
    required this.onClose,
  });

  final BaseBuildController controller;
  final BattleHudModel hud;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return ListenableBuilder(
      listenable: Listenable.merge([hud.gold, hud.baseRevision]),
      builder: (context, _) {
        final gold = hud.gold.value;
        final levels = controller.baseLevels;
        final nextCost = controller.nextFloorCost;
        return GamePanel(
          padding: EdgeInsets.all(12 * scale),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.fort_rounded, size: 22 * scale, color: GamePalette.woodDark),
                  SizedBox(width: 8 * scale),
                  Expanded(
                    child: Text(
                      '${AppStrings.build} · ${controller.baseName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.panelTitle(scale),
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.close,
                    onPressed: onClose,
                    icon: Icon(Icons.close_rounded, color: GamePalette.ink, size: 24 * scale),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (nextCost != null)
                        _FloorButton(level: levels + 1, cost: nextCost, gold: gold, onBuild: controller.buildFloor)
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 6 * scale),
                          child: Text(AppStrings.maxHeight, style: AppTextStyles.body(scale)),
                        ),
                      for (var level = levels - 1; level >= 0; level--)
                        _LevelRow(level: level, controller: controller, gold: gold),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloorButton extends StatelessWidget {
  const _FloorButton({required this.level, required this.cost, required this.gold, required this.onBuild});

  final int level;
  final int cost;
  final int gold;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Padding(
      padding: EdgeInsets.only(bottom: 8 * scale),
      child: GameButton(
        label: '${AppStrings.buildFloor(level)} · $cost',
        icon: Icons.add_home_work_rounded,
        tone: GameButtonTone.secondary,
        onPressed: gold >= cost ? onBuild : null,
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.controller, required this.gold});

  final int level;
  final BaseBuildController controller;
  final int gold;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final turret = controller.turretAt(level);
    return Container(
      margin: EdgeInsets.only(bottom: 8 * scale),
      padding: EdgeInsets.all(8 * scale),
      decoration: BoxDecoration(
        color: GamePalette.bone,
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: GamePalette.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.levelLabel(level + 1), style: AppTextStyles.label(scale)),
          SizedBox(height: 6 * scale),
          if (turret != null)
            Row(
              children: [
                _TurretPortrait(turret: turret, size: 48 * scale),
                SizedBox(width: 8 * scale),
                Expanded(child: _TurretText(turret: turret)),
                SizedBox(width: 8 * scale),
                SizedBox(
                  width: 150 * scale,
                  child: GameButton(
                    label: AppStrings.sellFor(controller.sellValue(turret)),
                    tone: GameButtonTone.danger,
                    onPressed: () => controller.sellTurret(level),
                  ),
                ),
              ],
            )
          else ...[
            Text(AppStrings.emptySlot, style: AppTextStyles.body(scale).copyWith(fontSize: 12 * scale)),
            SizedBox(height: 6 * scale),
            Row(
              children: [
                for (final option in controller.turretOptions)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3 * scale),
                      child: _TurretOption(
                        turret: option,
                        affordable: gold >= option.cost,
                        onTap: () => controller.buildTurret(level, option),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TurretOption extends StatelessWidget {
  const _TurretOption({required this.turret, required this.affordable, required this.onTap});

  final TurretConfig turret;
  final bool affordable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Semantics(
      button: true,
      enabled: affordable,
      label: '${turret.localName} · ${turret.cost}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: affordable ? onTap : null,
        child: Opacity(
          opacity: affordable ? 1 : 0.5,
          child: Container(
            padding: EdgeInsets.all(4 * scale),
            decoration: BoxDecoration(
              color: GamePalette.parchment,
              borderRadius: BorderRadius.circular(10 * scale),
              border: Border.all(color: GamePalette.ink, width: 2),
            ),
            child: Column(
              children: [
                _TurretPortrait(turret: turret, size: 44 * scale),
                Text(
                  turret.localName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label(scale).copyWith(fontSize: 11 * scale),
                ),
                Text(
                  '${turret.cost}',
                  style: AppTextStyles.label(scale).copyWith(
                    fontSize: 12 * scale,
                    color: affordable ? GamePalette.amberDark : GamePalette.enemyTeamDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TurretText extends StatelessWidget {
  const _TurretText({required this.turret});

  final TurretConfig turret;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final stats = turret.mode == TurretMode.beam
        ? AppStrings.beamStats(turret.damage, turret.range)
        : AppStrings.turretStats(turret.damage, 1 / turret.fireInterval, turret.range);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(turret.localName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.label(scale)),
        Text(
          stats,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body(scale).copyWith(fontSize: 11 * scale),
        ),
      ],
    );
  }
}

class _TurretPortrait extends StatelessWidget {
  const _TurretPortrait({required this.turret, required this.size});

  final TurretConfig turret;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Image.asset(
      ArtPaths.turretPortrait(turret),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(Icons.gps_fixed_rounded, size: size * 0.7, color: GamePalette.woodDark),
    ),
  );
}
