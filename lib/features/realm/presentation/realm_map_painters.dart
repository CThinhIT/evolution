import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/game_palette.dart';
import '../../../data/config/models/realm_config.dart';

/// Puffs of a cloud as (dx, dy, radius), in units of its main radius.
const _puffs = [(0.0, 0.0, 1.0), (-1.05, 0.22, 0.68), (1.1, 0.2, 0.74), (-0.45, -0.38, 0.72), (0.55, -0.32, 0.66)];

void _cloud(Canvas canvas, Offset centre, double radius, Paint paint) {
  for (final (dx, dy, k) in _puffs) {
    canvas.drawCircle(centre + Offset(dx * radius, dy * radius), k * radius, paint);
  }
}

/// The sky the realms float in: golden light falling from heaven at the
/// top, open blue in the middle, a dusk glowing red from the underworld at
/// the bottom. Sun rays sway, clouds drift at two depths above a sea of
/// clouds, and motes of light rise through it all.
class RealmSkyPainter extends CustomPainter {
  RealmSkyPainter(this.time) : super(repaint: time);

  final ValueListenable<double> time;

  static const _far = [
    (y: 0.14, r: 0.05, speed: 0.006, offset: 0.1),
    (y: 0.32, r: 0.04, speed: 0.008, offset: 0.55),
    (y: 0.5, r: 0.045, speed: 0.005, offset: 0.85),
    (y: 0.66, r: 0.035, speed: 0.007, offset: 0.3),
    (y: 0.24, r: 0.03, speed: 0.009, offset: 0.72),
  ];
  static const _near = [
    (y: 0.4, r: 0.07, speed: 0.011, offset: 0.2),
    (y: 0.74, r: 0.06, speed: 0.014, offset: 0.65),
    (y: 0.18, r: 0.055, speed: 0.012, offset: 0.92),
  ];

  /// Solid colours; its alpha changes from draw to draw.
  final Paint _fill = Paint();

  /// Gradients only. A paint's alpha also fades its shader, so gradients get
  /// their own always-opaque paint.
  final Paint _shaded = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      _shaded
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE6AE), Color(0xFFCDE9F1), Color(0xFF93CCE2), Color(0xFF7F88B8), Color(0xFF5E3D58)],
          stops: [0, 0.28, 0.55, 0.82, 1],
        ).createShader(rect),
    );

    // Heaven's light and its rays.
    final heaven = Offset(w * 0.62, -h * 0.2);
    canvas.drawRect(
      rect,
      _shaded
        ..shader = const RadialGradient(
          colors: [Color(0xD9FFF6D8), Color(0x00FFF6D8)],
        ).createShader(Rect.fromCircle(center: heaven, radius: h)),
    );
    _fill.color = const Color(0x17FFFFFF);
    final length = h * 1.7;
    for (var i = 0; i < 9; i++) {
      final a = math.pi / 2 + (i - 4) * 0.19 + 0.03 * math.sin(t * 0.2 + i);
      canvas.drawPath(
        Path()
          ..moveTo(heaven.dx, heaven.dy)
          ..lineTo(heaven.dx + math.cos(a - 0.035) * length, heaven.dy + math.sin(a - 0.035) * length)
          ..lineTo(heaven.dx + math.cos(a + 0.035) * length, heaven.dy + math.sin(a + 0.035) * length)
          ..close(),
        _fill,
      );
    }

    // The underworld's glow from below.
    canvas.drawRect(
      rect,
      _shaded
        ..shader = const RadialGradient(
          colors: [Color(0x80FF6A2B), Color(0x00FF6A2B)],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.9, h * 1.12), radius: h * 0.78)),
    );

    _fill.color = const Color(0x66FFFFFF);
    for (final c in _far) {
      _cloud(canvas, Offset(((c.offset + t * c.speed) % 1.2 - 0.1) * w, c.y * h), c.r * h, _fill);
    }
    _fill.color = const Color(0xB3FFFFFF);
    for (final c in _near) {
      _cloud(canvas, Offset(((c.offset + t * c.speed) % 1.3 - 0.15) * w, c.y * h), c.r * h, _fill);
    }

    // A sea of clouds along the bottom, warmed by the glow beneath.
    _fill.color = const Color(0xCCE8DAEE);
    for (var i = 0; i < 10; i++) {
      final x = ((i / 8 + t * 0.003) % 1.25 - 0.12) * w;
      final r = h * (0.08 + 0.03 * math.pow(math.sin(i * 2.3), 2));
      _cloud(canvas, Offset(x, h * (0.99 + 0.02 * math.sin(i * 1.7))), r, _fill);
    }

    // Motes of light drifting up: gold near heaven, embers near the abyss.
    for (var i = 0; i < 16; i++) {
      final rise = (t * 0.02 + i * 0.173) % 1.0;
      final y = h * (1 - rise);
      final x = ((i * 0.137 + 0.015 * math.sin(t * 0.5 + i)) % 1.0) * w;
      final fade = math.sin(rise * math.pi);
      _fill.color = Color.lerp(GamePalette.amberLight, GamePalette.ember, y / h)!.withValues(alpha: 0.7 * fade);
      canvas.drawCircle(Offset(x, y), 1.6 + (i % 3), _fill);
    }
  }

  @override
  bool shouldRepaint(RealmSkyPainter oldDelegate) => oldDelegate.time != time;
}

