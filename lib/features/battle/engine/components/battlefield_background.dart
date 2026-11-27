import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/era_config.dart';
import '../game/battlefield_layout.dart';
import 'backdrop_theme.dart';

/// Living backdrop behind the battle, back to front:
///
/// * sky and a sun whose glow breathes and whose rays turn slowly;
/// * clouds drifting with the wind;
/// * the era's landmarks on the horizon (smoking volcanoes, sun temples,
///   castles with flags), see [BackdropStyle];
/// * three ranges of hills, trees swaying on the nearest one;
/// * the ground, with grass that bends in the wind;
/// * now and then a flock of birds, and specks (embers, dust, pollen)
///   drifting in the air.
///
/// Far layers move slower than the camera (parallax), so dragging the
/// battlefield gives depth. The scene follows the player's era
/// ([showStyle]) and fades into the new one over a couple of seconds.
///
/// Paths are built once in [onLoad]; each frame only moves and tints them.
class BattlefieldBackground extends PositionComponent {
  BattlefieldBackground({
    required BattlefieldLayout layout,
    required this.viewLeft,
    required this.viewWidth,
    required BackdropStyle style,
    int seed = 7,
  }) : _style = style,
       _previous = style,
       _random = math.Random(seed),
       super(size: Vector2(layout.worldWidth, BattlefieldLayout.worldHeight), priority: -100);

  /// Left edge and width of the visible world, read every frame.
  final double Function() viewLeft;
  final double Function() viewWidth;
  final math.Random _random;

  static const double _groundY = BattlefieldLayout.groundY;
  static const double _margin = 600;
  static const double _fadeSeconds = 2.4;

  // Parallax: how much of the camera movement a layer follows.
  static const double _cloudDepth = 0.12;
  static const double _landmarkDepth = 0.22;
  static const double _farDepth = 0.38;
  static const double _midDepth = 0.58;
  static const double _nearDepth = 0.8;

  BackdropStyle _style;
  BackdropStyle _previous;
  double _fade = 1;
  double _time = 0;

  late final ui.Path _farHills;
  late final ui.Path _midHills;
  late final ui.Path _nearHills;
  late final ui.Path _cloud;
  late final ui.Path _rays;
  final List<_Cloud> _clouds = [];
  final List<_Tree> _trees = [];
  final List<_Mote> _motes = [];
  final List<double> _pebbles = [];
  final _Flock _flock = _Flock();

  final ui.Paint _fill = ui.Paint();
  final ui.Paint _stroke = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _sky = ui.Paint();
  ui.Color? _skyTop;
  ui.Color? _skyBottom;

  BackdropStyle get style => _style;

  /// Moves the scene to [style] with a cross-fade (no-op if already there).
  void showStyle(BackdropStyle style) {
    if (style == _style) return;
    _previous = _blendedStyleForFade();
    _style = style;
    _fade = 0;
  }

  BackdropStyle _blendedStyleForFade() => _fade < 0.5 ? _previous : _style;

