import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../domain/entities/battle_setup.dart';
import '../../domain/entities/battle_side.dart';
import '../../engine/game/battle_hud_model.dart';
import 'ability_button.dart';
import 'era_panel.dart';
import 'summon_card.dart';

/// Flutter overlay on top of the battlefield. Empty areas let touches through
/// to the game so the field can still be dragged.
class BattleHud extends StatelessWidget {
  const BattleHud({
    super.key,
    required this.setup,
    required this.hud,
    required this.onSummon,
    required this.onPause,
    required this.onToggleBuild,
    required this.onEvolve,
    required this.onAbility,
  });

  final BattleSetup setup;
  final BattleHudModel hud;
  final void Function(UnitConfig unit) onSummon;
  final VoidCallback onPause;
  final VoidCallback onToggleBuild;
  final VoidCallback onEvolve;
  final VoidCallback onAbility;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Padding(
      padding: EdgeInsets.all(10 * scale),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: _HudChip(
                          icon: Icons.flag_rounded,
                          text: '${setup.realm.name} · ${setup.stage.name}',
                        ),
                      ),
                      SizedBox(width: 8 * scale),
                      EraPanel(status: hud.era, onEvolve: onEvolve),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8 * scale),
              _EnemyEraChip(era: hud.enemyEra),
              SizedBox(width: 8 * scale),
              GameIconButton(icon: Icons.pause_rounded, tooltip: AppStrings.pause, onPressed: onPause),
            ],
          ),
          const Spacer(),
          Text(AppStrings.dragHint, style: AppTextStyles.hud(scale)),
          SizedBox(height: 6 * scale),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GameIconButton(
                        icon: Icons.construction_rounded,
                        tooltip: AppStrings.build,
                        tone: GameButtonTone.secondary,
                        onPressed: onToggleBuild,
                      ),
                      SizedBox(width: 8 * scale),
                      AbilityButton(status: hud.ability, onPressed: onAbility),
                    ],
                  ),
                  SizedBox(height: 8 * scale),
                  _GoldCounter(gold: hud.gold),
                ],
              ),
              SizedBox(width: 10 * scale),
              Expanded(
                child: ValueListenableBuilder<List<UnitConfig>>(
                  valueListenable: hud.roster,
                  builder: (context, roster, _) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final unit in roster)
                        Flexible(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3 * scale),
                            child: SummonCard(
                              key: ValueKey(unit.id),
                              unit: unit,
                              side: BattleSide.player,
                              status: hud.slots[unit.id]!,
                              onTap: () => onSummon(unit),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoldCounter extends StatelessWidget {
  const _GoldCounter({required this.gold});

  final ValueNotifier<int> gold;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Semantics(
      label: AppStrings.gold,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
        decoration: BoxDecoration(
          color: GamePalette.ink,
          borderRadius: BorderRadius.circular(14 * scale),
          border: Border.all(color: GamePalette.amberDark, width: 3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monetization_on_rounded, size: 24 * scale, color: GamePalette.amber),
            SizedBox(width: 6 * scale),
            ValueListenableBuilder<int>(
              valueListenable: gold,
              builder: (context, value, _) => Text(
                '$value',
                style: AppTextStyles.hud(scale).copyWith(
                  fontSize: 20 * scale,
                  color: GamePalette.amberLight,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The AI's era, so the player sees when the enemy has moved ahead.
class _EnemyEraChip extends StatelessWidget {
  const _EnemyEraChip({required this.era});

  final ValueNotifier<EraConfig> era;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Tooltip(
      message: AppStrings.enemyEraTooltip,
      child: ValueListenableBuilder<EraConfig>(
        valueListenable: era,
        builder: (context, value, _) => Container(
          padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 8 * scale),
          decoration: BoxDecoration(
            color: GamePalette.enemyTeamDark,
            borderRadius: BorderRadius.circular(14 * scale),
            border: Border.all(color: GamePalette.ink, width: 3),
          ),
          child: Text(
            AppStrings.enemyEra(value.order),
            style: AppTextStyles.label(scale).copyWith(fontSize: 13 * scale, color: GamePalette.textLight),
          ),
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: GamePalette.parchment,
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: GamePalette.ink, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18 * scale, color: GamePalette.ink),
          SizedBox(width: 6 * scale),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label(scale).copyWith(fontSize: 13 * scale),
            ),
          ),
        ],
      ),
    );
  }
}
