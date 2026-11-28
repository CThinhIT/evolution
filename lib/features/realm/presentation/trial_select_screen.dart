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
import '../../../shared/widgets/unit_role_style.dart';
import '../../battle/engine/game/art_library.dart';

/// The era-trial mode of a realm: one card per era, each starting both
/// sides straight in that era, with the portraits of the era's six units.
/// Difficulty selection and unlocking come with the progression phase; every
/// trial plays at the default difficulty.
class TrialSelectScreen extends StatelessWidget {
  const TrialSelectScreen({super.key, required this.catalog, required this.realm});

  final GameCatalog catalog;
  final RealmConfig realm;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final trials = catalog.trialsOf(realm);
    return ScreenFrame(
      title: '${AppStrings.modeTrial} · ${realm.name}',
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(bottom: 8 * scale),
        itemCount: trials.length,
        separatorBuilder: (_, _) => SizedBox(width: 16 * scale),
        itemBuilder: (context, index) => SizedBox(
          width: 300 * scale,
          child: _TrialCard(stage: trials[index], catalog: catalog, realm: realm),
        ),
      ),
    );
  }
}

class _TrialCard extends StatelessWidget {
  const _TrialCard({required this.stage, required this.catalog, required this.realm});

  final StageConfig stage;
  final GameCatalog catalog;
  final RealmConfig realm;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final eras = catalog.erasOf(realm);
    final era = eras[(stage.playerStartEra - 1).clamp(0, eras.length - 1)];
    final roster = catalog.rosterOf(era);
    return GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.eraLabel(era.order, era.name).toUpperCase(),
            style: AppTextStyles.label(scale).copyWith(color: GamePalette.amberDark),
          ),
          SizedBox(height: 4 * scale),
          Text(stage.name, style: AppTextStyles.panelTitle(scale).copyWith(fontSize: 22 * scale)),
          SizedBox(height: 8 * scale),
          // The description takes what it needs (at most 45% of the free
          // height, scrolling beyond that); the era's units, three to a
          // row, grow into the rest.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight * 0.45),
                    child: SingleChildScrollView(child: Text(stage.description, style: AppTextStyles.body(scale))),
                  ),
                  SizedBox(height: 8 * scale),
                  for (var start = 0; start < roster.length; start += 3)
                    Expanded(
                      child: Row(
                        children: [
                          for (final unit in roster.skip(start).take(3))
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(2 * scale),
                                child: Tooltip(
                                  message: unit.localName,
                                  child: Image.asset(
                                    ArtPaths.unitPortrait(unit),
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) =>
                                        Icon(unit.role.icon, size: 26 * scale, color: GamePalette.woodDark),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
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