/// Life around one island: [front] false paints behind the picture (the
/// realm's glow, brighter when [selected] and fainter when [locked], and
/// rocks drifting beside it); [front] true paints in front of it (birds over
/// the mortal world, stars twinkling around heaven, embers rising from the
/// underworld).
class IslandFxPainter extends CustomPainter {
  IslandFxPainter({
    required this.theme,
    required this.time,
    required this.selected,
    required this.locked,
    required this.front,
  }) : super(repaint: time);

  final RealmTheme theme;
  final ValueListenable<double> time;
  final bool selected;
  final bool locked;
  final bool front;

  static const _rocks = [(0.08, 0.8, 0.024), (0.93, 0.7, 0.019), (0.76, 0.97, 0.014)];
  static const _stars = [
    (0.12, 0.26),
    (0.3, 0.06),
    (0.72, 0.04),
    (0.9, 0.28),
    (0.05, 0.56),
    (0.96, 0.54),
    (0.24, 0.88),
    (0.8, 0.9),
  ];

  final Paint _fill = Paint();
  final Paint _ink = Paint()
    ..color = GamePalette.ink
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (front) {
      switch (theme) {
        case RealmTheme.mortal:
          _birds(canvas, size, t);
        case RealmTheme.celestial:
          _twinkles(canvas, size, t);
        case RealmTheme.infernal:
          _embers(canvas, size, t);
      }
    } else {
      _glow(canvas, size, t);
      _drift(canvas, size, t);
    }
  }

  void _glow(Canvas canvas, Size size, double t) {
    final colour = switch (theme) {
      RealmTheme.mortal => const Color(0xFFFFF4C8),
      RealmTheme.celestial => const Color(0xFFFFE07A),
      RealmTheme.infernal => const Color(0xFFFF5A1F),
    };
    final strength = (selected ? 0.75 : 0.32) * (locked ? 0.6 : 1) * (0.85 + 0.15 * math.sin(t * 1.6));
    final centre = Offset(size.width * 0.5, size.height * 0.45);
    final radius = size.width * (selected ? 0.66 : 0.58);
    _fill
      ..color = const Color(0xFFFFFFFF)
      ..shader = RadialGradient(
        colors: [
          colour.withValues(alpha: strength),
          colour.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: centre, radius: radius));
    canvas.drawCircle(centre, radius, _fill);
    _fill.shader = null;
  }

  void _drift(Canvas canvas, Size size, double t) {
    final fill = switch (theme) {
      RealmTheme.mortal => const Color(0xFF9C7650),
      RealmTheme.celestial => const Color(0xFFEFE5CC),
      RealmTheme.infernal => const Color(0xFF2F2229),
    };
    _fill.color = locked ? Color.lerp(fill, const Color(0xFF8C8FA8), 0.4)! : fill;
    _ink.strokeWidth = 2;
    for (var i = 0; i < _rocks.length; i++) {
      final (fx, fy, fr) = _rocks[i];
      final centre = Offset(fx * size.width, (fy + 0.014 * math.sin(t * 1.1 + i * 2)) * size.height);
      final r = fr * size.width;
      final path = Path();
      for (var k = 0; k < 6; k++) {
        final a = k * math.pi / 3 + 0.3 + i;
        final p = centre + Offset(math.cos(a), math.sin(a) * 0.8) * r * (1 + 0.18 * math.sin(k * 2.1 + i));
        k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas
        ..drawPath(path, _fill)
        ..drawPath(path, _ink);
    }
  }

  void _birds(Canvas canvas, Size size, double t) {
    _ink.strokeWidth = 2;
    final span = size.width * 0.022;
    for (var i = 0; i < 2; i++) {
      final phase = t * 0.35 + i * math.pi;
      final x = size.width * (0.5 + 0.44 * math.cos(phase));
      final y = size.height * (0.16 + 0.07 * math.sin(phase * 2) + i * 0.05);
      final flap = math.sin(t * 9 + i * 2) * 0.45 * span;
      canvas.drawPath(
        Path()
          ..moveTo(x - span, y - flap)
          ..quadraticBezierTo(x - span * 0.4, y - span * 0.3, x, y)
          ..quadraticBezierTo(x + span * 0.4, y - span * 0.3, x + span, y - flap),
        _ink,
      );
    }
  }

  void _twinkles(Canvas canvas, Size size, double t) {
    _fill.color = const Color(0xFFFFF6D0);
    for (var i = 0; i < _stars.length; i++) {
      final (fx, fy) = _stars[i];
      final r = size.width * 0.02 * (0.3 + 0.7 * math.max(0, math.sin(t * 2.2 + i * 1.3)));
      final c = Offset(fx * size.width, fy * size.height);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
          ..close(),
        _fill,
      );
    }
  }

  void _embers(Canvas canvas, Size size, double t) {
    for (var i = 0; i < 12; i++) {
      final rise = (t * 0.12 + i * 0.083) % 1.0;
      final x = size.width * (0.15 + 0.7 * ((i * 0.379) % 1.0)) + math.sin(t * 2 + i) * size.width * 0.01;
      final y = size.height * (0.46 - rise * 0.46);
      _fill.color = const Color(0xFFFFB45A).withValues(alpha: 1 - rise);
      canvas.drawCircle(Offset(x, y), 1 + size.width * 0.006 * (1 - rise), _fill);
    }
  }

  @override
  bool shouldRepaint(IslandFxPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.time != time ||
      oldDelegate.selected != selected ||
      oldDelegate.locked != locked ||
      oldDelegate.front != front;
}

/// A dashed trail through the islands in realm order, the way a journey
/// would go.
class RealmRoutePainter extends CustomPainter {
  RealmRoutePainter({required this.points, required this.strokeWidth});

  final List<Offset> points;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x99FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    final dash = strokeWidth * 3;
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i];
      final b = points[i + 1];
      final mid = Offset.lerp(a, b, 0.5)! - Offset(0, (b - a).distance * 0.18);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
      for (final metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += dash * 2) {
          canvas.drawPath(metric.extractPath(d, d + dash), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(RealmRoutePainter oldDelegate) =>
      !listEquals(oldDelegate.points, points) || oldDelegate.strokeWidth != strokeWidth;
}
