import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/coming_soon_view.dart';
import '../../../shared/widgets/screen_frame.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScreenFrame(
      title: AppStrings.settings,
      child: ComingSoonView(
        icon: Icons.tune_rounded,
        title: AppStrings.settingsComingTitle,
        message: AppStrings.settingsComingBody,
      ),
    );
  }
}
