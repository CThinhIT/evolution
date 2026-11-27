import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_panel.dart';
import '../../domain/entities/battle_summary.dart';

/// Victory or defeat card shown over the frozen battlefield.
class BattleResultOverlay extends StatelessWidget {
  const BattleResultOverlay({super.key, required this.summary, required this.onPlayAgain, required this.onLeave});

  final BattleSummary summary;
  final VoidCallback onPlayAgain;
  final VoidCallback onLeave;

  static String formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final won = summary.outcome == BattleOutcome.victory;
    final rows = [
      (AppStrings.statEra, summary.eraReached),
      (AppStrings.statDuration, formatDuration(summary.duration)),
      (AppStrings.statSummoned, '${summary.unitsSummoned}'),
      (AppStrings.statDefeated, '${summary.enemiesDefeated}'),
      (AppStrings.statLost, '${summary.unitsLost}'),
    ];
    return ColoredBox(
      color: GamePalette.scrim,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 520 * scale),
          child: GamePanel(
            padding: EdgeInsets.all(18 * scale),
            child: SingleChildScrollView(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (won ? AppStrings.victory : AppStrings.defeat).toUpperCase(),
                          style: AppTextStyles.screenTitle(scale).copyWith(
                            fontSize: 30 * scale,
                            color: won ? GamePalette.amberLight : GamePalette.enemyTeamLight,
                          ),
                        ),
                        SizedBox(height: 4 * scale),
                        Text(won ? AppStrings.victoryBody : AppStrings.defeatBody, style: AppTextStyles.body(scale)),
                        SizedBox(height: 10 * scale),
                        for (final (label, value) in rows)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 2 * scale),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body(scale),
                                  ),
                                ),
                                SizedBox(width: 8 * scale),
                                Flexible(
                                  child: Text(
                                    value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.label(scale).copyWith(
                                      fontSize: 15 * scale,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 18 * scale),
                  SizedBox(
                    width: 190 * scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GameButton(label: AppStrings.playAgain, icon: Icons.replay_rounded, onPressed: onPlayAgain),
                        SizedBox(height: 12 * scale),
                        GameButton(
                          label: AppStrings.backToMenu,
                          icon: Icons.home_rounded,
                          tone: GameButtonTone.neutral,
                          onPressed: onLeave,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
