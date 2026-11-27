import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';
import '../../core/theme/game_palette.dart';
import '../../core/utils/ui_scale.dart';
import 'game_panel.dart';

/// Placeholder for a screen whose feature is scheduled for a later phase.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460 * scale),
        child: GamePanel(
          padding: EdgeInsets.all(24 * scale),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44 * scale, color: GamePalette.woodDark),
              SizedBox(height: 10 * scale),
              Text(title, textAlign: TextAlign.center, style: AppTextStyles.panelTitle(scale)),
              SizedBox(height: 6 * scale),
              Text(message, textAlign: TextAlign.center, style: AppTextStyles.body(scale)),
            ],
          ),
        ),
      ),
    );
  }
}