  @override
  void onLoad() {
    final width = size.x;
    _farHills = _hills(width, base: 168, amplitude: 58, wavelength: 520, phase: 0.6);
    _midHills = _hills(width, base: 112, amplitude: 40, wavelength: 380, phase: 1.7);
    _nearHills = _hills(width, base: 62, amplitude: 28, wavelength: 300, phase: 2.1);
    _cloud = ui.Path()
      ..addOval(const ui.Rect.fromLTWH(-60, -14, 72, 40))
      ..addOval(const ui.Rect.fromLTWH(-26, -34, 64, 56))
      ..addOval(const ui.Rect.fromLTWH(14, -18, 62, 42))
      ..addOval(const ui.Rect.fromLTWH(-80, 2, 170, 26));
    _rays = ui.Path();
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final b = a + 0.12;
      _rays
        ..moveTo(math.cos(a - 0.12) * 70, math.sin(a - 0.12) * 70)
        ..lineTo(math.cos(a) * 190, math.sin(a) * 190)
        ..lineTo(math.cos(b) * 70, math.sin(b) * 70)
        ..close();
    }
    final layerSpan = width + _margin;
    for (var i = 0; i < 8; i++) {
      _clouds.add(
        _Cloud(
          x: layerSpan * i / 8 + _random.nextDouble() * 120,
          y: 70 + _random.nextDouble() * 170,
          scale: 0.6 + _random.nextDouble() * 0.8,
          speed: 5 + _random.nextDouble() * 9,
        ),
      );
    }
    for (var u = 120.0; u < width; u += 220 + _random.nextDouble() * 180) {
      _trees.add(
        _Tree(
          u: u,
          height: 26 + _random.nextDouble() * 22,
          crown: 16 + _random.nextDouble() * 10,
          phase: _random.nextDouble() * math.pi * 2,
          pine: _random.nextBool(),
        ),
      );
    }
    for (var i = 0; i < 26; i++) {
      _motes.add(
        _Mote(
          x: _random.nextDouble(),
          y: 200 + _random.nextDouble() * 340,
          drift: 8 + _random.nextDouble() * 16,
          phase: _random.nextDouble() * math.pi * 2,
          size: 1.6 + _random.nextDouble() * 2.2,
        ),
      );
    }
    for (var x = 30.0; x < width; x += 60 + _random.nextDouble() * 90) {
      _pebbles.add(x);
    }
    _flock.wait = 4 + _random.nextDouble() * 6;
  }

  ui.Path _hills(double width, {required double base, required double amplitude, required double wavelength, required double phase}) {
    final path = ui.Path()..moveTo(-_margin, _groundY);
    for (var x = -_margin; x <= width + _margin; x += 32) {
      path.lineTo(x, _hillY(x, base: base, amplitude: amplitude, wavelength: wavelength, phase: phase));
    }
    return path
      ..lineTo(width + _margin, _groundY)
      ..close();
  }

  static double _hillY(double x, {required double base, required double amplitude, required double wavelength, required double phase}) {
    final wave = math.sin(x / wavelength * math.pi * 2 + phase);
    final ripple = math.sin(x / (wavelength * 0.37) + phase * 3) * 0.3;
    return _groundY - base - amplitude * (wave + ripple);
  }

  static double _nearHillY(double u) => _hillY(u, base: 62, amplitude: 28, wavelength: 300, phase: 2.1);

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_fade < 1) _fade = math.min(1, _fade + dt / _fadeSeconds);
    final span = size.x + _margin * 2;
    for (final cloud in _clouds) {
      cloud.x -= cloud.speed * dt;
      if (cloud.x < -_margin) cloud.x += span;
    }
    _flock.update(dt, _random);
  }

  @override
  void render(ui.Canvas canvas) {
    final left = viewLeft();
    final width = math.max(1.0, viewWidth());
    final from = BackdropTheme.of(_previous);
    final to = BackdropTheme.of(_style);
    final k = _fade * _fade * (3 - 2 * _fade);
    ui.Color mix(ui.Color a, ui.Color b) => ui.Color.lerp(a, b, k)!;

    _renderSky(canvas, left, width, mix(from.skyTop, to.skyTop), mix(from.skyBottom, to.skyBottom));
    _renderSun(canvas, left, width, mix(from.sun, to.sun));
    _renderClouds(canvas, left, width);
    if (k < 1) _renderLandmarks(canvas, left, width, _previous, from, 1 - k);
    if (k > 0) _renderLandmarks(canvas, left, width, _style, to, k);
    _layer(canvas, left, _farDepth, _farHills, mix(from.hillFar, to.hillFar));
    _layer(canvas, left, _midDepth, _midHills, mix(from.hillMid, to.hillMid));
    _renderFlock(canvas, left, width);
    _layer(canvas, left, _nearDepth, _nearHills, mix(from.hillNear, to.hillNear));
    _renderTrees(canvas, left, width, mix(from.foliage, to.foliage));
    _renderGround(canvas, left, width);
    _renderMotes(canvas, left, width, mix(from.mote, to.mote), from.moteRise + (to.moteRise - from.moteRise) * k);
  }

  void _renderSky(ui.Canvas canvas, double left, double width, ui.Color top, ui.Color bottom) {
    if (top != _skyTop || bottom != _skyBottom) {
      _skyTop = top;
      _skyBottom = bottom;
      _sky.shader = ui.Gradient.linear(ui.Offset.zero, const ui.Offset(0, _groundY), [top, bottom]);
    }
    canvas.drawRect(ui.Rect.fromLTWH(left - 4, 0, width + 8, _groundY), _sky);
  }

  void _renderSun(ui.Canvas canvas, double left, double width, ui.Color sun) {
    final center = ui.Offset(left + width * 0.74, 128);
    final breath = math.sin(_time * 0.9);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(_time * 0.04);
    _fill.color = sun.withValues(alpha: 0.11 + 0.03 * breath);
    canvas
      ..drawPath(_rays, _fill)
      ..restore();
    _fill.color = sun.withValues(alpha: 0.28 + 0.05 * breath);
    canvas.drawCircle(center, 92 + 6 * breath, _fill);
    _fill.color = sun.withValues(alpha: 0.5);
    canvas.drawCircle(center, 64, _fill);
    _fill.color = sun;
    canvas.drawCircle(center, 48, _fill);
  }

  void _renderClouds(ui.Canvas canvas, double left, double width) {
    final shift = left * (1 - _cloudDepth);
    for (final cloud in _clouds) {
      final x = shift + cloud.x;
      if (x < left - 200 * cloud.scale || x > left + width + 200 * cloud.scale) continue;
      _fill.color = const ui.Color(0xFFFFFFFF).withValues(alpha: 0.55 + 0.25 * (cloud.scale - 0.6));
      canvas
        ..save()
        ..translate(x, cloud.y + math.sin(_time * 0.3 + cloud.x * 0.01) * 3)
        ..scale(cloud.scale, cloud.scale)
        ..drawPath(_cloud, _fill)
        ..restore();
    }
  }

  // Landmarks ---------------------------------------------------------------

  void _renderLandmarks(ui.Canvas canvas, double left, double width, BackdropStyle style, BackdropTheme theme, double alpha) {
    if (style == BackdropStyle.plains) return;
    final shift = left * (1 - _landmarkDepth);
    // The layer only needs to cover what this depth can ever show.
    final span = (size.x - width) * _landmarkDepth + width;
    final spots = const [0.18, 0.55, 0.9];
    for (var i = 0; i < spots.length; i++) {
      final x = shift + span * spots[i];
      if (x < left - 260 || x > left + width + 260) continue;
      final scale = i == 1 ? 0.86 : 0.68;
      switch (style) {
        case BackdropStyle.volcano:
          _volcano(canvas, x, scale, theme, alpha, i);
        case BackdropStyle.sunTemple:
          _sunTemple(canvas, x, scale, theme, alpha, i);
        case BackdropStyle.castle:
          _castle(canvas, x, scale, theme, alpha, i);
        case BackdropStyle.plains:
          break;
      }
    }
  }

  void _volcano(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 110;
    final top = base - 230 * s;
    final rim = 34 * s;
    final path = ui.Path()
      ..moveTo(x - 210 * s, base)
      ..quadraticBezierTo(x - 90 * s, base - 90 * s, x - rim, top)
      ..lineTo(x + rim, top)
      ..quadraticBezierTo(x + 90 * s, base - 90 * s, x + 210 * s, base)
      ..close();
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(path, _fill);
    // Lava glow in the crater.
    final glow = 0.55 + 0.35 * math.sin(_time * 2.2 + seed);
    _fill.color = const ui.Color(0xFFFF8A3D).withValues(alpha: alpha * glow * 0.8);
    canvas.drawOval(ui.Rect.fromCenter(center: ui.Offset(x, top + 2), width: rim * 2.2, height: 12 * s), _fill);
    // Smoke rising, drifting with the wind.
    for (var p = 0; p < 6; p++) {
      final t = (_time * 0.11 + p / 6 + seed * 0.17) % 1.0;
      final fadeIn = t < 0.12 ? t / 0.12 : 1.0;
      _fill.color = theme.landmarkLight.withValues(alpha: alpha * 0.5 * (1 - t) * fadeIn);
      canvas.drawCircle(
        ui.Offset(x - t * 60 * s + math.sin(t * 7 + p) * 8 * s, top - 10 - t * 190 * s),
        (12 + t * 38) * s,
        _fill,
      );
    }
  }

  void _sunTemple(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 108;
    final path = ui.Path();
    const steps = 6;
    for (var i = 0; i < steps; i++) {
      final w = (190 - i * 28) * s;
      final y = base - i * 26 * s;
      path.addRect(ui.Rect.fromLTRB(x - w / 2, y - 27 * s, x + w / 2, y + 1));
    }
    final apex = base - steps * 26 * s;
    path.addRect(ui.Rect.fromLTRB(x - 14 * s, apex - 20 * s, x + 14 * s, apex + 1));
    // An obelisk beside the temple.
    final ox = x + 150 * s * (seed.isEven ? 1 : -1);
    path
      ..moveTo(ox - 10 * s, base)
      ..lineTo(ox - 7 * s, base - 120 * s)
      ..lineTo(ox, base - 134 * s)
      ..lineTo(ox + 7 * s, base - 120 * s)
      ..lineTo(ox + 10 * s, base)
      ..close();
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(path, _fill);
    // The gold capstone catches the sun.
    final glint = 0.5 + 0.5 * math.sin(_time * 1.6 + seed * 2);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * (0.25 + 0.35 * glint));
    canvas.drawCircle(ui.Offset(x, apex - 12 * s), (18 + 8 * glint) * s, _fill);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha);
    canvas.drawCircle(ui.Offset(x, apex - 12 * s), 7 * s, _fill);
  }

  void _castle(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 112;
    final path = ui.Path();
    void tower(double cx, double w, double h) {
      final top = base - h * s;
      path.addRect(ui.Rect.fromLTRB(cx - w / 2 * s, top, cx + w / 2 * s, base));
      for (var m = -1; m <= 1; m++) {
        path.addRect(ui.Rect.fromLTWH(cx + (m * w / 3 - w / 10) * s, top - 10 * s, w / 5 * s, 11 * s));
      }
    }

    path.addRect(ui.Rect.fromLTRB(x - 110 * s, base - 70 * s, x + 110 * s, base));
    for (var m = -100.0; m <= 90; m += 24) {
      path.addRect(ui.Rect.fromLTWH(x + m * s, base - 80 * s, 12 * s, 11 * s));
    }
    tower(x - 110, 44, 120);
    tower(x + 110, 44, 120);
    tower(x, 56, 170);
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(path, _fill);
    // Flags on the three towers, flapping.
    _stroke
      ..strokeWidth = 2.5
      ..color = theme.landmark.withValues(alpha: alpha);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * 0.9);
    for (final (cx, h) in [(x - 110 * s, 130.0), (x + 110 * s, 130.0), (x, 180.0)]) {
      final poleTop = base - (h + 34) * s;
      final poleBottom = base - (h - 2) * s;
      canvas.drawLine(ui.Offset(cx, poleBottom), ui.Offset(cx, poleTop), _stroke);
      final wave = math.sin(_time * 4 + cx * 0.05 + seed) * 4 * s;
      final flag = ui.Path()
        ..moveTo(cx, poleTop)
        ..quadraticBezierTo(cx + 14 * s, poleTop - 2 * s + wave, cx + 28 * s, poleTop + 5 * s + wave)
        ..quadraticBezierTo(cx + 14 * s, poleTop + 10 * s - wave, cx, poleTop + 13 * s)
        ..close();
      canvas.drawPath(flag, _fill);
    }
  }

  // Hills, trees, ground ----------------------------------------------------

  void _layer(ui.Canvas canvas, double left, double depth, ui.Path path, ui.Color color) {
    _fill.color = color;
    canvas
      ..save()
      ..translate(left * (1 - depth), 0)
      ..drawPath(path, _fill)
      ..restore();
  }

  void _renderTrees(ui.Canvas canvas, double left, double width, ui.Color foliage) {
    final shift = left * (1 - _nearDepth);
    final trunk = GamePalette.woodDark;
    for (final tree in _trees) {
      final x = shift + tree.u;
      if (x < left - 80 || x > left + width + 80) continue;
      final y = _nearHillY(tree.u) + 4;
      final sway = math.sin(_time * 1.3 + tree.phase) * 0.045 + math.sin(_time * 0.37) * 0.02;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(sway);
      _stroke
        ..strokeWidth = 6
        ..color = trunk;
      canvas.drawLine(ui.Offset.zero, ui.Offset(0, -tree.height), _stroke);
      _fill.color = foliage;
      if (tree.pine) {
        final h = tree.height + tree.crown * 1.6;
        final pine = ui.Path()
          ..moveTo(-tree.crown, -tree.height * 0.45)
          ..lineTo(0, -h)
          ..lineTo(tree.crown, -tree.height * 0.45)
          ..close();
        canvas.drawPath(pine, _fill);
      } else {
        canvas
          ..drawCircle(ui.Offset(0, -tree.height - tree.crown * 0.4), tree.crown, _fill)
          ..drawCircle(ui.Offset(-tree.crown * 0.7, -tree.height + tree.crown * 0.1), tree.crown * 0.75, _fill)
          ..drawCircle(ui.Offset(tree.crown * 0.7, -tree.height + tree.crown * 0.1), tree.crown * 0.75, _fill);
      }
      canvas.restore();
    }
  }

  void _renderGround(ui.Canvas canvas, double left, double width) {
    final from = left - 8;
    final to = left + width + 8;
    _fill.color = GamePalette.ground;
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY, to, size.y), _fill);
    _fill.color = GamePalette.groundDark;
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY + 46, to, _groundY + 60), _fill);
    _fill.color = GamePalette.grass;
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY, to, _groundY + 12), _fill);
    // Pebbles on the path.
    _fill.color = GamePalette.groundDark;
    for (final x in _pebbles) {
      if (x < from || x > to) continue;
      final r = 2.5 + (x * 13 % 7) / 2;
      canvas.drawOval(ui.Rect.fromCenter(center: ui.Offset(x, _groundY + 26 + (x * 7 % 30)), width: r * 3, height: r * 1.6), _fill);
    }
    // Grass tufts bending in the wind; a slow gust sweeps across the field.
    const step = 18.0;
    _stroke.strokeWidth = 3;
    final gust = math.sin(_time * 0.45) * 0.12;
    for (var x = (from / step).floorToDouble() * step; x < to; x += step) {
      final seed = (x * 0.618).abs() % 1;
      final bend = math.sin(_time * 1.9 + x * 0.021) * 0.2 + gust - 0.08;
      for (var b = -1; b <= 1; b++) {
        final h = 8 + seed * 7 + (b == 0 ? 4 : 0);
        final a = bend + b * 0.32;
        final bx = x + b * 3 + seed * 6;
        _stroke.color = b == 0 ? const ui.Color(0xFF8DB04F) : const ui.Color(0xFF6E8E3D);
        canvas.drawLine(ui.Offset(bx, _groundY + 3), ui.Offset(bx + math.sin(a) * h, _groundY + 3 - math.cos(a) * h), _stroke);
      }
    }
  }

  void _renderFlock(ui.Canvas canvas, double left, double width) {
    final flock = _flock;
    if (!flock.flying) return;
    _stroke
      ..strokeWidth = 2.5
      ..color = GamePalette.ink.withValues(alpha: 0.55);
    final across = width + 240;
    final head = flock.direction > 0 ? -120 + flock.progress * across : width + 120 - flock.progress * across;
    for (var i = 0; i < flock.count; i++) {
      final row = (i + 1) ~/ 2;
      final sideSign = i.isOdd ? -1 : 1;
      final x = left + head - flock.direction * row * 26;
      final y = flock.y + sideSign * row * 14 + math.sin(_time * 1.5 + i) * 3;
      final flap = math.sin(_time * 10 + i * 1.7) * 6;
      final path = ui.Path()
        ..moveTo(x - 9, y - flap)
        ..quadraticBezierTo(x - 4, y - 2, x, y + 1)
        ..quadraticBezierTo(x + 4, y - 2, x + 9, y - flap);
      canvas.drawPath(path, _stroke);
    }
  }

  void _renderMotes(ui.Canvas canvas, double left, double width, ui.Color color, double rise) {
    for (final mote in _motes) {
      final x = left + ((mote.x * width - mote.drift * _time) % width + width) % width;
      final travel = 340.0;
      final up = (_time * rise + mote.phase * 60) % travel;
      final y = mote.y - up + math.sin(_time * 0.9 + mote.phase) * 10;
      if (y > _groundY || y < 40) continue;
      final edge = math.min(1.0, math.min(up / 40, (travel - up) / 40));
      final flicker = 0.45 + 0.35 * math.sin(_time * 3 + mote.phase * 4);
      _fill.color = color.withValues(alpha: (flicker * edge).clamp(0.0, 1.0));
      canvas.drawCircle(ui.Offset(x, y), mote.size, _fill);
    }
  }
}

