import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../domain/entities/battle_side.dart';
import '../game/battle_colors.dart';

/// A shot in flight, drawn with simple shapes per [ProjectileStyle].
/// Purely visual: the strike queue applies damage when the flight ends.
class ProjectileEffect extends PositionComponent {
  ProjectileEffect({required Vector2 from, required Vector2 to, required this.style, required this.side})
    : _from = from,
      _to = to,
      flightTime = math.max(_minFlight, from.distanceTo(to) / speedOf(style)),
      _arc = from.distanceTo(to) * arcOf(style),
      super(position: from.clone(), anchor: Anchor.center, priority: 20);

  static const double _minFlight = 0.08;

  static double speedOf(ProjectileStyle style) => switch (style) {
    ProjectileStyle.rock => 650,
    ProjectileStyle.javelin => 700,
    ProjectileStyle.fireSpear => 760,
    ProjectileStyle.boulder => 480,
    ProjectileStyle.arrow || ProjectileStyle.fireArrow => 900,
    ProjectileStyle.bolt => 1150,
    ProjectileStyle.heavyBolt => 1000,
    ProjectileStyle.chime => 700,
    ProjectileStyle.falcon => 820,
    ProjectileStyle.ember => 620,
    ProjectileStyle.sunBolt => 950,
    ProjectileStyle.firePot => 500,
    ProjectileStyle.beam => 4000,
    ProjectileStyle.meteor => 620,
  };

  /// Height of the arc as a share of the distance.
  static double arcOf(ProjectileStyle style) => switch (style) {
    ProjectileStyle.boulder || ProjectileStyle.firePot => 0.28,
    ProjectileStyle.rock || ProjectileStyle.javelin => 0.14,
    ProjectileStyle.arrow || ProjectileStyle.fireArrow || ProjectileStyle.fireSpear => 0.1,
    ProjectileStyle.ember || ProjectileStyle.chime => 0.06,
    ProjectileStyle.bolt || ProjectileStyle.heavyBolt || ProjectileStyle.sunBolt || ProjectileStyle.beam => 0.02,
    ProjectileStyle.meteor || ProjectileStyle.falcon => 0,
  };

  static final ui.Paint _ink = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _shaftOutline = ui.Paint()
    ..color = GamePalette.ink
    ..strokeWidth = 5
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _wood = ui.Paint()
    ..color = GamePalette.wood
    ..strokeWidth = 2.5
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _stone = ui.Paint()..color = const ui.Color(0xFFA3A8AD);
  static final ui.Paint _bronze = ui.Paint()..color = const ui.Color(0xFFD19A4A);
  static final ui.Paint _fire = ui.Paint()..color = GamePalette.ember;
  static final ui.Paint _glow = ui.Paint()..color = GamePalette.amberLight.withValues(alpha: 0.55);
  static final ui.Paint _sun = ui.Paint()..color = GamePalette.amberLight;
  static final ui.Paint _clay = ui.Paint()..color = const ui.Color(0xFFC46A44);
  static final ui.Paint _steel = ui.Paint()..color = const ui.Color(0xFFA9B2BC);
  static final ui.Paint _ring = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeCap = ui.StrokeCap.round
    ..strokeWidth = 4;
  static final ui.Path _heavyTip = ui.Path()
    ..moveTo(_heavyHalf + 14, 0)
    ..lineTo(_heavyHalf - 2, -7)
    ..lineTo(_heavyHalf - 2, 7)
    ..close();
  static const double _heavyHalf = 34;
  static final ui.Path _falconBody = ui.Path()
    ..moveTo(18, 0)
    ..lineTo(8, -5)
    ..lineTo(-12, -3)
    ..lineTo(-20, -8)
    ..lineTo(-16, 0)
    ..lineTo(-20, 8)
    ..lineTo(-12, 3)
    ..lineTo(8, 5)
    ..close();
  static const double _longHalf = 26;
  static const double _shortHalf = 18;
  static final ui.Path _longTip = _tip(_longHalf);
  static final ui.Path _shortTip = _tip(_shortHalf);

  static ui.Path _tip(double half) => ui.Path()
    ..moveTo(half + 9, 0)
    ..lineTo(half - 1, -4.5)
    ..lineTo(half - 1, 4.5)
    ..close();

  static final ui.Paint _steelLightStroke = ui.Paint()
    ..color = const ui.Color(0xFFD6DCE2)
    ..strokeWidth = 2.5
    ..strokeCap = ui.StrokeCap.round;

  static final Map<BattleSide, ui.Paint> _team = {
    for (final side in BattleSide.values) side: ui.Paint()..color = side.teamColor,
  };

  final ProjectileStyle style;
  final BattleSide side;
  final Vector2 _from;
  final Vector2 _to;
  final double _arc;

