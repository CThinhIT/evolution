import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_panel.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onLeave});

  final VoidCallback onResume;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return ColoredBox(
      color: GamePalette.scrim,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 340 * scale),
          child: GamePanel(
            padding: EdgeInsets.all(20 * scale),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.paused,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.panelTitle(scale).copyWith(fontSize: 24 * scale),
                ),
                SizedBox(height: 16 * scale),
                GameButton(label: AppStrings.resume, icon: Icons.play_arrow_rounded, onPressed: onResume),
                SizedBox(height: 12 * scale),
                GameButton(
                  label: AppStrings.leaveBattle,
                  icon: Icons.logout_rounded,
                  tone: GameButtonTone.danger,
                  onPressed: onLeave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