class _Cloud {
  _Cloud({required this.x, required this.y, required this.scale, required this.speed});

  double x;
  final double y;
  final double scale;
  final double speed;
}

class _Tree {
  _Tree({required this.u, required this.height, required this.crown, required this.phase, required this.pine});

  final double u;
  final double height;
  final double crown;
  final double phase;
  final bool pine;
}

class _Mote {
  _Mote({required this.x, required this.y, required this.drift, required this.phase, required this.size});

  /// Share of the view width at time zero.
  final double x;
  final double y;
  final double drift;
  final double phase;
  final double size;
}

/// A small flock of birds that crosses the view now and then.
class _Flock {
  double wait = 6;
  double progress = 0;
  double speed = 0.08;
  double direction = 1;
  double y = 160;
  int count = 4;

  bool get flying => wait <= 0;

  void update(double dt, math.Random random) {
    if (wait > 0) {
      wait -= dt;
      if (wait <= 0) {
        progress = 0;
        direction = random.nextBool() ? 1 : -1;
        y = 110 + random.nextDouble() * 130;
        count = 3 + random.nextInt(3);
        speed = 0.05 + random.nextDouble() * 0.04;
      }
      return;
    }
    progress += speed * dt;
    if (progress >= 1) wait = 10 + random.nextDouble() * 12;
  }
}
