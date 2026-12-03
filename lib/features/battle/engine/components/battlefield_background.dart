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
///   castles with flags, factories, a city skyline, a megacity), see
///   [BackdropStyle];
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

  /// Lantern glows, so they do not disturb the fill a landmark is drawn with.
  final ui.Paint _glowFill = ui.Paint();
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

  ui.Path _hills(
    double width, {
    required double base,
    required double amplitude,
    required double wavelength,
    required double phase,
  }) {
    final path = ui.Path()..moveTo(-_margin, _groundY);
    for (var x = -_margin; x <= width + _margin; x += 32) {
      path.lineTo(x, _hillY(x, base: base, amplitude: amplitude, wavelength: wavelength, phase: phase));
    }
    return path
      ..lineTo(width + _margin, _groundY)
      ..close();
  }

  static double _hillY(
    double x, {
    required double base,
    required double amplitude,
    required double wavelength,
    required double phase,
  }) {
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
    _renderClouds(canvas, left, width, mix(from.cloud, to.cloud));
    if (k < 1) _renderLandmarks(canvas, left, width, _previous, from, 1 - k);
    if (k > 0) _renderLandmarks(canvas, left, width, _style, to, k);
    _layer(canvas, left, _farDepth, _farHills, mix(from.hillFar, to.hillFar));
    _layer(canvas, left, _midDepth, _midHills, mix(from.hillMid, to.hillMid));
    _renderFlock(canvas, left, width);
    _layer(canvas, left, _nearDepth, _nearHills, mix(from.hillNear, to.hillNear));
    _renderTrees(canvas, left, width, mix(from.foliage, to.foliage), mix(from.trunk, to.trunk));
    _renderGround(canvas, left, width, from, to, k);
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

  void _renderClouds(ui.Canvas canvas, double left, double width, ui.Color color) {
    final shift = left * (1 - _cloudDepth);
    for (final cloud in _clouds) {
      final x = shift + cloud.x;
      if (x < left - 200 * cloud.scale || x > left + width + 200 * cloud.scale) continue;
      _fill.color = color.withValues(alpha: 0.55 + 0.25 * (cloud.scale - 0.6));
      canvas
        ..save()
        ..translate(x, cloud.y + math.sin(_time * 0.3 + cloud.x * 0.01) * 3)
        ..scale(cloud.scale, cloud.scale)
        ..drawPath(_cloud, _fill)
        ..restore();
    }
  }

  // Landmarks ---------------------------------------------------------------

  void _renderLandmarks(
    ui.Canvas canvas,
    double left,
    double width,
    BackdropStyle style,
    BackdropTheme theme,
    double alpha,
  ) {
    // The later underworld styles draw a Hạ Giới style's shapes in their own colours.
    style = style.shape;
    if (style == BackdropStyle.plains) return;
    if (style == BackdropStyle.harbor) _sea(canvas, left, width, theme, alpha);
    if (style == BackdropStyle.foundry) _railway(canvas, left, width, theme, alpha);
    if (style == BackdropStyle.city) _skyline(canvas, left, width, theme, alpha);
    if (style == BackdropStyle.future) _megacity(canvas, left, width, theme, alpha);
    if (style == BackdropStyle.brimstone) _lavaRiver(canvas, left, width, alpha);
    if (style == BackdropStyle.netherRiver) _ghostRiver(canvas, left, width, alpha);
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
        case BackdropStyle.harbor:
          if (i == 1) {
            _lighthouse(canvas, x, scale, theme, alpha);
          } else {
            _ship(canvas, x + math.sin(_time * 0.05 + i) * 40, scale, theme, alpha, i);
          }
        case BackdropStyle.foundry:
          _foundry(canvas, x, scale, theme, alpha, i);
        case BackdropStyle.city:
          if (i == 1) {
            _tvTower(canvas, x, scale, theme, alpha);
          } else {
            _highRises(canvas, x, scale, theme, alpha, i);
          }
        case BackdropStyle.future:
          if (i == 1) {
            _spaceElevator(canvas, x, scale, theme, alpha);
          } else {
            _spires(canvas, x, scale, theme, alpha, i);
          }
        case BackdropStyle.brimstone:
          if (i == 1) {
            _volcano(canvas, x, scale, theme, alpha, i);
          } else {
            _crag(canvas, x, scale, theme, alpha, i);
          }
        case BackdropStyle.netherRiver:
          if (i == 1) {
            _naiHaBridge(canvas, x, scale, theme, alpha);
          } else {
            _boneGate(canvas, x, scale, theme, alpha, i);
          }
        case BackdropStyle.plains ||
            BackdropStyle.judgmentHalls ||
            BackdropStyle.fireSea ||
            BackdropStyle.soulFoundry ||
            BackdropStyle.steelPrison ||
            BackdropStyle.voidAbyss:
          // Plains have no landmarks; the later underworld styles were mapped
          // to their shapes above.
          break;
      }
    }
  }

  /// A river of lava along the horizon, behind the hills, its surface
  /// crawling with brighter streaks.
  void _lavaRiver(ui.Canvas canvas, double left, double width, double alpha) {
    const top = _groundY - 150;
    _fill.color = const ui.Color(0xFFE2401E).withValues(alpha: alpha);
    canvas.drawRect(ui.Rect.fromLTRB(left - 8, top, left + width + 8, _groundY - 40), _fill);
    _fill.color = const ui.Color(0xFFFF8A2B).withValues(alpha: alpha * 0.8);
    canvas.drawRect(ui.Rect.fromLTRB(left - 8, top, left + width + 8, top + 10), _fill);
    _stroke.strokeWidth = 3;
    for (var i = 0; i < 16; i++) {
      final x = left + ((i * 0.37 % 1) * width + _time * 4 * (1 + i % 3)) % width;
      final y = top + 14 + (i * 0.61 % 1) * 56;
      final shine = 0.35 + 0.5 * math.max(0, math.sin(_time * 1.1 + i * 2.1));
      _stroke.color = const ui.Color(0xFFFFD27A).withValues(alpha: alpha * shine);
      canvas.drawLine(ui.Offset(x - 12, y), ui.Offset(x + 12, y), _stroke);
    }
  }

  /// The river of oblivion along the horizon: pale ghost water with soul
  /// lights drifting slowly downstream and ripples catching the light.
  void _ghostRiver(ui.Canvas canvas, double left, double width, double alpha) {
    const top = _groundY - 150;
    _fill.color = const ui.Color(0xFF8E7CB8).withValues(alpha: alpha);
    canvas.drawRect(ui.Rect.fromLTRB(left - 8, top, left + width + 8, _groundY - 40), _fill);
    _fill.color = const ui.Color(0xFFB9A8E8).withValues(alpha: alpha * 0.8);
    canvas.drawRect(ui.Rect.fromLTRB(left - 8, top, left + width + 8, top + 8), _fill);
    _stroke.strokeWidth = 2.5;
    for (var i = 0; i < 14; i++) {
      final x = left + ((i * 0.41 % 1) * width + _time * 6 * (1 + i % 3)) % width;
      final y = top + 16 + (i * 0.67 % 1) * 54;
      final shine = 0.3 + 0.45 * math.max(0, math.sin(_time * 0.9 + i * 1.7));
      _stroke.color = const ui.Color(0xFFE9E2FF).withValues(alpha: alpha * shine);
      canvas.drawLine(ui.Offset(x - 14, y), ui.Offset(x + 14, y), _stroke);
    }
    for (var i = 0; i < 6; i++) {
      final x = left + ((i * 0.29 % 1) * width + _time * 10) % width;
      final y = top + 28 + (i * 0.53 % 1) * 40 + math.sin(_time * 1.3 + i) * 4;
      final glow = 0.5 + 0.4 * math.sin(_time * 2 + i * 1.3);
      _fill.color = const ui.Color(0xFFE9E2FF).withValues(alpha: alpha * 0.25 * glow);
      canvas.drawCircle(ui.Offset(x, y), 12, _fill);
      _fill.color = const ui.Color(0xFFF4F0FF).withValues(alpha: alpha * glow);
      canvas.drawCircle(ui.Offset(x, y), 4, _fill);
    }
  }

  /// The stone bridge of Nại Hà arching over the river, lanterns glowing
  /// on its railing.
  void _naiHaBridge(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha) {
    final base = _groundY - 100;
    final half = 330 * s;
    final rise = 120 * s;
    final deck = ui.Path()
      ..moveTo(x - half, base)
      ..quadraticBezierTo(x, base - rise * 2, x + half, base)
      ..lineTo(x + half - 30 * s, base)
      ..quadraticBezierTo(x, base - rise * 1.55, x - half + 30 * s, base)
      ..close();
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(deck, _fill);
    // Piers down into the water.
    for (final dx in const [-0.62, 0.62]) {
      canvas.drawRect(ui.Rect.fromLTWH(x + dx * half - 14 * s, base - 30 * s, 28 * s, 70 * s), _fill);
    }
    // Railing posts with lanterns along the arch.
    for (var i = 1; i < 6; i++) {
      final t = i / 6;
      final px = x - half + 2 * half * t;
      final py = base - rise * 2 * 2 * t * (1 - t) - 6 * s;
      canvas.drawRect(ui.Rect.fromLTWH(px - 3 * s, py - 30 * s, 6 * s, 30 * s), _fill);
      final glow = 0.6 + 0.3 * math.sin(_time * 2.2 + i);
      _glowFill.color = theme.landmarkLight.withValues(alpha: alpha * 0.3 * glow);
      canvas.drawCircle(ui.Offset(px, py - 36 * s), 14 * s, _glowFill);
      _glowFill.color = const ui.Color(0xFFFFD27A).withValues(alpha: alpha * glow);
      canvas.drawCircle(ui.Offset(px, py - 36 * s), 5 * s, _glowFill);
    }
  }

  /// A three-roofed gate of black timber on bone pillars, its eaves
  /// curling up, with a soul lantern under the middle roof.
  void _boneGate(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 110;
    final tall = (seed.isEven ? 230 : 200) * s;
    _fill.color = theme.landmark.withValues(alpha: alpha);
    for (final dx in const [-70.0, -24.0, 24.0, 70.0]) {
      final h = dx.abs() > 40 ? tall * 0.62 : tall * 0.82;
      canvas.drawRect(ui.Rect.fromLTWH(x + dx * s - 7 * s, base - h, 14 * s, h), _fill);
    }
    void roof(double cx, double y, double halfWidth) {
      final path = ui.Path()
        ..moveTo(cx - halfWidth - 16 * s, y - 14 * s)
        ..quadraticBezierTo(cx - halfWidth * 0.6, y, cx, y - 26 * s)
        ..quadraticBezierTo(cx + halfWidth * 0.6, y, cx + halfWidth + 16 * s, y - 14 * s)
        ..lineTo(cx + halfWidth, y + 8 * s)
        ..lineTo(cx - halfWidth, y + 8 * s)
        ..close();
      canvas.drawPath(path, _fill);
    }

    roof(x, base - tall * 0.86, 56 * s);
    roof(x - 60 * s, base - tall * 0.66, 34 * s);
    roof(x + 60 * s, base - tall * 0.66, 34 * s);
    final glow = 0.55 + 0.35 * math.sin(_time * 1.7 + seed);
    _glowFill.color = theme.landmarkLight.withValues(alpha: alpha * 0.35 * glow);
    canvas.drawCircle(ui.Offset(x, base - tall * 0.62), 20 * s, _glowFill);
    _glowFill.color = theme.landmarkLight.withValues(alpha: alpha * glow);
    canvas.drawCircle(ui.Offset(x, base - tall * 0.62), 7 * s, _glowFill);
  }

  /// A cluster of black rock needles with glowing cracks.
  void _crag(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 110;
    final spires = [(-90.0, 150.0, 34.0), (-30.0, 240.0, 40.0), (40.0, 190.0, 36.0), (100.0, 120.0, 30.0)];
    _fill.color = theme.landmark.withValues(alpha: alpha);
    for (final (dx, h, w) in spires) {
      final lean = seed.isEven ? 0.12 : -0.12;
      final path = ui.Path()
        ..moveTo(x + (dx - w) * s, base)
        ..lineTo(x + (dx + lean * h) * s, base - h * s)
        ..lineTo(x + (dx + w) * s, base)
        ..close();
      canvas.drawPath(path, _fill);
    }
    final glow = 0.5 + 0.35 * math.sin(_time * 1.8 + seed);
    _stroke
      ..strokeWidth = 3 * s
      ..color = const ui.Color(0xFFFF8A2B).withValues(alpha: alpha * glow);
    for (final (dx, h, _) in spires) {
      canvas.drawLine(
        ui.Offset(x + (dx - 6) * s, base - h * 0.2 * s),
        ui.Offset(x + (dx + 4) * s, base - h * 0.55 * s),
        _stroke,
      );
    }
  }

  /// A stable pseudo-random number in [0, 1) for [k].
  static double _hash(int k) {
    final v = math.sin(k * 127.1 + 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// A hazy row of tower blocks along the horizon, further back than the
  /// landmarks, with a few windows lit and red lights blinking on the tall
  /// roofs; now and then a jet draws a contrail across the sky.
  void _skyline(ui.Canvas canvas, double left, double width, BackdropTheme theme, double alpha) {
    const base = _groundY - 120;
    const block = 62.0;
    const depth = _landmarkDepth * 0.7;
    final shift = left * (1 - depth);
    final first = ((left - shift) / block).floor() - 1;
    final towers = ui.Path();
    final roofs = <ui.Offset>[];
    for (var k = first; k * block + shift < left + width + block; k++) {
      final x = shift + k * block;
      final w = block * (0.72 + _hash(k + 99) * 0.3);
      final h = 70 + _hash(k) * 150;
      towers.addRect(ui.Rect.fromLTRB(x, base - h, x + w, base));
      if (h > 170) roofs.add(ui.Offset(x + w / 2, base - h));
    }
    _fill.color = ui.Color.lerp(theme.landmark, theme.skyBottom, 0.5)!.withValues(alpha: alpha);
    canvas.drawPath(towers, _fill);
    // Lit windows: a fixed scatter that slowly twinkles.
    for (var k = first; k * block + shift < left + width + block; k++) {
      final x = shift + k * block;
      final h = 70 + _hash(k) * 150;
      for (var w = 0; w < 6; w++) {
        final r = _hash(k * 7 + w);
        final on = math.sin(_time * 0.4 + r * 40) > 0.2;
        if (!on) continue;
        final wx = x + 8 + (r * 3).floor() * 14;
        final wy = base - 16 - (_hash(k * 13 + w) * (h - 30));
        _fill.color = theme.landmarkLight.withValues(alpha: alpha * 0.55);
        canvas.drawRect(ui.Rect.fromLTWH(wx, wy, 6, 8), _fill);
      }
    }
    final blink = math.sin(_time * 3.2) > 0.3;
    if (blink) {
      _fill.color = const ui.Color(0xFFFF4A3A).withValues(alpha: alpha * 0.9);
      for (final roof in roofs) {
        canvas.drawCircle(roof.translate(0, -3), 3, _fill);
      }
    }
    _jet(canvas, left, width, alpha);
  }

  /// A jet crossing high up right to left every so often, its contrail
  /// stretching out behind it and thinning away.
  void _jet(ui.Canvas canvas, double left, double width, double alpha) {
    const every = 28.0;
    const crossing = 16.0;
    final t = (_time + 6) % every / crossing;
    if (t >= 1.25) return;
    final y = 70 + math.sin(_time * 0.05) * 6;
    final jetX = left + width * (1.15 - 1.4 * math.min(t, 1.0));
    final tail = math.min(t, 1.0) * width * 0.9;
    final trailFade = t > 1 ? 1 - (t - 1) / 0.25 : 1.0;
    _stroke.strokeWidth = 3;
    for (var s = 0; s < 6; s++) {
      final a = jetX + 10 + tail * s / 6;
      final b = jetX + 10 + tail * (s + 1) / 6;
      _stroke.color = const ui.Color(0xFFFFFFFF).withValues(alpha: alpha * 0.6 * (1 - s / 6) * trailFade);
      canvas.drawLine(ui.Offset(a, y), ui.Offset(b, y + 0.5), _stroke);
    }
    if (t >= 1) return;
    _fill.color = const ui.Color(0xFF5A626B).withValues(alpha: alpha);
    final jet = ui.Path()
      ..moveTo(jetX - 12, y)
      ..lineTo(jetX + 10, y - 2)
      ..lineTo(jetX + 14, y - 7)
      ..lineTo(jetX + 16, y + 1)
      ..lineTo(jetX + 2, y + 3)
      ..lineTo(jetX - 4, y + 8)
      ..lineTo(jetX - 4, y + 2)
      ..close();
    canvas.drawPath(jet, _fill);
  }

  /// A cluster of high-rises with rows of windows and roof masts.
  void _highRises(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 104;
    final towers = seed == 0
        ? const [(-80.0, 52.0, 230.0), (-20.0, 64.0, 300.0), (50.0, 46.0, 200.0)]
        : const [(-70.0, 58.0, 260.0), (0.0, 44.0, 190.0), (60.0, 60.0, 280.0)];
    final body = ui.Path();
    for (final (dx, w, h) in towers) {
      body.addRect(ui.Rect.fromLTRB(x + (dx - w / 2) * s, base - h * s, x + (dx + w / 2) * s, base));
      body.addRect(ui.Rect.fromLTRB(x + (dx - 1.5) * s, base - (h + 40) * s, x + (dx + 1.5) * s, base - h * s));
    }
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(body, _fill);
    for (final (dx, w, h) in towers) {
      for (var row = 0; row < (h / 22).floor() - 1; row++) {
        for (var col = 0; col < (w / 14).floor() - 1; col++) {
          final r = _hash(seed * 1000 + (dx * 3).round() + row * 17 + col);
          if (math.sin(_time * 0.3 + r * 50) < 0.35) continue;
          _fill.color = theme.landmarkLight.withValues(alpha: alpha * (0.45 + 0.3 * r));
          canvas.drawRect(
            ui.Rect.fromLTWH(x + (dx - w / 2 + 7 + col * 14) * s, base - (h - 10 - row * 22) * s, 6 * s, 9 * s),
            _fill,
          );
        }
      }
      if (math.sin(_time * 3.2 + dx) > 0.3) {
        _fill.color = const ui.Color(0xFFFF4A3A).withValues(alpha: alpha * 0.9);
        canvas.drawCircle(ui.Offset(x + dx * s, base - (h + 42) * s), 4 * s, _fill);
      }
    }
  }

  /// A tall TV tower: a slim shaft, an observation pod and a mast with a
  /// red light on top.
  void _tvTower(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha) {
    final base = _groundY - 104;
    final pod = base - 300 * s;
    final tower = ui.Path()
      ..moveTo(x - 20 * s, base)
      ..lineTo(x - 7 * s, pod + 30 * s)
      ..lineTo(x + 7 * s, pod + 30 * s)
      ..lineTo(x + 20 * s, base)
      ..close()
      ..addOval(ui.Rect.fromCenter(center: ui.Offset(x, pod + 10 * s), width: 62 * s, height: 34 * s))
      ..addRect(ui.Rect.fromLTRB(x - 4 * s, pod - 120 * s, x + 4 * s, pod))
      ..addRect(ui.Rect.fromLTRB(x - 1.5 * s, pod - 170 * s, x + 1.5 * s, pod - 118 * s));
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(tower, _fill);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * 0.7);
    canvas.drawRect(ui.Rect.fromLTRB(x - 26 * s, pod + 6 * s, x + 26 * s, pod + 11 * s), _fill);
    final blink = 0.3 + 0.7 * math.max(0, math.sin(_time * 2.6));
    _fill.color = const ui.Color(0xFFFF4A3A).withValues(alpha: alpha * blink);
    canvas.drawCircle(ui.Offset(x, pod - 172 * s), 5 * s, _fill);
  }

  /// The far edge of a megacity: slim spires in the haze with violet light
  /// strips running up them, and two skyways of hover traffic gliding past.
  void _megacity(ui.Canvas canvas, double left, double width, BackdropTheme theme, double alpha) {
    const base = _groundY - 120;
    const block = 54.0;
    const depth = _landmarkDepth * 0.7;
    final shift = left * (1 - depth);
    final first = ((left - shift) / block).floor() - 1;
    final towers = ui.Path();
    final strips = ui.Path();
    for (var k = first; k * block + shift < left + width + block; k++) {
      final x = shift + k * block;
      final w = block * (0.4 + _hash(k + 41) * 0.35);
      final h = 90 + _hash(k + 7) * 190;
      final top = base - h;
      towers
        ..moveTo(x, base)
        ..lineTo(x, top + 18)
        ..lineTo(x + w / 2, top)
        ..lineTo(x + w, top + 18)
        ..lineTo(x + w, base)
        ..close();
      strips.addRect(ui.Rect.fromLTWH(x + w / 2 - 1.5, top + 22, 3, h - 40));
    }
    _fill.color = ui.Color.lerp(theme.landmark, theme.skyBottom, 0.45)!.withValues(alpha: alpha);
    canvas.drawPath(towers, _fill);
    final glow = 0.35 + 0.2 * math.sin(_time * 1.3);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * glow);
    canvas.drawPath(strips, _fill);
    // Skyways: thin rails with hover cars (light dots) moving both ways.
    for (var lane = 0; lane < 2; lane++) {
      final y = base - 150 - lane * 46.0;
      _stroke
        ..strokeWidth = 2
        ..color = theme.landmark.withValues(alpha: alpha * 0.5);
      canvas.drawLine(ui.Offset(left - 8, y), ui.Offset(left + width + 8, y), _stroke);
      final speed = lane.isEven ? 90.0 : -120.0;
      for (var car = 0; car < 9; car++) {
        final spacing = width / 9;
        final x = left + ((car * spacing + _time * speed) % width + width) % width;
        _fill.color = (car.isEven ? const ui.Color(0xFFF2ECFF) : theme.landmarkLight).withValues(alpha: alpha * 0.85);
        canvas.drawRRect(
          ui.RRect.fromRectAndRadius(
            ui.Rect.fromCenter(center: ui.Offset(x, y - 4), width: 14, height: 5),
            const ui.Radius.circular(3),
          ),
          _fill,
        );
      }
    }
  }

  /// A space elevator: a tether rising out of sight with a ring station
  /// and climbers riding up it.
  void _spaceElevator(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha) {
    final base = _groundY - 104;
    final anchor = ui.Path()
      ..moveTo(x - 60 * s, base)
      ..lineTo(x - 18 * s, base - 70 * s)
      ..lineTo(x + 18 * s, base - 70 * s)
      ..lineTo(x + 60 * s, base)
      ..close();
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas
      ..drawPath(anchor, _fill)
      ..drawRect(ui.Rect.fromLTRB(x - 3 * s, -20, x + 3 * s, base - 60 * s), _fill);
    final ringY = base - 300 * s;
    _stroke
      ..strokeWidth = 7 * s
      ..color = theme.landmark.withValues(alpha: alpha);
    canvas.drawOval(ui.Rect.fromCenter(center: ui.Offset(x, ringY), width: 120 * s, height: 26 * s), _stroke);
    final blink = 0.4 + 0.6 * math.max(0, math.sin(_time * 2.2));
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * blink);
    canvas
      ..drawCircle(ui.Offset(x - 60 * s, ringY), 4 * s, _fill)
      ..drawCircle(ui.Offset(x + 60 * s, ringY), 4 * s, _fill);
    // Climbers riding up the tether, looping.
    for (var c = 0; c < 2; c++) {
      final t = (_time * 0.05 + c * 0.5) % 1.0;
      final y = base - 70 * s - t * (base - 70 * s + 20);
      _fill.color = const ui.Color(0xFFF2ECFF).withValues(alpha: alpha * (1 - t));
      canvas.drawRect(ui.Rect.fromCenter(center: ui.Offset(x, y), width: 10 * s, height: 14 * s), _fill);
    }
  }

  /// Slim white spires with disc crowns and violet light bands.
  void _spires(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 104;
    final spires = seed == 0
        ? const [(-70.0, 26.0, 260.0), (0.0, 34.0, 330.0), (66.0, 22.0, 220.0)]
        : const [(-60.0, 30.0, 300.0), (20.0, 24.0, 240.0), (80.0, 30.0, 280.0)];
    final body = ui.Path();
    for (final (dx, w, h) in spires) {
      final cx = x + dx * s;
      final top = base - h * s;
      body
        ..moveTo(cx - w / 2 * s, base)
        ..lineTo(cx - w * 0.3 * s, top)
        ..lineTo(cx + w * 0.3 * s, top)
        ..lineTo(cx + w / 2 * s, base)
        ..close()
        ..addOval(ui.Rect.fromCenter(center: ui.Offset(cx, top + 30 * s), width: w * 2.2 * s, height: 12 * s))
        ..addRect(ui.Rect.fromLTRB(cx - 1.5 * s, top - 46 * s, cx + 1.5 * s, top));
    }
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(body, _fill);
    for (final (dx, w, h) in spires) {
      final cx = x + dx * s;
      for (var band = 0; band < (h / 50).floor(); band++) {
        final pulse = 0.4 + 0.4 * math.max(0, math.sin(_time * 1.6 - band * 0.7 + dx));
        _fill.color = theme.landmarkLight.withValues(alpha: alpha * pulse);
        canvas.drawRect(
          ui.Rect.fromCenter(center: ui.Offset(cx, base - (40 + band * 50) * s), width: w * 0.8 * s, height: 4 * s),
          _fill,
        );
      }
      if (math.sin(_time * 3 + dx) > 0.2) {
        _fill.color = const ui.Color(0xFFFF4A3A).withValues(alpha: alpha * 0.9);
        canvas.drawCircle(ui.Offset(cx, base - (h + 48) * s), 3.5 * s, _fill);
      }
    }
  }

  /// A railway viaduct along the horizon with a steam train crossing it.
  void _railway(ui.Canvas canvas, double left, double width, BackdropTheme theme, double alpha) {
    const deck = _groundY - 150;
    const arch = 46.0;
    final shift = left * (1 - _landmarkDepth);
    final span = (size.x - width) * _landmarkDepth + width;
    final color = ui.Color.lerp(theme.landmark, theme.hillFar, 0.35)!;
    _fill.color = color.withValues(alpha: alpha);
    final bridge = ui.Path()..addRect(ui.Rect.fromLTRB(left - 8, deck, left + width + 8, deck + 12));
    final first = ((left - shift) / arch).floor() - 1;
    for (var k = first; k * arch + shift < left + width + arch; k++) {
      final x = shift + k * arch;
      bridge.addRect(ui.Rect.fromLTRB(x - 6, deck + 10, x + 6, _groundY - 60));
    }
    canvas.drawPath(bridge, _fill);
    // The train runs right to left and loops round after it leaves the layer.
    const length = 300.0;
    final trainX = shift + span + length - (_time * 38) % (span + length * 2);
    if (trainX < left - length || trainX - length > left + width + length) return;
    _fill.color = const ui.Color(0xFF4A4F56).withValues(alpha: alpha);
    final train = ui.Path()
      ..addRRect(ui.RRect.fromLTRBR(trainX - 70, deck - 34, trainX, deck - 4, const ui.Radius.circular(10)))
      ..addRect(ui.Rect.fromLTRB(trainX - 18, deck - 50, trainX + 8, deck - 4))
      ..addRect(ui.Rect.fromLTRB(trainX - 64, deck - 54, trainX - 54, deck - 30));
    for (var car = 0; car < 3; car++) {
      final x = trainX + 16 + car * 74;
      train.addRRect(ui.RRect.fromLTRBR(x, deck - 34, x + 66, deck - 4, const ui.Radius.circular(4)));
    }
    canvas.drawPath(train, _fill);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * 0.85);
    for (var car = 0; car < 3; car++) {
      for (var w = 0; w < 3; w++) {
        canvas.drawRect(ui.Rect.fromLTWH(trainX + 24 + car * 74 + w * 19, deck - 28, 10, 9), _fill);
      }
    }
    // Smoke from the funnel trails behind the moving train.
    for (var p = 0; p < 6; p++) {
      final t = (_time * 0.6 + p / 6) % 1.0;
      _fill.color = theme.mote.withValues(alpha: alpha * 0.45 * (1 - t));
      canvas.drawCircle(ui.Offset(trainX - 59 + t * 110, deck - 60 - t * 46), 8 + t * 18, _fill);
    }
  }

  /// A factory hall with a sawtooth roof, tall smoking chimneys and windows
  /// glowing with furnace light.
  void _foundry(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final base = _groundY - 100;
    final left = x - 150 * s;
    final right = x + 150 * s;
    final roof = base - 90 * s;
    final hall = ui.Path()
      ..moveTo(left, base)
      ..lineTo(left, roof);
    for (var k = 0; k < 5; k++) {
      final x0 = left + k * 60 * s;
      hall
        ..lineTo(x0 + 40 * s, roof - 34 * s)
        ..lineTo(x0 + 40 * s, roof)
        ..lineTo(x0 + 60 * s, roof);
    }
    hall
      ..lineTo(right, base)
      ..close();
    final stacks = seed == 1
        ? const [(-90.0, 250.0), (-30.0, 300.0), (60.0, 230.0)]
        : const [(-70.0, 240.0), (40.0, 280.0)];
    for (final (dx, h) in stacks) {
      hall.addRect(ui.Rect.fromLTRB(x + (dx - 11) * s, base - h * s, x + (dx + 11) * s, base));
    }
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawPath(hall, _fill);
    final flicker = 0.6 + 0.3 * math.sin(_time * 3.1 + seed * 1.7);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha * flicker);
    for (var k = 0; k < 6; k++) {
      canvas.drawRect(ui.Rect.fromLTWH(left + (14 + k * 48) * s, base - 54 * s, 16 * s, 24 * s), _fill);
    }
    for (final (dx, h) in stacks) {
      final top = base - h * s;
      for (var p = 0; p < 5; p++) {
        final t = (_time * 0.09 + p / 5 + seed * 0.21 + dx * 0.003) % 1.0;
        final fadeIn = t < 0.1 ? t / 0.1 : 1.0;
        _fill.color = ui.Color.lerp(
          theme.mote,
          theme.skyBottom,
          0.35,
        )!.withValues(alpha: alpha * 0.32 * (1 - t) * fadeIn);
        canvas.drawCircle(
          ui.Offset(x + dx * s - t * 80 * s + math.sin(t * 6 + p) * 6 * s, top - 8 - t * 150 * s),
          (10 + t * 34) * s,
          _fill,
        );
      }
    }
  }

  /// The sea on the horizon, behind the hills, with glints of light.
  void _sea(ui.Canvas canvas, double left, double width, BackdropTheme theme, double alpha) {
    const top = _groundY - 160;
    _fill.color = theme.landmark.withValues(alpha: alpha);
    canvas.drawRect(ui.Rect.fromLTRB(left - 8, top, left + width + 8, _groundY - 40), _fill);
    _stroke
      ..strokeWidth = 2.5
      ..color = theme.landmarkLight.withValues(alpha: alpha * 0.7);
    canvas.drawLine(ui.Offset(left - 8, top), ui.Offset(left + width + 8, top), _stroke);
    for (var i = 0; i < 14; i++) {
      final x = left + ((i * 0.37 % 1) * width + _time * 6 * (1 + i % 3)) % width;
      final y = top + 10 + (i * 0.61 % 1) * 60;
      final shine = 0.3 + 0.5 * math.max(0, math.sin(_time * 1.3 + i * 2.1));
      _stroke.color = theme.landmarkLight.withValues(alpha: alpha * shine);
      canvas.drawLine(ui.Offset(x - 9, y), ui.Offset(x + 9, y), _stroke);
    }
  }

  void _ship(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha, int seed) {
    final water = _groundY - 150 + seed * 6.0;
    final bob = math.sin(_time * 1.1 + seed) * 2.5 * s;
    final dir = seed.isEven ? 1.0 : -1.0;
    canvas
      ..save()
      ..translate(x, water + bob)
      ..scale(s * dir, s);
    final hull = ui.Path()
      ..moveTo(-70, -16)
      ..lineTo(70, -16)
      ..lineTo(56, 6)
      ..lineTo(-58, 6)
      ..close();
    _fill.color = const ui.Color(0xFF6A4A33).withValues(alpha: alpha);
    canvas.drawPath(hull, _fill);
    _stroke
      ..strokeWidth = 3
      ..color = const ui.Color(0xFF6A4A33).withValues(alpha: alpha);
    _fill.color = theme.landmarkLight.withValues(alpha: alpha);
    for (final (mx, h) in const [(-30.0, 78.0), (12.0, 96.0), (48.0, 64.0)]) {
      canvas.drawLine(ui.Offset(mx, -16), ui.Offset(mx, -16 - h), _stroke);
      final billow = math.sin(_time * 0.8 + mx) * 3;
      final sail = ui.Path()
        ..moveTo(mx - 20, -22 - h * 0.85)
        ..quadraticBezierTo(mx + 6 + billow, -22 - h * 0.55, mx - 20, -24 - h * 0.2)
        ..lineTo(mx + 18, -24 - h * 0.2)
        ..quadraticBezierTo(mx + 30 + billow, -22 - h * 0.55, mx + 18, -22 - h * 0.85)
        ..close();
      canvas.drawPath(sail, _fill);
    }
    canvas.restore();
  }

  void _lighthouse(ui.Canvas canvas, double x, double s, BackdropTheme theme, double alpha) {
    final base = _groundY - 140;
    final rock = ui.Path()
      ..moveTo(x - 90 * s, base + 30)
      ..quadraticBezierTo(x - 50 * s, base - 20 * s, x, base - 24 * s)
      ..quadraticBezierTo(x + 60 * s, base - 18 * s, x + 96 * s, base + 30)
      ..close();
    _fill.color = const ui.Color(0xFF8C8577).withValues(alpha: alpha);
    canvas.drawPath(rock, _fill);
    final top = base - 190 * s;
    final tower = ui.Path()
      ..moveTo(x - 22 * s, base - 20 * s)
      ..lineTo(x - 13 * s, top)
      ..lineTo(x + 13 * s, top)
      ..lineTo(x + 22 * s, base - 20 * s)
      ..close();
    _fill.color = theme.landmarkLight.withValues(alpha: alpha);
    canvas.drawPath(tower, _fill);
    _fill.color = const ui.Color(0xFFC0524A).withValues(alpha: alpha);
    for (final band in const [0.25, 0.55]) {
      final y = base - 20 * s - (base - 20 * s - top) * band;
      canvas.drawRect(ui.Rect.fromLTRB(x - 19 * s, y - 12 * s, x + 19 * s, y), _fill);
    }
    // Lamp room, glow and a sweeping beam.
    _fill.color = const ui.Color(0xFF3A3533).withValues(alpha: alpha);
    canvas.drawRect(ui.Rect.fromLTRB(x - 16 * s, top - 26 * s, x + 16 * s, top), _fill);
    final lamp = ui.Offset(x, top - 14 * s);
    final pulse = 0.6 + 0.4 * math.sin(_time * 3);
    _fill.color = const ui.Color(0xFFFFE38A).withValues(alpha: alpha * pulse);
    canvas.drawCircle(lamp, 12 * s, _fill);
    final sweep = math.cos(_time * 0.9);
    final reach = 300 * s * sweep;
    final beam = ui.Path()
      ..moveTo(lamp.dx, lamp.dy - 3)
      ..lineTo(lamp.dx + reach, lamp.dy - 26 * s)
      ..lineTo(lamp.dx + reach, lamp.dy + 22 * s)
      ..lineTo(lamp.dx, lamp.dy + 3)
      ..close();
    _fill.color = const ui.Color(0xFFFFF1C4).withValues(alpha: alpha * 0.28 * sweep.abs());
    canvas.drawPath(beam, _fill);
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

  void _renderTrees(ui.Canvas canvas, double left, double width, ui.Color foliage, ui.Color trunk) {
    final shift = left * (1 - _nearDepth);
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

  void _renderGround(ui.Canvas canvas, double left, double width, BackdropTheme a, BackdropTheme b, double k) {
    ui.Color mix(ui.Color x, ui.Color y) => ui.Color.lerp(x, y, k)!;
    final groundDark = mix(a.groundDark, b.groundDark);
    final blade = mix(a.blade, b.blade);
    final bladeDark = mix(a.bladeDark, b.bladeDark);
    final from = left - 8;
    final to = left + width + 8;
    _fill.color = mix(a.ground, b.ground);
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY, to, size.y), _fill);
    _fill.color = groundDark;
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY + 46, to, _groundY + 60), _fill);
    _fill.color = mix(a.grass, b.grass);
    canvas.drawRect(ui.Rect.fromLTRB(from, _groundY, to, _groundY + 12), _fill);
    // Pebbles on the path.
    _fill.color = groundDark;
    for (final x in _pebbles) {
      if (x < from || x > to) continue;
      final r = 2.5 + (x * 13 % 7) / 2;
      canvas.drawOval(
        ui.Rect.fromCenter(center: ui.Offset(x, _groundY + 26 + (x * 7 % 30)), width: r * 3, height: r * 1.6),
        _fill,
      );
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
        _stroke.color = b == 0 ? blade : bladeDark;
        canvas.drawLine(
          ui.Offset(bx, _groundY + 3),
          ui.Offset(bx + math.sin(a) * h, _groundY + 3 - math.cos(a) * h),
          _stroke,
        );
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
