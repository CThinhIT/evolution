import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/ui_scale.dart';
import '../shared/widgets/game_backdrop.dart';
import '../shared/widgets/game_panel.dart';
import 'theme/app_text_styles.dart';
import 'theme/app_theme.dart';

/// Shown instead of the game when the bundled config cannot be loaded.
class BootFailureApp extends StatelessWidget {
  const BootFailureApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: Builder(
        builder: (context) {
          final scale = context.uiScale;
          return Scaffold(
            body: GameBackdrop(
              child: SafeArea(
                minimum: EdgeInsets.all(20 * scale),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 620 * scale),
                    child: GamePanel(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppStrings.bootErrorTitle, style: AppTextStyles.panelTitle(scale)),
                            SizedBox(height: 8 * scale),
                            Text(AppStrings.bootErrorBody, style: AppTextStyles.body(scale)),
                            SizedBox(height: 12 * scale),
                            SelectableText(
                              '$error',
                              style: AppTextStyles.body(scale).copyWith(fontFamily: 'monospace', fontSize: 12 * scale),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
