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

/// A straight beam of light that flashes from [from] to [to] and fades:
/// golden sunlight, or violet plasma for [energy] weapons.
class BeamFlashEffect extends Component {
  BeamFlashEffect({required this.from, required this.to, this.energy = false}) : super(priority: 26);

  static const ui.Color _plasmaGlow = ui.Color(0xFF8E5CF0);
  static const ui.Color _plasmaCore = ui.Color(0xFFF2ECFF);

  final bool energy;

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
      ..color = (energy ? _plasmaGlow : GamePalette.amber).withValues(alpha: 0.7 * fade)
      ..strokeWidth = 26 * fade + 6;
    _core
      ..color = (energy ? _plasmaCore : GamePalette.sun).withValues(alpha: fade)
      ..strokeWidth = 9 * fade + 2;
    canvas
      ..drawLine(a, b, _glow)
      ..drawLine(a, b, _core);
  }
}

/// A puff of white gunpowder smoke at a muzzle: a few round clouds that
/// swell, drift up and fade.
class SmokePuffEffect extends PositionComponent {
  SmokePuffEffect({required Vector2 at, this.puff = 1}) : super(position: at, anchor: Anchor.center, priority: 23);

  static const double _duration = 0.9;
  static const List<(double, double, double)> _puffs = [(0, 0, 1), (10, -6, 0.8), (-8, -4, 0.7), (4, -12, 0.6)];

  /// Puff size, 1 for a cannon-sized puff.
  final double puff;
  double _elapsed = 0;
  final ui.Paint _fill = ui.Paint();

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final size = puff;
    final t = math.min(1.0, _elapsed / _duration);
    final fade = 1.0 - t;
    _fill.color = const ui.Color(0xFFE6E4DE).withValues(alpha: 0.75 * fade);
    for (final (dx, dy, r) in _puffs) {
      canvas.drawCircle(ui.Offset(dx * size * (1 + t), dy * size - 26 * size * t), (7 + 14 * t) * r * size, _fill);
    }
  }
}

/// A blast of scalding steam rolling [length] world units forward from a
/// vent: white clouds that swell, rise and fade, hot near the nozzle.
class SteamBlastEffect extends PositionComponent {
  SteamBlastEffect({required Vector2 at, required this.length, required this.direction})
    : super(position: at, priority: 25);

  static const double _duration = 0.8;
  static const int _clouds = 8;

  final double length;

  /// 1 to the right, -1 to the left.
  final double direction;
  double _elapsed = 0;
  final ui.Paint _fill = ui.Paint();

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final t = math.min(1.0, _elapsed / _duration);
    final reach = length * math.min(1.0, t * 1.8);
    for (var i = 0; i < _clouds; i++) {
      final share = i / (_clouds - 1);
      final x = direction * reach * share;
      final y = -math.sin(share * math.pi) * 8 - t * 18 * share;
      final r = (9 + 24 * share) * (0.6 + 0.7 * t);
      final hot = (1 - share) * (1 - t);
      _fill.color = ui.Color.lerp(
        const ui.Color(0xFFEEF0F0),
        const ui.Color(0xFFFFD9B0),
        hot,
      )!.withValues(alpha: 0.85 * (1 - t));
      canvas.drawCircle(ui.Offset(x, y), r, _fill);
    }
  }
}

/// A mine laid by the Minefield ability: it drops onto the ground, blinks
/// while it waits, and fades away if nobody steps on it in time.
class MineEffect extends PositionComponent {
  MineEffect({required Vector2 at, required this.delay}) : super(position: at, priority: 2);

  static const double _dropSeconds = 0.25;
  static const double _fadeSeconds = 0.5;

  /// Seconds before it starts to fall, so a line of mines lands one by one.
  final double delay;
  double _clock = 0;
  double _fade = -1;

  final ui.Paint _fill = ui.Paint();
  final ui.Paint _ink = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2.5;

  /// Time ran out: fade away.
  void fizzle() {
    if (_fade < 0) _fade = _fadeSeconds;
  }

  /// Set off: the explosion takes over.
  void detonate() => removeFromParent();

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_fade >= 0) {
      _fade -= dt;
      if (_fade <= 0) removeFromParent();
    }
  }

  @override
  void render(ui.Canvas canvas) {
    final falling = _clock - delay;
    if (falling < 0) return;
    final drop = math.min(1.0, falling / _dropSeconds);
    final fade = _fade >= 0 ? (_fade / _fadeSeconds).clamp(0.0, 1.0) : 1.0;
    canvas
      ..save()
      ..translate(0, -60 * (1 - drop * drop));
    _fill.color = const ui.Color(0xFF3A3533).withValues(alpha: fade);
    final body = ui.Rect.fromCenter(center: const ui.Offset(0, -4), width: 26, height: 12);
    canvas
      ..drawOval(body, _fill)
      ..drawOval(body, _ink);
    _fill.color = GamePalette.bronze.withValues(alpha: fade);
    canvas.drawCircle(const ui.Offset(0, -9), 5, _fill);
    final blink = drop >= 1 && math.sin(_clock * 9) > 0 ? 1.0 : 0.25;
    _fill.color = const ui.Color(0xFFFF5A3A).withValues(alpha: fade * blink);
    canvas
      ..drawCircle(const ui.Offset(0, -10), 2.6, _fill)
      ..restore();
  }
}