  /// Seconds from release to impact.
  final double flightTime;
  double _elapsed = 0;
  double _heading = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    final t = math.min(1.0, _elapsed / flightTime);
    final x = _from.x + (_to.x - _from.x) * t;
    final y = _from.y + (_to.y - _from.y) * t - math.sin(t * math.pi) * _arc;
    // Heading follows the arc's tangent so long shots point where they fly.
    final dy = (_to.y - _from.y) - math.cos(t * math.pi) * math.pi * _arc;
    _heading = math.atan2(dy, _to.x - _from.x);
    position.setValues(x, y);
    if (t >= 1) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    canvas
      ..save()
      ..rotate(_heading);
    switch (style) {
      case ProjectileStyle.rock:
        canvas
          ..drawCircle(ui.Offset.zero, 6, _stone)
          ..drawCircle(ui.Offset.zero, 6, _ink);
      case ProjectileStyle.boulder:
        canvas
          ..drawCircle(ui.Offset.zero, 13, _stone)
          ..drawCircle(ui.Offset.zero, 13, _ink);
      case ProjectileStyle.javelin || ProjectileStyle.arrow || ProjectileStyle.fireArrow || ProjectileStyle.bolt:
        final long = style == ProjectileStyle.javelin;
        final half = long ? _longHalf : _shortHalf;
        final tip = long ? _longTip : _shortTip;
        if (style == ProjectileStyle.fireArrow) {
          canvas
            ..drawCircle(ui.Offset(half + 2, 0), 11, _glow)
            ..drawCircle(ui.Offset(half + 1, 0), 6, _fire);
        }
        canvas
          ..drawLine(ui.Offset(-half, 0), ui.Offset(half, 0), _shaftOutline)
          ..drawLine(ui.Offset(-half, 0), ui.Offset(half, 0), style == ProjectileStyle.bolt ? _bronze : _wood)
          ..drawPath(tip, style == ProjectileStyle.javelin ? _stone : _bronze)
          ..drawPath(tip, _ink)
          ..drawCircle(ui.Offset(-half, 0), 3.5, _team[side]!);
      case ProjectileStyle.heavyBolt:
        canvas
          ..drawLine(const ui.Offset(-_heavyHalf, 0), const ui.Offset(_heavyHalf, 0), _shaftOutline)
          ..drawLine(const ui.Offset(-_heavyHalf, 0), const ui.Offset(_heavyHalf, 0), _wood)
          ..drawPath(_heavyTip, _steel)
          ..drawPath(_heavyTip, _ink)
          ..drawCircle(const ui.Offset(-_heavyHalf, 0), 5, _team[side]!);
      case ProjectileStyle.chime:
        // Two rings of sound rolling forward.
        final pulse = 0.5 + 0.5 * math.sin(_elapsed * 30);
        _ring.color = GamePalette.amberLight.withValues(alpha: 0.6 + 0.4 * pulse);
        canvas
          ..drawCircle(ui.Offset.zero, 10, _glow)
          ..drawArc(const ui.Rect.fromLTRB(-6, -12, 10, 12), -1.1, 2.2, false, _ring)
          ..drawArc(const ui.Rect.fromLTRB(-14, -18, 14, 18), -1.0, 2.0, false, _ring);
      case ProjectileStyle.falcon:
        // A steel falcon in a stoop: wings flicker as it dives.
        final flap = math.sin(_elapsed * 28);
        canvas
          ..drawLine(const ui.Offset(-4, 0), ui.Offset(-10, -16 - 6 * flap), _shaftOutline)
          ..drawLine(const ui.Offset(-4, 0), ui.Offset(-10, 16 + 6 * flap), _shaftOutline)
          ..drawLine(const ui.Offset(-4, 0), ui.Offset(-10, -16 - 6 * flap), _steelLightStroke)
          ..drawLine(const ui.Offset(-4, 0), ui.Offset(-10, 16 + 6 * flap), _steelLightStroke)
          ..drawPath(_falconBody, _steel)
          ..drawPath(_falconBody, _ink)
          ..drawCircle(const ui.Offset(-17, 0), 3.5, _team[side]!)
          ..drawCircle(const ui.Offset(18, 0), 2.5, _sun);
      case ProjectileStyle.fireSpear:
        canvas
          ..drawCircle(const ui.Offset(24, 0), 11, _glow)
          ..drawLine(const ui.Offset(-24, 0), const ui.Offset(22, 0), _shaftOutline)
          ..drawLine(const ui.Offset(-24, 0), const ui.Offset(22, 0), _wood)
          ..drawCircle(const ui.Offset(24, 0), 6, _fire);
      case ProjectileStyle.ember:
        canvas
          ..drawCircle(ui.Offset.zero, 12, _glow)
          ..drawCircle(ui.Offset.zero, 6, _fire);
      case ProjectileStyle.sunBolt:
        canvas
          ..drawCircle(ui.Offset.zero, 12, _glow)
          ..drawCircle(ui.Offset.zero, 6, _sun)
          ..drawCircle(ui.Offset.zero, 6, _ink);
      case ProjectileStyle.firePot:
        canvas
          ..drawCircle(const ui.Offset(0, -8), 10, _glow)
          ..drawCircle(ui.Offset.zero, 10, _clay)
          ..drawCircle(ui.Offset.zero, 10, _ink)
          ..drawCircle(const ui.Offset(0, -9), 5, _fire);
      case ProjectileStyle.meteor:
        // Flame trail behind (the heading points along the fall).
        canvas
          ..drawCircle(const ui.Offset(-34, 0), 9, _glow)
          ..drawCircle(const ui.Offset(-20, 0), 13, _glow)
          ..drawCircle(const ui.Offset(-8, 0), 10, _fire)
          ..drawCircle(ui.Offset.zero, 15, _stone)
          ..drawCircle(const ui.Offset(3, -3), 6, _fire)
          ..drawCircle(ui.Offset.zero, 15, _ink);
      case ProjectileStyle.beam:
        break;
    }
    canvas.restore();
  }
}
