import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../domain/entities/battle_side.dart';
import '../game/battle_colors.dart';
import 'skill_effects.dart';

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
    ProjectileStyle.chain => 900,
    ProjectileStyle.bullet => 1700,
    ProjectileStyle.cannonball => 900,
    ProjectileStyle.bomb => 520,
    ProjectileStyle.shell => 760,
    ProjectileStyle.flame => 600,
    ProjectileStyle.missile => 720,
    ProjectileStyle.flashbang => 480,
    ProjectileStyle.laser => 2600,
    ProjectileStyle.plasma => 950,
    ProjectileStyle.rail => 4200,
    ProjectileStyle.ember => 620,
    ProjectileStyle.sunBolt => 950,
    ProjectileStyle.firePot => 500,
    ProjectileStyle.beam => 4000,
    ProjectileStyle.meteor => 620,
    ProjectileStyle.fireball => 680,
    ProjectileStyle.lavaBomb => 520,
    ProjectileStyle.soulfire => 640,
    ProjectileStyle.skull => 500,
  };

  /// Height of the arc as a share of the distance.
  static double arcOf(ProjectileStyle style) => switch (style) {
    ProjectileStyle.boulder || ProjectileStyle.firePot => 0.28,
    ProjectileStyle.rock || ProjectileStyle.javelin => 0.14,
    ProjectileStyle.arrow || ProjectileStyle.fireArrow || ProjectileStyle.fireSpear => 0.1,
    ProjectileStyle.ember || ProjectileStyle.chime => 0.06,
    ProjectileStyle.bolt || ProjectileStyle.heavyBolt || ProjectileStyle.sunBolt || ProjectileStyle.beam => 0.02,
    ProjectileStyle.meteor || ProjectileStyle.falcon || ProjectileStyle.chain => 0,
    ProjectileStyle.bullet => 0.01,
    ProjectileStyle.cannonball => 0.12,
    ProjectileStyle.bomb => 0.45,
    ProjectileStyle.shell => 0.32,
    ProjectileStyle.flame => 0.04,
    ProjectileStyle.missile => 0.07,
    ProjectileStyle.flashbang => 0.5,
    ProjectileStyle.laser || ProjectileStyle.rail => 0,
    ProjectileStyle.plasma => 0.04,
    ProjectileStyle.fireball => 0.08,
    ProjectileStyle.lavaBomb => 0.32,
    ProjectileStyle.soulfire => 0.05,
    ProjectileStyle.skull => 0.32,
  };

  /// A missile drops a small puff of smoke this often, leaving a trail.
  static const double _trailEvery = 0.035;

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

  static final ui.Paint _ironPaint = ui.Paint()..color = const ui.Color(0xFF3A3533);
  static final ui.Paint _bronzeBand = ui.Paint()
    ..color = const ui.Color(0xFFC9A24A)
    ..strokeWidth = 3;
  static final ui.Paint _smokeFill = ui.Paint()..color = const ui.Color(0x88E6E4DE);
  static final ui.Paint _smokeTrail = ui.Paint()
    ..color = const ui.Color(0x99E6E4DE)
    ..strokeWidth = 3
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _olive = ui.Paint()..color = const ui.Color(0xFF6F7A4E);
  static final ui.Paint _violetGlow = ui.Paint()..color = const ui.Color(0x998E5CF0);
  static final ui.Paint _violet = ui.Paint()..color = const ui.Color(0xFFB98CFF);
  static final ui.Paint _whiteHot = ui.Paint()..color = const ui.Color(0xFFF2ECFF);
  static final ui.Paint _violetStroke = ui.Paint()
    ..color = const ui.Color(0xCC8E5CF0)
    ..strokeWidth = 9
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _whiteStroke = ui.Paint()
    ..color = const ui.Color(0xFFF2ECFF)
    ..strokeWidth = 3.5
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Path _missile = ui.Path()
    ..moveTo(-14, -4)
    ..lineTo(8, -4)
    ..quadraticBezierTo(16, -3, 19, 0)
    ..quadraticBezierTo(16, 3, 8, 4)
    ..lineTo(-14, 4)
    ..close();
  static final ui.Path _fins = ui.Path()
    ..moveTo(-14, -4)
    ..lineTo(-19, -10)
    ..lineTo(-9, -4)
    ..moveTo(-14, 4)
    ..lineTo(-19, 10)
    ..lineTo(-9, 4);
  static final ui.Paint _basalt = ui.Paint()..color = const ui.Color(0xFF3B3238);
  static final ui.Paint _lavaStroke = ui.Paint()
    ..color = GamePalette.ember
    ..strokeWidth = 2.5
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _ghostGlow = ui.Paint()..color = const ui.Color(0x99B9A8E8);
  static final ui.Paint _ghost = ui.Paint()..color = const ui.Color(0xFFE9E2FF);
  static final ui.Paint _bone = ui.Paint()..color = GamePalette.bone;
  static final ui.Paint _chainLink = ui.Paint()
    ..color = const ui.Color(0xFF8E8A94)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3.5;
  static final ui.Paint _chainGlow = ui.Paint()
    ..color = const ui.Color(0x66B9A8E8)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 8;
  static final ui.Paint _chainShackle = ui.Paint()
    ..color = const ui.Color(0xFF5E5A66)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 5
    ..strokeCap = ui.StrokeCap.round;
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
  double _trail = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (style == ProjectileStyle.missile) {
      _trail -= dt;
      if (_trail <= 0 && parent != null) {
        _trail = _trailEvery;
        final back = Vector2(math.cos(_heading), math.sin(_heading))..scale(-20);
        parent!.add(SmokePuffEffect(at: position + back, puff: 0.32));
      }
    }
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
      case ProjectileStyle.chain:
        // Links trailing behind a heavy open shackle, glowing ghost-pale.
        for (var i = 4; i >= 1; i--) {
          final link = ui.Rect.fromCenter(center: ui.Offset(-11.0 * i, 0), width: 12, height: i.isEven ? 7 : 9);
          canvas
            ..drawOval(link, _chainGlow)
            ..drawOval(link, _chainLink);
        }
        canvas
          ..drawCircle(ui.Offset.zero, 13, _ghostGlow)
          ..drawArc(const ui.Rect.fromLTRB(-4, -9, 14, 9), -2.2, 4.4, false, _chainShackle)
          ..drawLine(const ui.Offset(-2, -7), const ui.Offset(-2, 7), _chainShackle);
      case ProjectileStyle.bullet:
        canvas
          ..drawLine(const ui.Offset(-16, 0), const ui.Offset(-3, 0), _smokeTrail)
          ..drawCircle(ui.Offset.zero, 3.5, _ironPaint)
          ..drawCircle(ui.Offset.zero, 3.5, _ink);
      case ProjectileStyle.cannonball:
        canvas
          ..drawCircle(const ui.Offset(-12, 0), 6, _smokeFill)
          ..drawCircle(ui.Offset.zero, 9, _ironPaint)
          ..drawCircle(const ui.Offset(-2.5, -2.5), 3, _steel)
          ..drawCircle(ui.Offset.zero, 9, _ink);
      case ProjectileStyle.bomb:
        final spark = 0.6 + 0.4 * math.sin(_elapsed * 40);
        canvas
          ..drawCircle(ui.Offset.zero, 10, _ironPaint)
          ..drawCircle(const ui.Offset(-3, -3), 3, _steel)
          ..drawCircle(ui.Offset.zero, 10, _ink)
          ..drawLine(const ui.Offset(0, -10), const ui.Offset(4, -16), _ink)
          ..drawCircle(const ui.Offset(5, -17), 3 + 2 * spark, _glow)
          ..drawCircle(const ui.Offset(5, -17), 2, _sun);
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
      case ProjectileStyle.shell:
        final shell = ui.Path()
          ..moveTo(-11, -5)
          ..lineTo(5, -5)
          ..quadraticBezierTo(15, -3, 17, 0)
          ..quadraticBezierTo(15, 3, 5, 5)
          ..lineTo(-11, 5)
          ..close();
        canvas
          ..drawCircle(const ui.Offset(-18, 0), 5, _smokeFill)
          ..drawPath(shell, _ironPaint)
          ..drawLine(const ui.Offset(-4, -5), const ui.Offset(-4, 5), _bronzeBand)
          ..drawPath(shell, _ink);
      case ProjectileStyle.flame:
        final flicker = 0.8 + 0.2 * math.sin(_elapsed * 30);
        canvas
          ..drawCircle(ui.Offset.zero, 13 * flicker, _glow)
          ..drawCircle(ui.Offset.zero, 8, _fire)
          ..drawCircle(const ui.Offset(2, -1), 4, _sun);
      case ProjectileStyle.missile:
        // Flame tail behind, team-coloured warhead in front.
        final flicker = 0.75 + 0.25 * math.sin(_elapsed * 50);
        canvas
          ..drawCircle(ui.Offset(-22, 0), 9 * flicker, _glow)
          ..drawCircle(const ui.Offset(-18, 0), 5, _fire)
          ..drawPath(_fins, _ironPaint)
          ..drawPath(_fins, _ink)
          ..drawPath(_missile, _olive)
          ..drawCircle(const ui.Offset(14, 0), 4, _team[side]!)
          ..drawPath(_missile, _ink);
      case ProjectileStyle.flashbang:
        // A tumbling canister with a team band.
        canvas
          ..rotate(_elapsed * 14)
          ..drawRRect(ui.RRect.fromLTRBR(-5, -8, 5, 8, const ui.Radius.circular(2)), _ironPaint)
          ..drawRect(const ui.Rect.fromLTRB(-5, -1.6, 5, 1.6), _team[side]!)
          ..drawRRect(ui.RRect.fromLTRBR(-5, -8, 5, 8, const ui.Radius.circular(2)), _ink);
      case ProjectileStyle.laser:
        canvas
          ..drawLine(const ui.Offset(-26, 0), ui.Offset.zero, _violetStroke)
          ..drawLine(const ui.Offset(-22, 0), ui.Offset.zero, _whiteStroke);
      case ProjectileStyle.plasma:
        final pulse = 0.85 + 0.15 * math.sin(_elapsed * 36);
        canvas
          ..drawCircle(const ui.Offset(-16, 0), 7, _violetGlow)
          ..drawCircle(ui.Offset.zero, 15 * pulse, _violetGlow)
          ..drawCircle(ui.Offset.zero, 9, _violet)
          ..drawCircle(ui.Offset.zero, 4.5, _whiteHot);
      case ProjectileStyle.rail:
        canvas
          ..drawLine(const ui.Offset(-90, 0), ui.Offset.zero, _violetStroke)
          ..drawLine(const ui.Offset(-80, 0), const ui.Offset(4, 0), _whiteStroke)
          ..drawCircle(ui.Offset.zero, 5, _whiteHot);
      case ProjectileStyle.fireball:
        final flicker = 0.85 + 0.15 * math.sin(_elapsed * 34);
        canvas
          ..drawCircle(const ui.Offset(-16, 0), 7 * flicker, _glow)
          ..drawCircle(const ui.Offset(-8, 0), 9, _glow)
          ..drawCircle(ui.Offset.zero, 13 * flicker, _glow)
          ..drawCircle(ui.Offset.zero, 8, _fire)
          ..drawCircle(const ui.Offset(2, -1), 4, _sun);
      case ProjectileStyle.lavaBomb:
        canvas
          ..drawCircle(const ui.Offset(-12, 0), 9, _glow)
          ..rotate(_elapsed * 6)
          ..drawCircle(ui.Offset.zero, 11, _basalt)
          ..drawLine(const ui.Offset(-6, -4), const ui.Offset(1, 1), _lavaStroke)
          ..drawLine(const ui.Offset(1, 1), const ui.Offset(-2, 7), _lavaStroke)
          ..drawLine(const ui.Offset(4, -7), const ui.Offset(6, 0), _lavaStroke)
          ..drawCircle(ui.Offset.zero, 11, _ink);
      case ProjectileStyle.soulfire:
        final wave = math.sin(_elapsed * 26);
        canvas
          ..drawCircle(ui.Offset(-14, 3 * wave), 5, _ghostGlow)
          ..drawCircle(ui.Offset.zero, 12, _ghostGlow)
          ..drawCircle(ui.Offset.zero, 6, _ghost)
          ..drawCircle(const ui.Offset(1.5, -1), 2.5, _whiteHot);
      case ProjectileStyle.skull:
        // Ghost fire streaming behind a tumbling skull.
        final flicker = 0.85 + 0.15 * math.sin(_elapsed * 30);
        canvas
          ..drawCircle(const ui.Offset(-20, 0), 7 * flicker, _ghostGlow)
          ..drawCircle(const ui.Offset(-11, 0), 11, _ghostGlow)
          ..drawCircle(ui.Offset.zero, 16 * flicker, _ghostGlow)
          ..rotate(math.sin(_elapsed * 9) * 0.5)
          ..drawRRect(ui.RRect.fromLTRBR(-5, 4, 6, 11, const ui.Radius.circular(2)), _bone)
          ..drawRRect(ui.RRect.fromLTRBR(-5, 4, 6, 11, const ui.Radius.circular(2)), _ink)
          ..drawCircle(const ui.Offset(0, -1), 10, _bone)
          ..drawCircle(const ui.Offset(0, -1), 10, _ink)
          ..drawCircle(const ui.Offset(-3.5, -1), 3, _ghost)
          ..drawCircle(const ui.Offset(4, -1), 3, _ghost);
      case ProjectileStyle.beam:
        break;
    }
    canvas.restore();
  }
}
