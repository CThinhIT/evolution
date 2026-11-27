import 'package:flutter/material.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/game_palette.dart';
import '../../../core/utils/ui_scale.dart';
import '../../../data/config/game_catalog.dart';
import '../../../data/config/models/realm_config.dart';
import '../../../data/config/models/stage_config.dart';
import '../../../shared/widgets/game_button.dart';
import '../../../shared/widgets/game_panel.dart';
import '../../../shared/widgets/screen_frame.dart';

/// Stages of a realm, side by side. Difficulty selection and unlocking come
/// with the progression phase; every stage plays at the default difficulty.
class StageSelectScreen extends StatelessWidget {
  const StageSelectScreen({super.key, required this.catalog, required this.realm});

  final GameCatalog catalog;
  final RealmConfig realm;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final stages = catalog.stagesOf(realm);
    return ScreenFrame(
      title: '${AppStrings.chooseStage} · ${realm.name}',
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(bottom: 8 * scale),
        itemCount: stages.length,
        separatorBuilder: (_, _) => SizedBox(width: 16 * scale),
        itemBuilder: (context, index) => SizedBox(
          width: 330 * scale,
          child: _StageCard(stage: stages[index], catalog: catalog, realm: realm),
        ),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage, required this.catalog, required this.realm});

  final StageConfig stage;
  final GameCatalog catalog;
  final RealmConfig realm;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final eras = catalog.erasOf(realm);
    final era = eras[(stage.playerStartEra - 1).clamp(0, eras.length - 1)];
    return GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('MÀN ${stage.order}', style: AppTextStyles.label(scale).copyWith(color: GamePalette.amberDark)),
          SizedBox(height: 4 * scale),
          Text(stage.name, style: AppTextStyles.panelTitle(scale).copyWith(fontSize: 22 * scale)),
          SizedBox(height: 6 * scale),
          Text(
            AppStrings.startsIn(AppStrings.eraLabel(era.order, era.name)),
            style: AppTextStyles.label(scale).copyWith(color: GamePalette.playerTeamDark),
          ),
          SizedBox(height: 8 * scale),
          Expanded(
            child: SingleChildScrollView(child: Text(stage.description, style: AppTextStyles.body(scale))),
          ),
          SizedBox(height: 10 * scale),
          GameButton(
            label: AppStrings.enterBattle,
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.battle,
              arguments: BattleRouteArgs(stageId: stage.id, difficultyId: catalog.defaultDifficultyId),
            ),
          ),
        ],
      ),
    );
  }
}
