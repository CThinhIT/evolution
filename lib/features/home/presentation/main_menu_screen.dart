import 'package:flutter/material.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/game_palette.dart';
import '../../../core/utils/ui_scale.dart';
import '../../../data/config/models/stage_config.dart';
import '../../../shared/widgets/game_backdrop.dart';
import '../../../shared/widgets/game_button.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key, required this.tagline, required this.canPlay});

  /// Realm and era count, e.g. "Hạ Giới · 7 thời tiến hóa".
  final String tagline;

  /// False when no realm is playable; disables both play modes.
  final bool canPlay;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Scaffold(
      body: GameBackdrop(
        child: SafeArea(
          minimum: EdgeInsets.all(20 * scale),
          child: Row(
            children: [
              Expanded(child: _TitleBlock(tagline: tagline)),
              SizedBox(width: 24 * scale),
              SizedBox(
                width: 280 * scale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GameButton(
                      label: AppStrings.modeMatch,
                      icon: Icons.sports_martial_arts_rounded,
                      onPressed: canPlay ? () => _openRealms(context, StageMode.match) : null,
                    ),
                    SizedBox(height: 12 * scale),
                    GameButton(
                      label: AppStrings.modeTrial,
                      icon: Icons.hourglass_bottom_rounded,
                      tone: GameButtonTone.secondary,
                      onPressed: canPlay ? () => _openRealms(context, StageMode.trial) : null,
                    ),
                    SizedBox(height: 12 * scale),
                    GameButton(
                      label: AppStrings.army,
                      icon: Icons.groups_rounded,
                      tone: GameButtonTone.neutral,
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.army),
                    ),
                    SizedBox(height: 12 * scale),
                    GameButton(
                      label: AppStrings.settings,
                      icon: Icons.settings_rounded,
                      tone: GameButtonTone.neutral,
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The realm map, in the main-battle or the era-trial mode.
  void _openRealms(BuildContext context, StageMode mode) =>
      Navigator.of(context).pushNamed(AppRoutes.realms, arguments: RealmsRouteArgs(mode: mode));
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.titleTop, style: AppTextStyles.eyebrow(scale)),
        SizedBox(height: 4 * scale),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(AppStrings.titleMain, style: AppTextStyles.display(scale)),
        ),
        SizedBox(height: 14 * scale),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 8 * scale),
          decoration: BoxDecoration(
            color: GamePalette.playerTeam,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: GamePalette.ink, width: 3),
          ),
          child: Text(
            tagline,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label(scale).copyWith(fontSize: 14 * scale),
          ),
        ),
      ],
    );
  }
}
