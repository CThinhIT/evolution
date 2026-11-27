import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../../data/config/models/animation_config.dart';
import 'rig.dart';

/// Plays clips from an [AnimationSet] on a [Rig] and draws the posed parts.
///
/// One base clip plays at a time (idle, walk, attack, death); a short overlay
/// clip (hurt) adds on top. Switching clips blends from the pose on screen
/// into the new clip over a short time instead of snapping. The pose lives
/// in typed arrays that are reused every frame, so animating does not
/// allocate.
class RigAnimator {
  RigAnimator({required this.rig, required this.image, required AnimationSet clips})
    : _clips = clips,
      _rotation = Float64List(rig.parts.length),
      _dx = Float64List(rig.parts.length),
      _dy = Float64List(rig.parts.length),
      _sx = Float64List(rig.parts.length),
      _sy = Float64List(rig.parts.length),
      _alpha = Float64List(rig.parts.length),
      _from = Float64List(rig.parts.length * _channels + _rootChannels);

  static const double _degrees = math.pi / 180;

  /// Seconds to blend into a new clip unless the caller says otherwise.
  static const double defaultBlend = 0.16;

  // Layout of the blend snapshot: six channels per part, then five for root.
  static const int _channels = 6;
  static const int _rootChannels = 5;

  final Rig rig;
  final Image image;
  final AnimationSet _clips;
  final Map<AnimationClip, _BoundClip> _bound = {};

  final Float64List _rotation;
  final Float64List _dx;
  final Float64List _dy;
  final Float64List _sx;
  final Float64List _sy;
  final Float64List _alpha;
  double _rootRotation = 0;
  double _rootDx = 0;
  double _rootDy = 0;
  double _rootSx = 1;
  double _rootSy = 1;

  /// The pose on screen when the current clip started, blended away over
  /// [_blendTime] seconds.
  final Float64List _from;
  double _blendTime = 0;
  double _blend = 1;
  bool _posed = false;

  String? _clipName;
  AnimationClip? _clip;
  double _progress = 0;
  double _speed = 1;
  AnimationClip? _overlay;
  double _overlayProgress = 0;

  String? get clipName => _clipName;

  /// Current pose of a part, for tests and debugging: rotation in radians,
  /// offset in rig units, scale, alpha 0..1.
  ({double rotation, double dx, double dy, double scaleX, double scaleY, double alpha}) poseOf(String part) {
    final i = rig.indexOf(part);
    return (rotation: _rotation[i], dx: _dx[i], dy: _dy[i], scaleX: _sx[i], scaleY: _sy[i], alpha: _alpha[i]);
  }

  ({double rotation, double dx, double dy, double scaleX, double scaleY}) get rootPose =>
      (rotation: _rootRotation, dx: _rootDx, dy: _rootDy, scaleX: _rootSx, scaleY: _rootSy);

  /// True while the animator is still blending out of the previous clip.
  bool get isBlending => _blend < 1;

  AnimationClip? clip(String name) => _clips[name];

  /// True once a non-looping clip has reached its end.
  bool get isFinished => _clip != null && !_clip!.loop && _progress >= 1;

  /// Switches to [name] unless it is already playing ([restart] forces it).
  /// [speed] 2 plays twice as fast. The pose blends from what is on screen
  /// into the new clip over [blend] seconds (0 snaps). [startAt] begins part
  /// way through (0..1), so a crowd does not move in lockstep.
  void play(String name, {double speed = 1, bool restart = false, double blend = defaultBlend, double startAt = 0}) {
    _speed = speed;
    if (!restart && name == _clipName) return;
    final clip = _clips[name];
    if (clip == null) return;
    if (_posed && blend > 0) {
      _snapshot();
      _blendTime = blend;
      _blend = 0;
    } else {
      _blend = 1;
    }
    _clip = clip;
    _clipName = name;
    _progress = startAt.clamp(0.0, 1.0);
  }

