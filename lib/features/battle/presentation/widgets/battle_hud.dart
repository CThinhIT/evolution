import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../../../data/preferences/ui_preferences.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../domain/entities/battle_setup.dart';
import '../../domain/entities/battle_side.dart';
import '../../engine/game/battle_hud_model.dart';
import 'ability_button.dart';
import 'era_panel.dart';
import 'summon_card.dart';

/// Flutter overlay on top of the battlefield. Empty areas let touches through
/// to the game so the field can still be dragged.
///
/// The bottom bar has two layouts, switched by the arrow button at its end:
/// full (big summon cards with names, the build and ability buttons stacked
/// over the gold) and compact (one low row of small cards next to smaller
/// buttons), so on a phone it hides less of the field. The choice is kept in
/// [compact] and saved on the device. The drag hint fades out after a few
/// seconds.
class BattleHud extends StatefulWidget {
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

  /// Whether the bottom bar is folded into one low row. Shared by every
  /// battle, so the next one opens the way the player left it; at start-up
  /// [UiPreferences.bindCompactHud] loads it from the device and saves each
  /// change, so it also survives closing the app.
  static final ValueNotifier<bool> compact = ValueNotifier(false);

  /// Seconds the drag hint stays before it fades out.
  static const hintSeconds = 6;

  @override
  State<BattleHud> createState() => _BattleHudState();
}

class _BattleHudState extends State<BattleHud> {
  Timer? _hintTimer;
  bool _hintVisible = true;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer(const Duration(seconds: BattleHud.hintSeconds), () {
      if (mounted) setState(() => _hintVisible = false);
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _toggleCompact() => BattleHud.compact.value = !BattleHud.compact.value;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final hud = widget.hud;
    return ValueListenableBuilder<bool>(
      valueListenable: BattleHud.compact,
      builder: (context, compact, _) => Padding(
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
                            text: '${widget.setup.realm.name} · ${widget.setup.stage.name}',
                          ),
                        ),
                        SizedBox(width: 8 * scale),
                        EraPanel(status: hud.era, onEvolve: widget.onEvolve),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8 * scale),
                _EnemyEraChip(era: hud.enemyEra),
                SizedBox(width: 8 * scale),
                GameIconButton(icon: Icons.pause_rounded, tooltip: AppStrings.pause, onPressed: widget.onPause),
              ],
            ),
            const Spacer(),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _hintVisible && !compact ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Text(AppStrings.dragHint, style: AppTextStyles.hud(scale)),
              ),
            ),
            SizedBox(height: 6 * scale),
            if (compact) _compactBar(scale) else _fullBar(scale),
          ],
        ),
      ),
    );
  }

  /// Build and ability buttons stacked over the gold, big cards with names.
  Widget _fullBar(double scale) {
    final hud = widget.hud;
    return Row(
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
                  onPressed: widget.onToggleBuild,
                ),
                SizedBox(width: 8 * scale),
                AbilityButton(status: hud.ability, onPressed: widget.onAbility),
              ],
            ),
            SizedBox(height: 8 * scale),
            _GoldCounter(gold: hud.gold),
          ],
        ),
        SizedBox(width: 10 * scale),
        Expanded(child: _cards(scale, compact: false)),
        SizedBox(width: 6 * scale),
        _foldButton(compact: false),
      ],
    );
  }

  /// Everything in one low row: small buttons, the gold, small cards.
  Widget _compactBar(double scale) {
    final hud = widget.hud;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GameIconButton(
          icon: Icons.construction_rounded,
          tooltip: AppStrings.build,
          tone: GameButtonTone.secondary,
          size: 42,
          onPressed: widget.onToggleBuild,
        ),
        SizedBox(width: 6 * scale),
        AbilityButton(status: hud.ability, onPressed: widget.onAbility, size: 42),
        SizedBox(width: 10 * scale),
        _GoldCounter(gold: hud.gold, compact: true),
        SizedBox(width: 8 * scale),
        Expanded(child: _cards(scale, compact: true)),
        SizedBox(width: 6 * scale),
        _foldButton(compact: true),
      ],
    );
  }

  Widget _cards(double scale, {required bool compact}) {
    final hud = widget.hud;
    return ValueListenableBuilder<List<UnitConfig>>(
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
                  compact: compact,
                  onTap: () => widget.onSummon(unit),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _foldButton({required bool compact}) => GameIconButton(
    icon: compact ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
    tooltip: compact ? AppStrings.expandHud : AppStrings.collapseHud,
    tone: GameButtonTone.secondary,
    size: 36,
    onPressed: _toggleCompact,
  );
}

class _GoldCounter extends StatelessWidget {
  const _GoldCounter({required this.gold, this.compact = false});

  final ValueNotifier<int> gold;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Semantics(
      label: AppStrings.gold,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: (compact ? 8 : 12) * scale, vertical: (compact ? 5 : 8) * scale),
        decoration: BoxDecoration(
          color: GamePalette.ink,
          borderRadius: BorderRadius.circular(14 * scale),
          border: Border.all(color: GamePalette.amberDark, width: 3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monetization_on_rounded, size: (compact ? 18 : 24) * scale, color: GamePalette.amber),
            SizedBox(width: (compact ? 4 : 6) * scale),
            ValueListenableBuilder<int>(
              valueListenable: gold,
              builder: (context, value, _) => Text(
                '$value',
                style: AppTextStyles.hud(scale).copyWith(
                  fontSize: (compact ? 16 : 20) * scale,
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
    // Borders, padding, the icon and a few letters of text. A long era name
    // can leave less room than that beside the era panel; the chip then
    // steps aside instead of overflowing.
    final minWidth = 6 + (12 * 2 + 18 + 6 + 40) * scale;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minWidth) return const SizedBox.shrink();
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
      },
    );
  }
}