/// Red marker smoke where an artillery call is about to land: a canister
/// on the ground and a column of red puffs that rises and drifts, then
/// fades once the shells are due.
class SmokeMarkerEffect extends PositionComponent {
  SmokeMarkerEffect({required Vector2 at, required this.seconds}) : super(position: at, priority: 22);

  static const double _fadeSeconds = 0.5;
  static const int _puffs = 7;

  /// Seconds the marker burns before it fades.
  final double seconds;
  double _clock = 0;
  final ui.Paint _fill = ui.Paint();
  final ui.Paint _ink = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2;

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_clock >= seconds + _fadeSeconds) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final fade = _clock <= seconds ? 1.0 : (1 - (_clock - seconds) / _fadeSeconds).clamp(0.0, 1.0);
    final grow = math.min(1.0, _clock / 0.4);
    for (var i = 0; i < _puffs; i++) {
      // Each puff loops up the column on its own phase.
      final life = (_clock * 0.9 + i / _puffs) % 1.0;
      final x = math.sin(life * 5 + i) * 6 + life * 18;
      final y = -8 - life * 120 * grow;
      final r = (7 + life * 16) * grow;
      _fill.color = const ui.Color(0xFFE2543F).withValues(alpha: 0.6 * (1 - life) * fade);
      canvas.drawCircle(ui.Offset(x, y), r, _fill);
    }
    _fill.color = const ui.Color(0xFF3A3D40).withValues(alpha: fade);
    final can = ui.Rect.fromCenter(center: const ui.Offset(0, -6), width: 10, height: 14);
    canvas
      ..drawRect(can, _fill)
      ..drawRect(can, _ink);
  }
}

/// A smoke screen: grey clouds billow out to [radius] on both sides of a
/// tank, hang over the fight for [seconds] and thin out.
class SmokeScreenEffect extends PositionComponent {
  SmokeScreenEffect({required Vector2 at, required this.radius, required this.seconds})
    : super(position: at, priority: 12);

  static const double _growSeconds = 0.5;
  static const double _fadeSeconds = 1.0;
  static const int _clouds = 11;

  final double radius;
  final double seconds;
  double _clock = 0;
  final ui.Paint _fill = ui.Paint();

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_clock >= seconds) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final g = math.min(1.0, _clock / _growSeconds);
    final grow = 1 - (1 - g) * (1 - g);
    final fade = ((seconds - _clock) / _fadeSeconds).clamp(0.0, 1.0);
    for (var i = 0; i < _clouds; i++) {
      final share = i / (_clouds - 1) * 2 - 1;
      // Fixed scatter per cloud, a slow drift over time.
      final jitter = math.sin(i * 12.9898) * 0.5;
      final x = share * radius * grow + math.sin(_clock * 0.8 + i) * 6;
      final y = -24 - (1 - share.abs()) * 46 - jitter * 30 - _clock * 3;
      final r = (26 + (1 - share.abs()) * 22 + jitter * 10) * (0.4 + 0.6 * grow);
      final tone = i.isEven ? const ui.Color(0xFFD9DCDD) : const ui.Color(0xFFBFC4C6);
      _fill.color = tone.withValues(alpha: 0.38 * fade);
      canvas.drawCircle(ui.Offset(x, y), r, _fill);
    }
  }
}

/// The blinding pop of a stun grenade: a white core and a ring of short
/// rays that flare out and vanish.
class FlashBurstEffect extends PositionComponent {
  FlashBurstEffect({required Vector2 at, required this.radius})
    : super(position: at, anchor: Anchor.center, priority: 26);

  static const double _duration = 0.35;
  static const int _rays = 10;

