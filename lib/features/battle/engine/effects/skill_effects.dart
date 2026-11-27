import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';

/// A soft ring that grows and fades where a unit skill pulses: green for a
/// heal, blue for a shield, amber for a war cry.
class SkillRingEffect extends PositionComponent {
  SkillRingEffect({required Vector2 at, required this.radius, required this.color})
    : super(position: at, anchor: Anchor.center, priority: 24);

  static const double _duration = 0.5;

  final double radius;
  final ui.Color color;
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
    final r = radius * (0.3 + 0.7 * t);
    _fill.color = color.withValues(alpha: 0.18 * fade);
    _ring.color = color.withValues(alpha: 0.9 * fade);
    canvas
      ..drawOval(ui.Rect.fromCenter(center: ui.Offset.zero, width: r * 2, height: r * 0.7), _fill)
      ..drawOval(ui.Rect.fromCenter(center: ui.Offset.zero, width: r * 2, height: r * 0.7), _ring);
  }
}

/// A straight beam of light that flashes from [from] to [to] and fades.
class BeamFlashEffect extends Component {
  BeamFlashEffect({required this.from, required this.to}) : super(priority: 26);

  static const double _duration = 0.45;

  final Vector2 from;
  final Vector2 to;
  double _elapsed = 0;

  static final ui.Paint _glow = ui.Paint()
    ..strokeCap = ui.StrokeCap.round
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 6);
  static final ui.Paint _core = ui.Paint()..strokeCap = ui.StrokeCap.round;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final fade = 1.0 - math.min(1.0, _elapsed / _duration);
    final a = ui.Offset(from.x, from.y);
    final b = ui.Offset(to.x, to.y);
    _glow
      ..color = GamePalette.amber.withValues(alpha: 0.7 * fade)
      ..strokeWidth = 26 * fade + 6;
    _core
      ..color = GamePalette.sun.withValues(alpha: fade)
      ..strokeWidth = 9 * fade + 2;
    canvas
      ..drawLine(a, b, _glow)
      ..drawLine(a, b, _core);
  }
}
