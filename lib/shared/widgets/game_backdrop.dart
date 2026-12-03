import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/theme/game_palette.dart';

/// Living landscape behind menu screens: a sun whose rays turn slowly,
/// clouds drifting by, birds crossing now and then, grass bending in the
/// wind and specks of dust in the air, over layered hills.
///
/// Drawn with code so the UI has a finished look before real art exists.
/// Holds still when the platform asks for reduced motion.
class GameBackdrop extends StatefulWidget {
  const GameBackdrop({super.key, required this.child});

  final Widget child;

  @override
  State<GameBackdrop> createState() => _GameBackdropState();
}

class _GameBackdropState extends State<GameBackdrop> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _time = ValueNotifier(0);

  void _tick(Duration elapsed) => _time.value = elapsed.inMicroseconds / 1e6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _ticker.isActive) {
      _ticker.stop();
    } else if (!still && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(_time),
      child: SizedBox.expand(child: widget.child),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.time) : super(repaint: time);

  final ValueNotifier<double> time;

  static const _groundRatio = 0.82;
  static const _clouds = [
    (y: 0.12, scale: 1.0, speed: 0.012, offset: 0.1),
    (y: 0.22, scale: 0.7, speed: 0.018, offset: 0.45),
    (y: 0.08, scale: 0.55, speed: 0.009, offset: 0.7),
    (y: 0.30, scale: 0.85, speed: 0.014, offset: 0.92),
  ];

  final Paint _fill = Paint();
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final groundY = size.height * _groundRatio;
    final sky = Rect.fromLTWH(0, 0, size.width, groundY);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GamePalette.skyTop, GamePalette.skyBottom],
        ).createShader(sky),
    );

    _drawSun(canvas, size, t);
    _drawClouds(canvas, size, t);
    _drawHills(
      canvas,
      size,
      groundY,
      t,
      height: size.height * 0.36,
      waves: 2.3,
      phase: 0.4,
      color: GamePalette.hillFar,
      drift: 0.004,
    );
    _drawBirds(canvas, size, t);
    _drawHills(
      canvas,
      size,
      groundY,
      t,
      height: size.height * 0.24,
      waves: 3.1,
      phase: 1.7,
      color: GamePalette.hillMid,
      drift: 0.008,
    );
    _drawHills(
      canvas,
      size,
      groundY,
      t,
      height: size.height * 0.13,
      waves: 4.2,
      phase: 2.9,
      color: GamePalette.hillNear,
      drift: 0.014,
    );

    _fill.color = GamePalette.ground;
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, size.height - groundY), _fill);
    _fill.color = GamePalette.grass;
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, size.height * 0.025), _fill);
    _drawGrass(canvas, size, groundY, t);
    _drawMotes(canvas, size, groundY, t);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [GamePalette.night.withValues(alpha: 0.55), GamePalette.night.withValues(alpha: 0)],
          stops: const [0, 0.6],
        ).createShader(Offset.zero & size),
    );
  }

  void _drawSun(Canvas canvas, Size size, double t) {
    final center = Offset(size.width * 0.78, size.height * 0.26);
    final radius = size.height * 0.12;
    final breath = math.sin(t * 0.9);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(t * 0.05);
    _fill.color = GamePalette.sun.withValues(alpha: 0.12 + 0.04 * breath);
    final rays = Path();
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      rays
        ..moveTo(math.cos(a - 0.11) * radius * 1.3, math.sin(a - 0.11) * radius * 1.3)
        ..lineTo(math.cos(a) * radius * 3.2, math.sin(a) * radius * 3.2)
        ..lineTo(math.cos(a + 0.11) * radius * 1.3, math.sin(a + 0.11) * radius * 1.3)
        ..close();
    }
    canvas
      ..drawPath(rays, _fill)
      ..restore();
    _fill.color = GamePalette.sun.withValues(alpha: 0.32 + 0.05 * breath);
    canvas.drawCircle(center, radius * (1.6 + 0.08 * breath), _fill);
    _fill.color = GamePalette.sun;
    canvas.drawCircle(center, radius, _fill);
  }

  void _drawClouds(Canvas canvas, Size size, double t) {
    final unit = size.height * 0.07;
    for (final c in _clouds) {
      final span = size.width + unit * 8;
      final x = ((c.offset - t * c.speed) % 1.0) * span - unit * 4;
      final y = size.height * c.y + math.sin(t * 0.3 + c.offset * 9) * unit * 0.08;
      final s = unit * c.scale;
      _fill.color = Colors.white.withValues(alpha: 0.6 + 0.2 * c.scale);
      canvas
        ..drawOval(Rect.fromCenter(center: Offset(x - s * 0.8, y + s * 0.1), width: s * 2, height: s * 1.1), _fill)
        ..drawOval(Rect.fromCenter(center: Offset(x, y - s * 0.25), width: s * 1.9, height: s * 1.6), _fill)
        ..drawOval(Rect.fromCenter(center: Offset(x + s * 0.9, y + s * 0.05), width: s * 1.8, height: s * 1.2), _fill)
        ..drawOval(Rect.fromCenter(center: Offset(x, y + s * 0.4), width: s * 4.4, height: s * 0.8), _fill);
    }
  }

  void _drawHills(
    Canvas canvas,
    Size size,
    double groundY,
    double t, {
    required double height,
    required double waves,
    required double phase,
    required Color color,
    required double drift,
  }) {
    const steps = 48;
    // A slow drift of the wave makes the hills feel like they pass by.
    final shift = t * drift;
    final path = Path()..moveTo(0, groundY);
    for (var i = 0; i <= steps; i++) {
      final x = i / steps;
      final wave = math.sin((x + shift) * waves * math.pi * 2 + phase) * 0.5 + 0.5;
      final ripple = math.sin((x + shift) * waves * 5.3 + phase) * 0.12;
      path.lineTo(x * size.width, groundY - height * (0.55 + 0.45 * wave + ripple));
    }
    path
      ..lineTo(size.width, groundY)
      ..close();
    _fill.color = color;
    canvas.drawPath(path, _fill);
  }

  void _drawBirds(Canvas canvas, Size size, double t) {
    // One flock every 16 seconds, crossing in about 9.
    const cycle = 16.0;
    final phase = t % cycle;
    if (phase > 9) return;
    final round = (t / cycle).floor();
    final leftward = round.isOdd;
    final progress = phase / 9;
    final across = size.width * 1.2;
    final head = leftward ? size.width * 1.1 - progress * across : -size.width * 0.1 + progress * across;
    final y = size.height * (0.14 + 0.08 * ((round * 0.37) % 1));
    _stroke
      ..strokeWidth = math.max(1.5, size.height * 0.004)
      ..color = GamePalette.ink.withValues(alpha: 0.5);
    final wing = size.height * 0.012;
    for (var i = 0; i < 4; i++) {
      final row = (i + 1) ~/ 2;
      final sideSign = i.isOdd ? -1 : 1;
      final x = head + (leftward ? 1 : -1) * row * wing * 2.6;
      final by = y + sideSign * row * wing * 1.3;
      final flap = math.sin(t * 9 + i * 1.7) * wing * 0.6;
      final bird = Path()
        ..moveTo(x - wing, by - flap)
        ..quadraticBezierTo(x - wing * 0.4, by - wing * 0.2, x, by + wing * 0.1)
        ..quadraticBezierTo(x + wing * 0.4, by - wing * 0.2, x + wing, by - flap);
      canvas.drawPath(bird, _stroke);
    }
  }

  void _drawGrass(Canvas canvas, Size size, double groundY, double t) {
    final step = size.height * 0.03;
    final h = size.height * 0.022;
    _stroke.strokeWidth = math.max(1.5, size.height * 0.0045);
    final gust = math.sin(t * 0.45) * 0.12;
    for (var x = 0.0; x < size.width + step; x += step) {
      final seed = (x * 0.618 / step) % 1;
      final bend = math.sin(t * 1.9 + x / step * 0.4) * 0.2 + gust - 0.08;
      for (var b = -1; b <= 1; b++) {
        final len = h * (0.7 + seed * 0.5 + (b == 0 ? 0.3 : 0));
        final a = bend + b * 0.32;
        final bx = x + b * step * 0.15;
        _stroke.color = b == 0 ? const Color(0xFF8DB04F) : const Color(0xFF6E8E3D);
        canvas.drawLine(
          Offset(bx, groundY + 2),
          Offset(bx + math.sin(a) * len, groundY + 2 - math.cos(a) * len),
          _stroke,
        );
      }
    }
  }

  void _drawMotes(Canvas canvas, Size size, double groundY, double t) {
    for (var i = 0; i < 18; i++) {
      final seed = (i * 0.618) % 1;
      final x = ((seed - t * (0.006 + seed * 0.01)) % 1.0) * size.width;
      final y = groundY * (0.35 + 0.6 * ((i * 0.37) % 1)) + math.sin(t * 0.8 + i) * size.height * 0.015;
      final flicker = 0.35 + 0.3 * math.sin(t * 2.6 + i * 1.3);
      _fill.color = Colors.white.withValues(alpha: flicker);
      canvas.drawCircle(Offset(x, y), math.max(1.2, size.height * (0.0025 + seed * 0.002)), _fill);
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => oldDelegate.time != time;
}
