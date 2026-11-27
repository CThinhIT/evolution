import 'package:flutter/material.dart';

import '../../core/theme/game_palette.dart';
import '../../core/utils/ui_scale.dart';

/// Parchment card with an ink outline and a hard drop shadow.
class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.child, this.padding, this.color = GamePalette.parchment});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return Container(
      padding: padding ?? EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18 * scale),
        border: Border.all(color: GamePalette.ink, width: 3),
        boxShadow: [BoxShadow(color: GamePalette.ink, offset: Offset(0, 5 * scale))],
      ),
      child: child,
    );
  }
}