  final double radius;
  double _elapsed = 0;
  final ui.Paint _fill = ui.Paint();
  final ui.Paint _ray = ui.Paint()
    ..strokeCap = ui.StrokeCap.round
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
    final r = radius * (0.4 + 0.6 * t);
    _fill.color = const ui.Color(0xFFFFFFFF).withValues(alpha: 0.65 * fade);
    canvas.drawCircle(ui.Offset.zero, r, _fill);
    _fill.color = GamePalette.amberLight.withValues(alpha: 0.9 * fade);
    canvas.drawCircle(ui.Offset.zero, 10 + 8 * fade, _fill);
    _ray.color = const ui.Color(0xFFFFFFFF).withValues(alpha: fade);
    for (var i = 0; i < _rays; i++) {
      final angle = i * math.pi * 2 / _rays;
      final inner = r * 0.55;
      final outer = r * 1.05;
      canvas.drawLine(
        ui.Offset(math.cos(angle) * inner, math.sin(angle) * inner * 0.7),
        ui.Offset(math.cos(angle) * outer, math.sin(angle) * outer * 0.7),
        _ray,
      );
    }
  }
}

/// The transport plane of an airborne drop: a high-winged cargo plane with
/// the side's colour on its tail fin that crosses the sky at [y] from
/// [fromX] to [toX], propellers blurring.
class TransportPlaneEffect extends PositionComponent {
  TransportPlaneEffect({
    required double fromX,
    required this.toX,
    required double y,
    required this.speed,
    required this.teamColor,
  }) : _direction = toX >= fromX ? 1 : -1,
       super(position: Vector2(fromX, y), priority: 30);

  final double toX;

  /// World units per second.
  final double speed;

  /// Painted on the tail fin.
  final ui.Color teamColor;
  final double _direction;
  double _clock = 0;

  static final ui.Paint _ink = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3.5
    ..strokeJoin = ui.StrokeJoin.round;
  static final ui.Paint _hull = ui.Paint()..color = const ui.Color(0xFF6F7A4E);
  static final ui.Paint _hullDark = ui.Paint()..color = const ui.Color(0xFF4F5838);
  static final ui.Paint _metal = ui.Paint()..color = const ui.Color(0xFF3A3D40);
  static final ui.Paint _glass = ui.Paint()..color = const ui.Color(0xFF9FD3E6);
  static final ui.Paint _blur = ui.Paint()..color = const ui.Color(0x66D6DCE2);
  final ui.Paint _team = ui.Paint();

  static final ui.Path _body = ui.Path()
    ..moveTo(118, 4)
    ..quadraticBezierTo(122, -18, 96, -22)
    ..lineTo(-70, -24)
    ..lineTo(-118, -58)
    ..lineTo(-134, -58)
    ..lineTo(-122, -14)
    ..lineTo(-96, 6)
    ..quadraticBezierTo(-20, 22, 70, 20)
    ..quadraticBezierTo(112, 18, 118, 4)
    ..close();
  static final ui.Path _belly = ui.Path()
    ..moveTo(-96, 6)
    ..quadraticBezierTo(-20, 22, 70, 20)
    ..quadraticBezierTo(112, 18, 118, 4)
    ..lineTo(110, 2)
    ..quadraticBezierTo(0, 12, -100, -2)
    ..close();
  static final ui.Path _cockpit = ui.Path()
    ..moveTo(92, -18)
    ..lineTo(110, -14)
    ..lineTo(112, -6)
    ..lineTo(90, -8)
    ..close();
  static final ui.Path _fin = ui.Path()
    ..moveTo(-112, -54)
    ..lineTo(-126, -54)
    ..lineTo(-118, -30)
    ..lineTo(-106, -30)
    ..close();

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    x += _direction * speed * dt;
    if ((toX - x) * _direction <= 0) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    canvas
      ..save()
      ..translate(0, math.sin(_clock * 1.6) * 3)
      ..scale(_direction, 1);
    _team.color = teamColor;
    canvas
      ..drawPath(_body, _hull)
      ..drawPath(_belly, _hullDark)
      ..drawPath(_body, _ink)
      ..drawPath(_cockpit, _glass)
      ..drawPath(_cockpit, _ink)
      ..drawPath(_fin, _team);
    // Round windows along the cargo hold.
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(ui.Offset(-50 + i * 24.0, -6), 3.5, _glass);
    }
    // High wing seen edge-on, with two engines hanging under it.
    final wing = ui.RRect.fromLTRBR(-40, -32, 52, -22, const ui.Radius.circular(5));
    canvas
      ..drawRRect(wing, _metal)
      ..drawRRect(wing, _ink);
    for (final engineX in const [-6.0, 36.0]) {
      final nacelle = ui.RRect.fromLTRBR(engineX - 14, -26, engineX + 18, -12, const ui.Radius.circular(6));
      final spin = 0.6 + 0.4 * math.sin(_clock * 40 + engineX);
      canvas
        ..drawRRect(nacelle, _hullDark)
        ..drawRRect(nacelle, _ink)
        ..drawOval(ui.Rect.fromCenter(center: ui.Offset(engineX + 21, -19), width: 6, height: 34 * spin), _blur);
    }
    canvas.restore();
  }
}