  void _snapshot() {
    final n = rig.parts.length;
    for (var i = 0; i < n; i++) {
      final o = i * _channels;
      _from[o] = _rotation[i];
      _from[o + 1] = _dx[i];
      _from[o + 2] = _dy[i];
      _from[o + 3] = _sx[i];
      _from[o + 4] = _sy[i];
      _from[o + 5] = _alpha[i];
    }
    final r = n * _channels;
    _from[r] = _rootRotation;
    _from[r + 1] = _rootDx;
    _from[r + 2] = _rootDy;
    _from[r + 3] = _rootSx;
    _from[r + 4] = _rootSy;
  }

  void playOverlay(String name) {
    final clip = _clips[name];
    if (clip == null) return;
    _overlay = clip;
    _overlayProgress = 0;
  }

  void update(double dt) {
    final clip = _clip;
    if (clip != null) {
      _progress += dt * _speed / clip.duration;
      if (clip.loop) {
        _progress -= _progress.floorToDouble();
      } else if (_progress > 1) {
        _progress = 1;
      }
    }
    final overlay = _overlay;
    if (overlay != null) {
      _overlayProgress += dt / overlay.duration;
      if (_overlayProgress >= 1) _overlay = null;
    }
    if (_blend < 1) _blend = _blendTime <= 0 ? 1 : math.min(1, _blend + dt / _blendTime);
    _pose();
  }

  void _pose() {
    _rotation.fillRange(0, _rotation.length, 0);
    _dx.fillRange(0, _dx.length, 0);
    _dy.fillRange(0, _dy.length, 0);
    _sx.fillRange(0, _sx.length, 1);
    _sy.fillRange(0, _sy.length, 1);
    _alpha.fillRange(0, _alpha.length, 1);
    _rootRotation = 0;
    _rootDx = 0;
    _rootDy = 0;
    _rootSx = 1;
    _rootSy = 1;
    final clip = _clip;
    if (clip != null) _apply(_bind(clip), _progress);
    if (_blend < 1) _mixFromSnapshot(_blend * _blend * (3 - 2 * _blend));
    final overlay = _overlay;
    if (overlay != null) _apply(_bind(overlay), _overlayProgress);
    _posed = true;
  }

  /// pose = snapshot + (pose - snapshot) * w
  void _mixFromSnapshot(double w) {
    final n = rig.parts.length;
    double mix(double from, double to) => from + (to - from) * w;
    for (var i = 0; i < n; i++) {
      final o = i * _channels;
      _rotation[i] = mix(_from[o], _rotation[i]);
      _dx[i] = mix(_from[o + 1], _dx[i]);
      _dy[i] = mix(_from[o + 2], _dy[i]);
      _sx[i] = mix(_from[o + 3], _sx[i]);
      _sy[i] = mix(_from[o + 4], _sy[i]);
      _alpha[i] = mix(_from[o + 5], _alpha[i]);
    }
    final r = n * _channels;
    _rootRotation = mix(_from[r], _rootRotation);
    _rootDx = mix(_from[r + 1], _rootDx);
    _rootDy = mix(_from[r + 2], _rootDy);
    _rootSx = mix(_from[r + 3], _rootSx);
    _rootSy = mix(_from[r + 4], _rootSy);
  }

  _BoundClip _bind(AnimationClip clip) => _bound.putIfAbsent(clip, () {
    final perPart = List<PartTrack?>.filled(rig.parts.length, null);
    for (var i = 0; i < rig.parts.length; i++) {
      perPart[i] = clip.tracks[rig.parts[i].name];
    }
    return _BoundClip(perPart, clip.tracks['root']);
  });

