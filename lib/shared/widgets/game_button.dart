import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';
import '../../core/theme/game_palette.dart';
import '../../core/utils/ui_scale.dart';

enum GameButtonTone { primary, secondary, neutral, danger }

class _ToneColors {
  const _ToneColors(this.top, this.bottom, this.text);

  final Color top;
  final Color bottom;
  final Color text;

  static _ToneColors of(GameButtonTone tone, {required bool enabled}) {
    if (!enabled) {
      return const _ToneColors(GamePalette.disabled, GamePalette.disabledDark, GamePalette.ink);
    }
    return switch (tone) {
      GameButtonTone.primary => const _ToneColors(GamePalette.amberLight, GamePalette.amber, GamePalette.ink),
      GameButtonTone.secondary => const _ToneColors(
        GamePalette.playerTeamLight,
        GamePalette.playerTeam,
        GamePalette.ink,
      ),
      GameButtonTone.neutral => const _ToneColors(GamePalette.parchment, GamePalette.parchmentDark, GamePalette.ink),
      GameButtonTone.danger => const _ToneColors(
        GamePalette.enemyTeamLight,
        GamePalette.enemyTeam,
        GamePalette.textLight,
      ),
    };
  }
}

/// Chunky, outlined game button with a press-down animation. Sized for touch
/// (at least 56 logical px tall at reference scale).
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = GameButtonTone.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GameButtonTone tone;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  static const _pressDuration = Duration(milliseconds: 90);
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final enabled = widget.onPressed != null;
    final colors = _ToneColors.of(widget.tone, enabled: enabled);
    final radius = BorderRadius.circular(16 * scale);
    final lift = (_pressed ? 2 : 5) * scale;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: _pressDuration,
          height: 56 * scale,
          transform: Matrix4.translationValues(0, _pressed ? 3 * scale : 0, 0),
          padding: EdgeInsets.symmetric(horizontal: 20 * scale),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: GamePalette.ink, width: 3),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colors.top, colors.bottom],
            ),
            boxShadow: [BoxShadow(color: GamePalette.ink, offset: Offset(0, lift))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 24 * scale, color: colors.text),
                SizedBox(width: 10 * scale),
              ],
              Flexible(
                child: Text(
                  widget.label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.button(scale).copyWith(color: colors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon-only variant, used for back and pause.
class GameIconButton extends StatelessWidget {
  const GameIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.tone = GameButtonTone.neutral,
    this.size = 52,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final GameButtonTone tone;

  /// Diameter before UI scaling.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final colors = _ToneColors.of(tone, enabled: onPressed != null);
    final diameter = size * scale;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: GamePalette.ink, width: 3),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.top, colors.bottom],
              ),
              boxShadow: [BoxShadow(color: GamePalette.ink, offset: Offset(0, 4 * scale))],
            ),
            child: Icon(icon, size: size / 2 * scale, color: colors.text),
          ),
        ),
      ),
    );
  }
}