/// Chain lightning from a tesla coil: a jagged violet-white bolt through
/// [points] (the coil, then each unit struck in turn) that flickers and
/// fades.
class LightningEffect extends Component {
  LightningEffect({required List<Vector2> points}) : _points = points, super(priority: 27);

  static const double _duration = 0.35;
  static const int _kinks = 5;

  final List<Vector2> _points;
  final math.Random _random = math.Random();
  double _elapsed = 0;
  double _reshape = 0;
  final ui.Path _bolt = ui.Path();
  static final ui.Paint _glow = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeCap = ui.StrokeCap.round;
  static final ui.Paint _core = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeCap = ui.StrokeCap.round;

  @override
  void onLoad() => _shape();

  /// A new jagged route through the same points, so the bolt crackles.
  void _shape() {
    _bolt.reset();
    for (var i = 0; i < _points.length; i++) {
      final point = _points[i];
      if (i == 0) {
        _bolt.moveTo(point.x, point.y);
        continue;
      }
      final from = _points[i - 1];
      for (var k = 1; k < _kinks; k++) {
        final t = k / _kinks;
        final jitter = (_random.nextDouble() - 0.5) * 26;
        _bolt.lineTo(from.x + (point.x - from.x) * t, from.y + (point.y - from.y) * t + jitter);
      }
      _bolt.lineTo(point.x, point.y);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    _reshape -= dt;
    if (_reshape <= 0) {
      _reshape = 0.06;
      _shape();
    }
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final fade = 1.0 - math.min(1.0, _elapsed / _duration);
    _glow
      ..color = const ui.Color(0xFF8E5CF0).withValues(alpha: 0.6 * fade)
      ..strokeWidth = 12;
    _core
      ..color = const ui.Color(0xFFF2ECFF).withValues(alpha: fade)
      ..strokeWidth = 3.5;
    canvas
      ..drawPath(_bolt, _glow)
      ..drawPath(_bolt, _core);
    for (final point in _points.skip(1)) {
      _glow.strokeWidth = 4;
      canvas.drawCircle(ui.Offset(point.x, point.y), 10 + 8 * fade, _glow);
    }
  }
}

/// The Orbital Lance: a column of violet light that drops from the top of
/// the sky onto [fromX], sweeps to [toX] over [seconds] and fades, leaving a
/// glowing scorch on the ground where it stands.
class OrbitalBeamEffect extends PositionComponent {
  OrbitalBeamEffect({required this.fromX, required this.toX, required this.seconds, required this.radius})
    : super(position: Vector2(fromX, 0), priority: 28);

  static const double _dropSeconds = 0.25;
  static const double _fadeSeconds = 0.35;

  final double fromX;
  final double toX;
  final double seconds;
  final double radius;
  double _clock = 0;
  final ui.Paint _fill = ui.Paint();

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    x = fromX + (toX - fromX) * math.min(1.0, _clock / seconds);
    if (_clock >= seconds + _fadeSeconds) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    const ground = 560.0;
    final drop = math.min(1.0, _clock / _dropSeconds);
    final fade = _clock <= seconds ? 1.0 : (1 - (_clock - seconds) / _fadeSeconds).clamp(0.0, 1.0);
    final flicker = 0.85 + 0.15 * math.sin(_clock * 40);
    final bottom = ground * drop;
    final half = radius * 0.55 * flicker;
    _fill.color = const ui.Color(0xFF8E5CF0).withValues(alpha: 0.35 * fade);
    canvas.drawRect(ui.Rect.fromLTRB(-half * 1.8, 0, half * 1.8, bottom), _fill);
    _fill.color = const ui.Color(0xFFB98CFF).withValues(alpha: 0.7 * fade);
    canvas.drawRect(ui.Rect.fromLTRB(-half, 0, half, bottom), _fill);
    _fill.color = const ui.Color(0xFFF2ECFF).withValues(alpha: 0.95 * fade);
    canvas.drawRect(ui.Rect.fromLTRB(-half * 0.35, 0, half * 0.35, bottom), _fill);
    if (drop < 1) return;
    // The scorch where it touches down.
    _fill.color = const ui.Color(0xFFB98CFF).withValues(alpha: 0.6 * fade);
    canvas.drawOval(ui.Rect.fromCenter(center: const ui.Offset(0, ground), width: radius * 2.6, height: 22), _fill);
    _fill.color = const ui.Color(0xFFF2ECFF).withValues(alpha: 0.8 * fade);
    canvas.drawOval(ui.Rect.fromCenter(center: const ui.Offset(0, ground), width: radius * 1.2, height: 10), _fill);
  }
}
