import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../domain/services/era_progression.dart';
import '../../engine/game/battle_hud_model.dart';

/// Current era, XP towards the next one and the Evolve button.
class EraPanel extends StatelessWidget {
  const EraPanel({super.key, required this.status, required this.onEvolve});

  final ValueListenable<EraStatus> status;
  final VoidCallback onEvolve;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return ValueListenableBuilder<EraStatus>(
      valueListenable: status,
      builder: (context, era, _) {
        final needed = era.needed;
        final ready = era.block == EvolveBlock.none;
        final progress = needed == null || needed == 0 ? 1.0 : (era.xp / needed).clamp(0.0, 1.0);
        final caption = switch (era.block) {
          EvolveBlock.finalEra => AppStrings.finalEra,
          EvolveBlock.nextNotDesigned => AppStrings.nextEraLocked,
          _ => needed == null ? '' : AppStrings.xpProgress(era.xp, needed),
        };
        return Container(
          padding: EdgeInsets.fromLTRB(12 * scale, 6 * scale, 6 * scale, 6 * scale),
          decoration: BoxDecoration(
            color: GamePalette.amber,
            borderRadius: BorderRadius.circular(14 * scale),
            border: Border.all(color: GamePalette.ink, width: 3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.eraLabel(era.era.order, era.era.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label(scale).copyWith(fontSize: 13 * scale),
                    ),
                    SizedBox(height: 4 * scale),
                    SizedBox(
                      width: 150 * scale,
                      height: 10 * scale,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: GamePalette.ink,
                          borderRadius: BorderRadius.circular(6 * scale),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: ready ? GamePalette.amberLight : GamePalette.playerTeamLight,
                                  borderRadius: BorderRadius.circular(4 * scale),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    Text(
                      caption,
                      style: AppTextStyles.label(scale).copyWith(
                        fontSize: 10 * scale,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8 * scale),
              _EvolveButton(ready: ready, onPressed: onEvolve),
            ],
          ),
        );
      },
    );
  }
}

class _EvolveButton extends StatelessWidget {
  const _EvolveButton({required this.ready, required this.onPressed});

  final bool ready;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Semantics(
      button: true,
      enabled: ready,
      label: AppStrings.evolve,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: ready ? onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 8 * scale),
          decoration: BoxDecoration(
            color: ready ? GamePalette.playerTeam : GamePalette.disabled,
            borderRadius: BorderRadius.circular(10 * scale),
            border: Border.all(color: GamePalette.ink, width: 2.5),
            boxShadow: ready ? [BoxShadow(color: GamePalette.amberLight, blurRadius: 10 * scale)] : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.keyboard_double_arrow_up_rounded, size: 18 * scale, color: GamePalette.ink),
              SizedBox(width: 2 * scale),
              Text(AppStrings.evolve.toUpperCase(), style: AppTextStyles.label(scale).copyWith(fontSize: 12 * scale)),
            ],
          ),
        ),
      ),
    );
  }
}
