import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../domain/entities/battle_side.dart';
import '../game/battlefield_layout.dart';

/// One wave of the river of oblivion (era ability "tide"): rolls from its
/// side's base to the far edge and reports every stretch of ground its
/// front covers, so the ability can hit whoever stands there. Drawn as a
/// curling crest of pale ghost water with foam and drifting soul lights.
class TideWave extends PositionComponent {
  TideWave({required this.side, required this.speed, required this.startX, required this.endX, required this.onSweep})
    : super(
        position: Vector2(startX, BattlefieldLayout.groundY + 10),
        size: Vector2(_width, _height),
        anchor: Anchor.bottomCenter,
        priority: 15,
      );

  static const double _width = 230;
  static const double _height = 170;
  static const double _fadeDistance = 140;

  final BattleSide side;
  final double speed;
  final double startX;
  final double endX;

  /// Called each frame with the world X range the wave's front just covered.
  final void Function(TideWave wave, double fromX, double toX) onSweep;

  /// Units this wave already hit; each is hit once per wave.
  final Set<Object> struck = {};

  double _clock = 0;
  final ui.Paint _fill = ui.Paint();
  final ui.Paint _ink = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = ui.StrokeJoin.round;

  double get _direction => side == BattleSide.player ? 1 : -1;

  /// Leading edge in world X.
  double get frontX => x + _direction * width * 0.42;

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final before = frontX;
    x += _direction * speed * dt;
    onSweep(this, before, frontX);
    if ((endX - x) * _direction <= 0) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final remaining = ((endX - x) * _direction).clamp(0.0, _fadeDistance);
    final travelled = ((x - startX) * _direction).clamp(0.0, _fadeDistance);
    final opacity = (math.min(remaining, travelled) / _fadeDistance).clamp(0.0, 1.0);
    if (opacity <= 0) return;
    canvas.save();
    if (side == BattleSide.enemy) {
      canvas
        ..translate(width, 0)
        ..scale(-1, 1);
    }
    // Drawn facing right: the crest curls over at the right edge.
    final w = width;
    final h = height;
    final bob = math.sin(_clock * 9) * 4;
    final body = ui.Path()
      ..moveTo(0, h)
      ..quadraticBezierTo(w * 0.18, h * 0.62, w * 0.42, h * 0.38 + bob)
      ..quadraticBezierTo(w * 0.66, h * 0.08 + bob, w * 0.86, h * 0.06 + bob)
      ..quadraticBezierTo(w * 1.02, h * 0.08 + bob, w * 0.98, h * 0.3)
      ..quadraticBezierTo(w * 0.9, h * 0.22, w * 0.82, h * 0.34)
      ..quadraticBezierTo(w * 0.86, h * 0.7, w, h)
      ..close();
    _fill.color = GamePalette.soul.withValues(alpha: 0.62 * opacity);
    canvas.drawPath(body, _fill);
    // A lighter band of water behind the crest.
    final band = ui.Path()
      ..moveTo(w * 0.2, h)
      ..quadraticBezierTo(w * 0.42, h * 0.55 + bob, w * 0.66, h * 0.3 + bob)
      ..quadraticBezierTo(w * 0.76, h * 0.55, w * 0.74, h)
      ..close();
    _fill.color = GamePalette.soulLight.withValues(alpha: 0.5 * opacity);
    canvas.drawPath(band, _fill);
    _ink.color = GamePalette.ink.withValues(alpha: 0.8 * opacity);
    canvas.drawPath(body, _ink);
    // Foam along the crest.
    _fill.color = GamePalette.soulLight.withValues(alpha: 0.95 * opacity);
    for (var i = 0; i < 7; i++) {
      final t = i / 6;
      final fx = w * (0.45 + 0.5 * t);
      final fy = h * (0.36 - 0.3 * math.sin(t * math.pi * 0.9)) + bob;
      canvas.drawCircle(ui.Offset(fx, fy), 6 + 3 * math.sin(_clock * 12 + i), _fill);
    }
    // Soul lights tumbling in the water: two pale eyes each.
    for (var i = 0; i < 3; i++) {
      final phase = (_clock * 0.8 + i / 3) % 1.0;
      final sx = w * (0.3 + 0.18 * i);
      final sy = h * (0.88 - 0.4 * phase) + bob * 0.5;
      _fill.color = GamePalette.soulLight.withValues(alpha: opacity * (1 - phase));
      canvas.drawCircle(ui.Offset(sx, sy), 9, _fill);
      _fill.color = GamePalette.ink.withValues(alpha: 0.7 * opacity * (1 - phase));
      canvas
        ..drawCircle(ui.Offset(sx - 3, sy - 1), 1.8, _fill)
        ..drawCircle(ui.Offset(sx + 3, sy - 1), 1.8, _fill);
    }
    // Spray thrown ahead of the front.
    _fill.color = GamePalette.soulLight.withValues(alpha: 0.7 * opacity);
    for (var i = 0; i < 4; i++) {
      final t = (_clock * 3 + i / 4) % 1.0;
      canvas.drawCircle(ui.Offset(w * (0.92 + 0.12 * t), h * (0.2 + 0.5 * t * t)), 4 * (1 - t) + 1, _fill);
    }
    canvas.restore();
  }
}