  void _apply(_BoundClip bound, double t) {
    final root = bound.root;
    if (root != null) {
      _rootRotation += (root.rotate?.sample(t) ?? 0) * _degrees;
      _rootDx += root.x?.sample(t) ?? 0;
      _rootDy += root.y?.sample(t) ?? 0;
      _rootSx *= root.scaleX?.sample(t) ?? 1;
      _rootSy *= root.scaleY?.sample(t) ?? 1;
    }
    for (var i = 0; i < bound.parts.length; i++) {
      final track = bound.parts[i];
      if (track == null) continue;
      _rotation[i] += (track.rotate?.sample(t) ?? 0) * _degrees;
      _dx[i] += track.x?.sample(t) ?? 0;
      _dy[i] += track.y?.sample(t) ?? 0;
      _sx[i] *= track.scaleX?.sample(t) ?? 1;
      _sy[i] *= track.scaleY?.sample(t) ?? 1;
      final alpha = track.alpha;
      if (alpha != null) _alpha[i] *= alpha.sample(t);
    }
  }

  /// Where [point] (rig units, rest pose) sits now if it moves with [part],
  /// e.g. a boulder on a catapult arm at the moment it is thrown.
  Offset transformPoint(String part, Offset point) {
    final index = rig.indexOf(part);
    if (index < 0) return point;
    var x = point.dx;
    var y = point.dy;
    // Child first, then each parent, then the root: the reverse of drawing.
    for (var i = index; i >= 0; i = rig.parts[i].parentIndex) {
      (x, y) = _transformAbout(x, y, rig.parts[i].pivot, _rotation[i], _sx[i], _sy[i]);
      x += _dx[i];
      y += _dy[i];
    }
    if (!rig.parts[index].detached) {
      (x, y) = _transformAbout(x, y, rig.rootPivot, _rootRotation, _rootSx, _rootSy);
      x += _rootDx;
      y += _rootDy;
    }
    return Offset(x, y);
  }

  /// Scales then rotates a point about [pivot], the way the canvas draws it.
  static (double, double) _transformAbout(double x, double y, Offset pivot, double angle, double sx, double sy) {
    var rx = (x - pivot.dx) * sx;
    var ry = (y - pivot.dy) * sy;
    if (angle != 0) {
      final cos = math.cos(angle);
      final sin = math.sin(angle);
      (rx, ry) = (rx * cos - ry * sin, rx * sin + ry * cos);
    }
    return (pivot.dx + rx, pivot.dy + ry);
  }

  /// Draws the rig in world units with its top-left at the canvas origin.
  /// [paint] carries filters such as the hurt flash; its colour is set per
  /// part for transparency.
  void render(Canvas canvas, Paint paint, {double opacity = 1}) {
    canvas
      ..save()
      ..scale(rig.scale);
    final parts = rig.parts;
    for (var i = 0; i < parts.length; i++) {
      final alpha = (_alpha[i] * opacity).clamp(0.0, 1.0);
      if (alpha <= 0.004) continue;
      final part = parts[i];
      canvas.save();
      if (!part.detached) _applyRoot(canvas);
      _applyChain(canvas, i);
      paint.color = Color.fromRGBO(255, 255, 255, alpha);
      canvas.drawImageRect(image, part.source, part.destination, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  void _applyRoot(Canvas canvas) {
    final pivot = rig.rootPivot;
    canvas.translate(_rootDx + pivot.dx, _rootDy + pivot.dy);
    if (_rootRotation != 0) canvas.rotate(_rootRotation);
    if (_rootSx != 1 || _rootSy != 1) canvas.scale(_rootSx, _rootSy);
    canvas.translate(-pivot.dx, -pivot.dy);
  }

  void _applyChain(Canvas canvas, int index) {
    final part = rig.parts[index];
    if (part.parentIndex >= 0) _applyChain(canvas, part.parentIndex);
    final pivot = part.pivot;
    canvas.translate(_dx[index] + pivot.dx, _dy[index] + pivot.dy);
    if (_rotation[index] != 0) canvas.rotate(_rotation[index]);
    if (_sx[index] != 1 || _sy[index] != 1) canvas.scale(_sx[index], _sy[index]);
    canvas.translate(-pivot.dx, -pivot.dy);
  }
}

class _BoundClip {
  _BoundClip(this.parts, this.root);

  /// Track per rig part index, null where the clip does not move that part.
  final List<PartTrack?> parts;
  final PartTrack? root;
}
