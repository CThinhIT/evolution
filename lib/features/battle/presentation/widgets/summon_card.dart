import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../../../shared/widgets/unit_role_style.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/services/summon_policy.dart';
import '../../engine/game/battle_hud_model.dart';
import '../../engine/game/art_library.dart';

/// One button of the summon bar: portrait, name, cost, and a dark curtain
/// that drops as the cooldown runs out. A [compact] card drops the name and
/// shrinks, so the bar covers less of the field. Rebuilds only when
/// [status] changes.
class SummonCard extends StatelessWidget {
  const SummonCard({
    super.key,
    required this.unit,
    required this.side,
    required this.status,
    required this.onTap,
    this.compact = false,
  });

  final UnitConfig unit;
  final BattleSide side;
  final ValueListenable<SummonSlotStatus> status;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final radius = BorderRadius.circular(12 * scale);
    return ValueListenableBuilder<SummonSlotStatus>(
      valueListenable: status,
      builder: (context, slot, _) {
        final ready = slot.block == SummonBlock.none;
        final tooPoor = slot.block == SummonBlock.notEnoughGold;
        return Semantics(
          button: true,
          enabled: ready,
          label: AppStrings.summonTooltip(unit.name, unit.summonCost),
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: (compact ? 60 : 92) * scale,
              decoration: BoxDecoration(
                color: unit.isSuper ? GamePalette.amberLight : GamePalette.parchment,
                borderRadius: radius,
                border: Border.all(color: ready ? GamePalette.ink : GamePalette.disabledDark, width: 3),
                boxShadow: ready ? [BoxShadow(color: GamePalette.ink, offset: Offset(0, 4 * scale))] : null,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        4 * scale,
                        (compact ? 3 : 4) * scale,
                        4 * scale,
                        (compact ? 2 : 5) * scale,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: (compact ? 30 : 46) * scale,
                            child: Image.asset(
                              ArtPaths.unitPortrait(unit),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) =>
                                  Icon(unit.role.icon, size: 30 * scale, color: GamePalette.woodDark),
                            ),
                          ),
                          if (!compact)
                            Text(
                              unit.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label(scale).copyWith(fontSize: 10 * scale),
                            ),
                          Text(
                            '${unit.summonCost}',
                            style: AppTextStyles.label(scale).copyWith(
                              fontSize: (compact ? 12 : 13) * scale,
                              height: compact ? 1.1 : null,
                              color: tooPoor ? GamePalette.enemyTeamDark : GamePalette.amberDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!ready) Positioned.fill(child: ColoredBox(color: GamePalette.ink.withValues(alpha: 0.25))),
                    if (slot.cooldown > 0)
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: slot.cooldown,
                            widthFactor: 1,
                            child: ColoredBox(color: GamePalette.ink.withValues(alpha: 0.45)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
