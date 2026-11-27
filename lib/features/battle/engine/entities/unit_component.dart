import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/combat_stats.dart';
import '../../domain/entities/status_effects.dart';
import '../../domain/entities/unit_skills.dart';
import '../ai/unit_brain.dart';
import '../effects/impact_effect.dart';
import '../animation/rig_animator.dart';
import '../game/battle_colors.dart';
import '../game/battlefield_layout.dart';
import '../game/unit_metrics.dart';
import 'combat_target.dart';

/// Visual body of a unit. Decisions come from [brain]; movement and attacks
/// are applied by the combat systems. This class keeps HP and picks which
/// animation clip to play from the brain's state:
///
/// * move → walk, sped up or slowed down so feet keep pace with move speed
/// * idle / waiting in range → idle
/// * attack started → attack, stretched so its impact lands on the windup
/// * hit → hurt overlay plus a white flash that fades out
/// * dead → death clip, then a fade, then removal
///
/// Clips blend into each other (see [RigAnimator.play]); each unit breathes
/// at its own pace and phase so a crowd does not move in lockstep; a new
/// unit pops in with a little bounce.
/// * stunned → idle, with stars over the head
///
/// Skill effects ([status]) are drawn on top: shield bubble, guard arc,
/// flames, buff glow under the feet, and a bronze ring when a shot is
/// blocked. Without art (tests, missing files) it draws a team-coloured
/// block.
class UnitComponent extends PositionComponent implements CombatTarget, ShotOrigin {
  UnitComponent({
    required this.config,
    required this.side,
    required this.stats,
    required this.animator,
    required double x,
    UnitSkills? skills,
  }) : brain = UnitBrain(stats),
       skills = skills ?? UnitSkills.none,
       status = (skills ?? UnitSkills.none).createStatus(),
       _hp = stats.maxHp,
       halfBody = config.sizeClass.bodyWidth / 2,
       super(
         position: Vector2(x, BattlefieldLayout.groundY + unitFootMargin),
         size: config.sizeClass.frameSize,
         anchor: Anchor.bottomCenter,
         priority: 10,
       );

  static const double _hurtFlashSeconds = 0.16;
  static const double _fadeSeconds = 0.6;
  static const double _spawnSeconds = 0.32;
  static const double _hpBarWidth = 44;
  static const double _hpBarHeight = 7;
  static const double _blockFlashSeconds = 0.3;

  /// White hit flash, strongest first; the unit steps down through them as
  /// the flash fades.
  static const List<ui.ColorFilter> _flashes = [
    ui.ColorFilter.mode(ui.Color(0xD9FFFFFF), ui.BlendMode.srcATop),
    ui.ColorFilter.mode(ui.Color(0x99FFFFFF), ui.BlendMode.srcATop),
    ui.ColorFilter.mode(ui.Color(0x55FFFFFF), ui.BlendMode.srcATop),
  ];

  final UnitConfig config;
  @override
  final BattleSide side;
  final CombatStats stats;
  final RigAnimator? animator;
  final UnitBrain brain;
  final UnitSkills skills;
  final StatusEffects status;

  /// Half the body width used for spacing and range checks.
  final double halfBody;

  int _hp;
  double _hurtTimer = 0;
  double _fadeTimer = -1;
  double _blockTimer = 0;
  double _clock = 0;
  double _spawnTimer = _spawnSeconds;
  bool _attacking = false;

  /// Per-unit rhythm: where in the idle loop it starts and how fast it
  /// breathes, from the unit's identity so it is stable but varied.
  late final double _phase = (identityHashCode(this) % 997) / 997;
  late final double _tempo = 0.9 + ((identityHashCode(this) ~/ 997) % 21) / 100;

  final ui.Paint _spritePaint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  final List<ui.Paint> _flashPaints = [
    for (final filter in _flashes)
      ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..colorFilter = filter,
  ];
  late final ui.Paint _teamPaint = ui.Paint()..color = side.teamColor;
  final ui.Paint _barBackPaint = ui.Paint()..color = GamePalette.ink;
  final ui.Paint _outlinePaint = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3;
  final ui.Paint _effectFill = ui.Paint();
  final ui.Paint _effectStroke = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 3;
  late final ui.RRect _placeholderBody;
  late final ui.Rect _glowRect;
  late final ui.Rect _wardRect;
  late final ui.Rect _hpBarBack;
  late ui.Rect _hpBarFill;

  int get hp => _hp;

  double get _direction => side == BattleSide.player ? 1 : -1;

  @override
  double get frontX => x + _direction * halfBody;

  /// Edge facing the unit's own base; the ally behind queues against it.
  double get backX => x - _direction * halfBody;

  @override
  double get aimY => y - height * 0.45;

  @override
  bool get isAlive => _hp > 0;

  @override
  int get defense => stats.defense + status.formationDefense;

  @override
  Vector2 get muzzlePosition => Vector2(frontX, y - height * 0.6);

