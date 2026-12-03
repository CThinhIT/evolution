import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';

/// Expanding, fading ring where a hit lands: small dust for blows and
/// arrows, a fiery burst for splash shots, a violet flare for energy
/// weapons.
class ImpactEffect extends PositionComponent {
  ImpactEffect({required Vector2 at, required this.radius, required this.fiery, this.energy = false})
    : super(position: at, anchor: Anchor.center, priority: 25);

  static const ui.Color _energyCore = ui.Color(0xFF8E5CF0);
  static const ui.Color _energyEdge = ui.Color(0xFFE6DAFF);

  static const double _duration = 0.3;

  final double radius;
  final bool fiery;
  final bool energy;
  double _elapsed = 0;
  final ui.Paint _fill = ui.Paint();
  final ui.Paint _ring = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 4;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final t = math.min(1.0, _elapsed / _duration);
    final fade = 1 - t;
    final r = radius * (0.35 + 0.65 * t);
    final core = energy
        ? _energyCore
        : fiery
        ? GamePalette.ember
        : GamePalette.parchmentDark;
    final edge = energy
        ? _energyEdge
        : fiery
        ? GamePalette.amberLight
        : GamePalette.parchment;
    _fill.color = core.withValues(alpha: 0.45 * fade);
    _ring.color = edge.withValues(alpha: 0.9 * fade);
    canvas
      ..drawCircle(ui.Offset.zero, r, _fill)
      ..drawCircle(ui.Offset.zero, r, _ring);
  }
}
