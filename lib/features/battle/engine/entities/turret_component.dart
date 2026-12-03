import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../domain/entities/battle_side.dart';
import '../animation/rig_animator.dart';
import '../game/battle_colors.dart';
import 'combat_target.dart';

/// A turret standing on one base level. Firing logic lives in TurretSystem;
/// this class keeps its timers, plays the fire clip and draws beams.
class TurretComponent extends PositionComponent implements ShotOrigin {
  TurretComponent({required this.config, required this.side, required this.animator, required Vector2 standPoint})
    : super(
        position: standPoint,
        size: animator == null
            ? Vector2(_fallbackWidth, _fallbackHeight)
            : Vector2(animator.rig.width * animator.rig.scale, animator.rig.height * animator.rig.scale),
        anchor: Anchor.bottomCenter,
        priority: 6,
      );

  static const double _fallbackWidth = 100;
  static const double _fallbackHeight = 80;

  /// Default muzzle in rig units when the art has no `data-muzzle`.
  static const ui.Offset _defaultMuzzle = ui.Offset(150, 70);

  final TurretConfig config;
  final BattleSide side;
  final RigAnimator? animator;

  /// Seconds until the next shot (or beam tick).
  double cooldown = 0;

  /// Beam turrets: the unit being burned and for how long.
  CombatTarget? beamTarget;
  double beamSeconds = 0;

  bool _firing = false;
  bool _removed = false;
  double _clock = 0;

  final ui.Paint _paint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  late final ui.Paint _placeholder = ui.Paint()..color = side.teamColor;
  final ui.Paint _outline = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3;
  final ui.Paint _beamGlow = ui.Paint()
    ..color = GamePalette.amberLight.withValues(alpha: 0.45)
    ..strokeWidth = 14
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _beamCore = ui.Paint()
    ..color = GamePalette.sun
    ..strokeWidth = 5
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _flamePaint = ui.Paint();
  final ui.Paint _soulCore = ui.Paint()
    ..color = GamePalette.soulLight
    ..strokeWidth = 4
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _laserGlow = ui.Paint()
    ..color = const ui.Color(0x998E5CF0)
    ..strokeWidth = 14
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _laserCore = ui.Paint()
    ..color = const ui.Color(0xFFF2ECFF)
    ..strokeWidth = 4
    ..strokeCap = ui.StrokeCap.round;

  @override
  bool get isAlive => !_removed;

  /// Muzzle in local coordinates, following the arm's current pose (the
  /// boulder of a lever catapult leaves from where the swing has carried it).
  ui.Offset get _localMuzzle {
    final animator = this.animator;
    final rig = animator?.rig;
    final rest = rig == null ? _defaultMuzzle : rig.metaPoint('muzzle', _defaultMuzzle);
    final posed = animator == null ? rest : animator.transformPoint('arm', rest);
    final scale = rig?.scale ?? 0.5;
    final x = posed.dx * scale;
    return ui.Offset(side == BattleSide.enemy ? width - x : x, posed.dy * scale);
  }

  @override
  Vector2 get muzzlePosition {
    final local = _localMuzzle;
    return Vector2(position.x - width / 2 + local.dx, position.y - height + local.dy);
  }

  @override
  void onLoad() => animator?.play('idle');

  /// Takes the turret off the base (sold). Shots already released still land.
  void retire() {
    _removed = true;
    beamTarget = null;
    removeFromParent();
  }

  /// Starts the fire clip so its impact lines up with the release.
  void playFire() {
    final animator = this.animator;
    if (animator == null) return;
    final clip = animator.clip('attack');
    final impact = (clip?.impact ?? 0.1) * (clip?.duration ?? 0.5);
    final windup = config.windup;
    // A short blend keeps the recoil snappy while easing out of idle.
    animator.play('attack', speed: windup > 0 && impact > 0 ? impact / windup : 1, restart: true, blend: 0.04);
    _firing = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final animator = this.animator;
    if (animator == null) return;
    if (_firing && animator.isFinished) {
      _firing = false;
      animator.play('idle');
    }
    animator.update(dt);
  }