  /// Synchronous on purpose: the unit mounts in the same lifecycle pass it is
  /// added in, instead of waiting for a microtask.
  @override
  void onLoad() {
    final bodyHeight = height * 0.6;
    _placeholderBody = ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(width / 2 - halfBody, height - unitFootMargin - bodyHeight, halfBody * 2, bodyHeight),
      const ui.Radius.circular(12),
    );
    _hpBarBack = ui.Rect.fromLTWH(width / 2 - _hpBarWidth / 2, height * 0.04, _hpBarWidth, _hpBarHeight);
    final feet = height - unitFootMargin;
    _glowRect = ui.Rect.fromCenter(center: ui.Offset(width / 2, feet), width: halfBody * 2 + 20, height: 14);
    _wardRect = ui.Rect.fromLTRB(width / 2 - halfBody - 10, height * 0.16, width / 2 + halfBody + 10, feet + 4);
    _updateHpBar();
    animator?.play('idle', speed: _tempo, startAt: _phase, blend: 0);
    // A puff of dust where the unit lands.
    add(ImpactEffect(at: Vector2(width / 2, height - unitFootMargin), radius: halfBody + 14, fiery: false));
  }

  @override
  int receiveDamage(int amount, {bool ranged = false}) {
    if (!isAlive || amount <= 0) return 0;
    final through = status.mitigate(amount, ranged: ranged);
    if (through < 0) {
      _blockTimer = _blockFlashSeconds;
      return 0;
    }
    if (through == 0) return 0;
    final taken = math.min(through, _hp);
    _hp -= taken;
    _hurtTimer = _hurtFlashSeconds;
    if (isLoaded) _updateHpBar();
    if (_hp == 0) {
      brain.kill();
      _attacking = false;
      final animator = this.animator;
      if (animator != null) {
        animator.play('death', restart: true, blend: 0.1);
      } else {
        _fadeTimer = _fadeSeconds;
      }
    } else {
      animator?.playOverlay('hurt');
    }
    return taken;
  }

  void moveForward(double distance) => x += _direction * distance;

  /// Restores up to [amount] HP; returns how much was healed.
  int heal(int amount) {
    if (!isAlive || amount <= 0 || _hp >= stats.maxHp) return 0;
    final healed = math.min(amount, stats.maxHp - _hp);
    _hp += healed;
    if (isLoaded) _updateHpBar();
    return healed;
  }

  /// A skill knockback; units immune to crowd control stand firm. Returns
  /// whether the unit moved.
  bool knockBack(double distance, double limitX) {
    if (status.ccImmune || distance <= 0) return false;
    pushBack(distance, limitX);
    return true;
  }

  /// Shoves the unit back towards its own base by [distance], never past
  /// [limitX] (its base gate).
  void pushBack(double distance, double limitX) {
    final target = x - _direction * distance;
    x = side == BattleSide.player ? math.max(target, limitX) : math.min(target, limitX);
  }

  /// Starts the attack clip so its impact frame lines up with [windup].
  void playAttack(double windup) {
    final animator = this.animator;
    if (animator == null) return;
    final clip = animator.clip('attack');
    final impact = (clip?.impact ?? 0.5) * (clip?.duration ?? windup);
    // A quick blend: the swing must still land on time.
    animator.play('attack', speed: windup > 0 ? impact / windup : 1, restart: true, blend: 0.06);
    _attacking = true;
  }

  void _updateHpBar() {
    final inner = _hpBarBack.deflate(1.5);
    _hpBarFill = ui.Rect.fromLTWH(inner.left, inner.top, inner.width * _hp / stats.maxHp, inner.height);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_hurtTimer > 0) _hurtTimer -= dt;
    if (_blockTimer > 0) _blockTimer -= dt;
    if (_spawnTimer > 0) _spawnTimer -= dt;
    final animator = this.animator;
    if (!isAlive) {
      if (animator != null && _fadeTimer < 0 && animator.isFinished) _fadeTimer = _fadeSeconds;
      if (_fadeTimer >= 0) {
        _fadeTimer -= dt;
        if (_fadeTimer <= 0) removeFromParent();
      }
      animator?.update(dt);
      return;
    }
    if (animator == null) return;
    if (_attacking && animator.isFinished) _attacking = false;
    if (!_attacking) {
      if (brain.state == UnitState.move) {
        final walk = animator.clip('walk');
        final stride = walk?.stride;
        final moveSpeed = stats.moveSpeed * status.speedMultiplier;
        final speed = walk == null || stride == null ? 1.0 : walk.duration * moveSpeed / stride;
        animator.play('walk', speed: speed);
      } else {
        animator.play('idle', speed: _tempo);
      }
    }
    animator.update(dt);
  }

  @override
  void render(ui.Canvas canvas) {
    final dying = !isAlive;
    var opacity = _fadeTimer >= 0 ? (_fadeTimer / _fadeSeconds).clamp(0.0, 1.0) : 1.0;
    final animator = this.animator;

    // Spawn pop: grow from the feet with a little overshoot while fading in.
    final spawning = _spawnTimer > 0;
    if (spawning) {
      final p = 1 - _spawnTimer / _spawnSeconds;
      opacity *= math.min(1, p * 2.5);
      const overshoot = 1.7;
      final q = p - 1;
      final grow = 0.7 + 0.3 * (1 + (overshoot + 1) * q * q * q + overshoot * q * q);
      canvas
        ..save()
        ..translate(width / 2, height - unitFootMargin)
        ..scale(grow, grow)
        ..translate(-width / 2, -(height - unitFootMargin));
    }

    if (!dying) _renderUnderlay(canvas);
    canvas.save();
    if (side == BattleSide.enemy) {
      canvas
        ..translate(width, 0)
        ..scale(-1, 1);
    }
    if (animator != null) {
      final paint = _hurtTimer > 0 && !dying ? _flashPaints[_flashStep()] : _spritePaint;
      animator.render(canvas, paint, opacity: opacity);
    } else {
      _teamPaint.color = side.teamColor.withValues(alpha: opacity);
      canvas
        ..drawRRect(_placeholderBody, _teamPaint)
        ..drawRRect(_placeholderBody, _outlinePaint);
    }
    canvas.restore();

    if (!dying) _renderStatus(canvas);
    if (!dying && _hp < stats.maxHp) {
      _teamPaint.color = side.teamColor;
      canvas
        ..drawRect(_hpBarBack, _barBackPaint)
        ..drawRect(_hpBarFill, _teamPaint);
    }
    if (spawning) canvas.restore();
  }

  /// Which flash strength to use as the hit flash fades.
  int _flashStep() {
    final left = (_hurtTimer / _hurtFlashSeconds).clamp(0.0, 1.0);
    final step = ((1 - left) * _flashes.length).floor();
    return step.clamp(0, _flashes.length - 1);
  }

  /// Glow under the feet: damage buff (amber), haste (green) or formation
  /// bonus (bronze).
  void _renderUnderlay(ui.Canvas canvas) {
    final ui.Color? glow = status.empowered
        ? GamePalette.amber
        : status.hasted
        ? GamePalette.heal
        : status.formationDefense > 0
        ? GamePalette.bronze
        : null;
    if (glow == null) return;
    final pulse = 0.45 + 0.2 * math.sin(_clock * 6);
    _effectFill
      ..style = ui.PaintingStyle.fill
      ..color = glow.withValues(alpha: pulse);
    canvas.drawOval(_glowRect, _effectFill);
  }

  void _renderStatus(ui.Canvas canvas) {
    final centerX = width / 2;
    final front = _direction;
    if (status.burning) {
      final flicker = 0.55 + 0.35 * math.sin(_clock * 23);
      _effectFill
        ..style = ui.PaintingStyle.fill
        ..color = GamePalette.ember.withValues(alpha: flicker);
      canvas
        ..drawCircle(ui.Offset(centerX - halfBody * 0.3, height * 0.55 - 6 * flicker), 7, _effectFill)
        ..drawCircle(ui.Offset(centerX + halfBody * 0.25, height * 0.45 - 4 * flicker), 5, _effectFill);
    }
    if (status.shield > 0) {
      _effectFill
        ..style = ui.PaintingStyle.fill
        ..color = GamePalette.ward.withValues(alpha: 0.18);
      _effectStroke.color = GamePalette.ward.withValues(alpha: 0.85);
      canvas
        ..drawOval(_wardRect, _effectFill)
        ..drawOval(_wardRect, _effectStroke);
    }
    if (status.guarded) {
      _effectStroke.color = GamePalette.bone.withValues(alpha: 0.95);
      final arc = ui.Rect.fromCenter(
        center: ui.Offset(centerX + front * halfBody * 0.6, height * 0.6),
        width: halfBody * 1.2,
        height: height * 0.6,
      );
      canvas.drawArc(arc, front > 0 ? -math.pi / 2.6 : math.pi - math.pi / 2.6, math.pi / 1.3, false, _effectStroke);
    }
    if (_blockTimer > 0) {
      final t = 1 - _blockTimer / _blockFlashSeconds;
      _effectStroke.color = GamePalette.bronze.withValues(alpha: 1 - t);
      canvas.drawCircle(ui.Offset(centerX + front * halfBody, height * 0.5), 14 + 18 * t, _effectStroke);
    }
    if (status.stunned) {
      _effectFill
        ..style = ui.PaintingStyle.fill
        ..color = GamePalette.amberLight;
      final top = height * 0.16;
      for (var i = 0; i < 3; i++) {
        final angle = _clock * 5 + i * math.pi * 2 / 3;
        canvas.drawCircle(ui.Offset(centerX + math.cos(angle) * 16, top + math.sin(angle) * 5), 4, _effectFill);
      }
    }
  }
}
