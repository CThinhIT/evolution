import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../engine/game/battle_hud_model.dart';
import '../../engine/systems/ability_system.dart';

/// Round button for the era ability: counts down while locked at the start
/// of a match, shows a dark curtain while cooling down.
class AbilityButton extends StatelessWidget {
  const AbilityButton({super.key, required this.status, required this.onPressed});

  final ValueListenable<AbilityStatus> status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final diameter = 52 * scale;
    return ValueListenableBuilder<AbilityStatus>(
      valueListenable: status,
      builder: (context, ability, _) {
        if (ability.block == AbilityBlock.noAbility) return SizedBox(width: diameter, height: diameter);
        final ready = ability.block == AbilityBlock.none;
        return Tooltip(
          message: ability.name ?? AppStrings.eraAbility,
          child: Semantics(
            button: true,
            enabled: ready,
            label: ability.name ?? AppStrings.eraAbility,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: ready ? onPressed : null,
              child: Container(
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
                      Icon(Icons.local_fire_department_rounded, size: 28 * scale, color: GamePalette.ink),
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
              ),
            ),
          ),
        );
      },
    );
  }
}