  @override
  void render(ui.Canvas canvas) {
    canvas.save();
    if (side == BattleSide.enemy) {
      canvas
        ..translate(width, 0)
        ..scale(-1, 1);
    }
    final animator = this.animator;
    if (animator != null) {
      animator.render(canvas, _paint);
    } else {
      final body = ui.RRect.fromLTRBR(width * 0.2, height * 0.3, width * 0.8, height, const ui.Radius.circular(8));
      canvas
        ..drawRRect(body, _placeholder)
        ..drawRRect(body, _outline);
    }
    canvas.restore();

    final target = beamTarget;
    if (target != null && target.isAlive) {
      final muzzle = _localMuzzle;
      final end = ui.Offset(target.frontX - (position.x - width / 2), target.aimY - (position.y - height));
      if (config.projectile == ProjectileStyle.flame) {
        _renderFlame(canvas, muzzle, end);
      } else if (config.projectile == ProjectileStyle.soulfire) {
        _renderSoulLight(canvas, muzzle, end);
      } else if (isEnergy(config.projectile)) {
        // A humming violet laser: its glow pulses as it heats.
        _laserGlow.strokeWidth = 12 + 4 * math.sin(_clock * 30) + math.min(10, beamSeconds * 3);
        canvas
          ..drawLine(muzzle, end, _laserGlow)
          ..drawLine(muzzle, end, _laserCore)
          ..drawCircle(end, 9 + 3 * math.sin(_clock * 25), _laserGlow);
      } else {
        canvas
          ..drawLine(muzzle, end, _beamGlow)
          ..drawLine(muzzle, end, _beamCore);
      }
    }
  }

  /// A cone of pale ghost light that wavers and widens towards the target,
  /// with souls drifting along it.
  void _renderSoulLight(ui.Canvas canvas, ui.Offset from, ui.Offset to) {
    final along = to - from;
    final length = along.distance;
    if (length <= 0) return;
    final normal = ui.Offset(-along.dy / length, along.dx / length);
    final spread = 10 + 8 * math.sin(_clock * 7) + math.min(12, beamSeconds * 4);
    final cone = ui.Path()
      ..moveTo(from.dx + normal.dx * 4, from.dy + normal.dy * 4)
      ..lineTo(to.dx + normal.dx * spread, to.dy + normal.dy * spread)
      ..lineTo(to.dx - normal.dx * spread, to.dy - normal.dy * spread)
      ..lineTo(from.dx - normal.dx * 4, from.dy - normal.dy * 4)
      ..close();
    _flamePaint.color = GamePalette.soul.withValues(alpha: 0.45);
    canvas.drawPath(cone, _flamePaint);
    _flamePaint.color = GamePalette.soulLight.withValues(alpha: 0.85);
    canvas.drawLine(from, to, _soulCore);
    for (var i = 0; i < 3; i++) {
      final t = (_clock * 1.6 + i / 3) % 1.0;
      final point = ui.Offset.lerp(from, to, t)! + normal * (math.sin(_clock * 9 + i * 2) * spread * 0.5);
      canvas.drawCircle(point, 3 + 3 * t, _flamePaint);
    }
    canvas.drawCircle(to, spread * 0.7, _flamePaint);
  }

  /// A roaring, flickering stream of fire that widens towards the target.
  void _renderFlame(ui.Canvas canvas, ui.Offset from, ui.Offset to) {
    const blobs = 12;
    for (var layer = 0; layer < 2; layer++) {
      for (var i = 0; i < blobs; i++) {
        final share = i / (blobs - 1);
        final wobble = math.sin(_clock * 23 + i * 1.7) * (3 + 7 * share);
        final point = ui.Offset.lerp(from, to, share)! + ui.Offset(0, wobble);
        final radius = (4 + 15 * share) * (layer == 0 ? 1.0 : 0.55) * (0.85 + 0.15 * math.sin(_clock * 31 + i));
        _flamePaint.color = layer == 0
            ? const ui.Color(0xFFFF6A2B).withValues(alpha: 0.55)
            : const ui.Color(0xFFFFE38A).withValues(alpha: 0.85);
        canvas.drawCircle(point, radius, _flamePaint);
      }
    }
  }
}
