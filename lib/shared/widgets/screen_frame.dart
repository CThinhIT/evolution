import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/ui_scale.dart';
import 'game_backdrop.dart';
import 'game_button.dart';

/// Standard layout for menu sub-screens: backdrop, safe area, a top bar with
/// a back button and title, then the content.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Scaffold(
      body: GameBackdrop(
        child: SafeArea(
          minimum: EdgeInsets.all(12 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GameIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: AppStrings.back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(width: 14 * scale),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.screenTitle(scale),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14 * scale),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
