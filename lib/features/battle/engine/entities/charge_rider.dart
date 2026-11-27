import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../domain/entities/battle_side.dart';
import '../animation/rig_animator.dart';
import '../game/battlefield_layout.dart';

/// One spectral rider of a charge ability: runs from its base to the far
/// edge and reports every stretch of ground it covers, so the ability can
/// hit whoever stands there. Drawn as a golden ghost of the era's fast unit.
class ChargeRider extends PositionComponent {
  ChargeRider({
    required this.side,
    required this.speed,
    required this.startX,
    required this.endX,
    required this.animator,
    required this.onSweep,
  }) : super(
         position: Vector2(startX, BattlefieldLayout.groundY + 8),
         size: animator == null
             ? Vector2(160, 128)
             : Vector2(animator.rig.width * animator.rig.scale, animator.rig.height * animator.rig.scale),
         anchor: Anchor.bottomCenter,
         priority: 15,
       );

  static const double _fadeDistance = 120;

  final BattleSide side;
  final double speed;
  final double startX;
  final double endX;
  final RigAnimator? animator;

  /// Called each frame with the world X range the rider's front just covered.
  final void Function(ChargeRider rider, double fromX, double toX) onSweep;

  /// Units this rider already hit; each is hit once per rider.
  final Set<Object> struck = {};

  final ui.Paint _ghostPaint = ui.Paint()
    ..filterQuality = ui.FilterQuality.medium
    ..colorFilter = const ui.ColorFilter.mode(ui.Color(0xB0FFD54A), ui.BlendMode.srcATop);
  final ui.Paint _placeholder = ui.Paint()..color = GamePalette.amberLight.withValues(alpha: 0.7);

  double get _direction => side == BattleSide.player ? 1 : -1;

  /// Leading edge in world X.
  double get frontX => x + _direction * width * 0.4;

  @override
  void onLoad() {
    final animator = this.animator;
    if (animator == null) return;
    final walk = animator.clip('walk');
    final stride = walk?.stride;
    animator.play('walk', speed: walk == null || stride == null ? 1 : walk.duration * speed / stride);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final before = frontX;
    x += _direction * speed * dt;
    onSweep(this, before, frontX);
    animator?.update(dt);
    if ((endX - x) * _direction <= 0) removeFromParent();
  }

  @override
  void render(ui.Canvas canvas) {
    final remaining = ((endX - x) * _direction).clamp(0.0, _fadeDistance);
    final travelled = ((x - startX) * _direction).clamp(0.0, _fadeDistance);
    final opacity = (remaining < travelled ? remaining : travelled) / _fadeDistance;
    canvas.save();
    if (side == BattleSide.enemy) {
      canvas
        ..translate(width, 0)
        ..scale(-1, 1);
    }
    final animator = this.animator;
    if (animator != null) {
      animator.render(canvas, _ghostPaint, opacity: 0.85 * opacity);
    } else {
      canvas.drawRect(ui.Rect.fromLTWH(width * 0.1, height * 0.3, width * 0.8, height * 0.6), _placeholder);
    }
    canvas.restore();
  }
}
