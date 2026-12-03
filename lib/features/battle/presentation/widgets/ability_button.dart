import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../engine/game/battle_hud_model.dart';
import '../../engine/systems/ability_system.dart';

/// Round button for the era ability: counts down while locked at the start
/// of a match, shows a dark curtain while cooling down, and wears a tag with
/// the XP one use costs (red while the XP bar holds less than that).
class AbilityButton extends StatelessWidget {
  const AbilityButton({super.key, required this.status, required this.onPressed, this.size = 52});

  final ValueListenable<AbilityStatus> status;
  final VoidCallback onPressed;

  /// Diameter before UI scaling.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final diameter = size * scale;
    return ValueListenableBuilder<AbilityStatus>(
      valueListenable: status,
      builder: (context, ability, _) {
        if (ability.block == AbilityBlock.noAbility) return SizedBox(width: diameter, height: diameter);
        final ready = ability.block == AbilityBlock.none;
        final label = AppStrings.abilityWithCost(ability.name ?? AppStrings.eraAbility, ability.xpCost);
        return Tooltip(
          message: label,
          child: Semantics(
            button: true,
            enabled: ready,
            label: label,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: ready ? onPressed : null,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _circle(ability, ready, diameter, scale),
                  if (ability.xpCost > 0)
                    Positioned(
                      left: -8 * scale,
                      right: -8 * scale,
                      bottom: -7 * scale,
                      child: Center(
                        child: _CostTag(xp: ability.xpCost, short: ability.block == AbilityBlock.notEnoughXp),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _circle(AbilityStatus ability, bool ready, double diameter, double scale) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: GamePalette.ink, width: 3),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: ready
            ? const [GamePalette.amberLight, GamePalette.ember]
            : const [GamePalette.disabled, GamePalette.disabledDark],
      ),
      boxShadow: [
        BoxShadow(color: GamePalette.ink, offset: Offset(0, 4 * scale)),
        if (ready) BoxShadow(color: GamePalette.amber, blurRadius: 12 * scale),
      ],
    ),
    child: ClipOval(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.local_fire_department_rounded, size: diameter * 0.54, color: GamePalette.ink),
          if (ability.cooldown > 0)
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: ability.cooldown,
                  widthFactor: 1,
                  child: ColoredBox(color: GamePalette.ink.withValues(alpha: 0.5)),
                ),
              ),
            ),
          if (ability.lockedSeconds > 0)
            Text(
              AppStrings.abilityUnlocksIn(ability.lockedSeconds),
              style: AppTextStyles.hud(scale).copyWith(fontSize: 13 * scale),
            ),
        ],
      ),
    ),
  );
}

/// Small tag under the ability button with its XP cost.
class _CostTag extends StatelessWidget {
  const _CostTag({required this.xp, required this.short});

  final int xp;

  /// The XP bar holds less than the cost.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final tone = short ? GamePalette.enemyTeamLight : GamePalette.amberLight;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5 * scale, vertical: 1 * scale),
      decoration: BoxDecoration(
        color: GamePalette.ink,
        borderRadius: BorderRadius.circular(8 * scale),
        border: Border.all(color: short ? GamePalette.enemyTeam : GamePalette.amberDark, width: 1.5),
      ),
      child: Text(
        AppStrings.xpCost(xp),
        maxLines: 1,
        style: AppTextStyles.hud(scale).copyWith(fontSize: 10 * scale, color: tone, height: 1.2),
      ),
    );
  }
}
