import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../../data/config/models/animation_config.dart';
import 'rig.dart';

/// Plays clips from an [AnimationSet] on a [Rig] and draws the posed parts.
///
/// One base clip plays at a time (idle, walk, attack, death); a short overlay
/// clip (hurt) adds on top. Switching clips blends from the pose on screen
/// into the new clip over a short time instead of snapping. On top of the
/// clips, the set's [SecondaryMotion] adds life: springy parts (head, hair,
/// cape, tail) lag behind and wobble when the figure turns, sets off, stops
/// or is shoved, and the body slowly shifts its weight. The pose lives in
/// typed arrays that are reused every frame, so animating does not allocate.
class RigAnimator {
  RigAnimator({required this.rig, required this.image, required AnimationSet clips})
    : _clips = clips,
      _secondary = clips.secondary,
      _life = Float64List(rig.parts.length),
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
  final SecondaryMotion _secondary;
  final Map<AnimationClip, _BoundClip> _bound = {};

  /// 0..1: offsets this figure's weight shift, so a crowd does not rock
  /// together.
  double seed = 0;

  /// Seconds the figure's forward speed is smoothed over before it drives
  /// the springs, so a shove gives a short, bounded kick.
  static const double _speedSmoothing = 0.05;

  /// Longest step the springs are integrated over.
  static const double _maxSpringStep = 1 / 120;

  /// Rotation the procedural motion added to each part this frame (left out
  /// of blend snapshots, since it is added again on top of the new clip).
  final Float64List _life;

  /// Rig part indices with a spring, parents before children, and their
  /// specs and state: offset angle and its speed (radians), and the
  /// parent's world angle and spin last frame.
  late final List<int> _springs = _springOrder();
  late final List<SpringSpec> _springSpecs = [for (final i in _springs) _secondary.parts[rig.parts[i].name]!];
  late final Float64List _springAngle = Float64List(_springs.length);
  late final Float64List _springSpeed = Float64List(_springs.length);
  late final Float64List _parentAngle = Float64List(_springs.length);
  late final Float64List _parentSpin = Float64List(_springs.length);
  late final int _bodyIndex = _secondary.sway == 0 ? -1 : rig.indexOf('body');
  bool _springsPrimed = false;
  double _forwardSpeed = 0;
  double _lastRootDx = 0;
  double _lifeClock = 0;
  double _swayWeight = 0;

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
  /// Rotation (radians) the procedural motion adds to [part] right now.
  double lifeOf(String part) => _life[rig.indexOf(part)];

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
      _from[o] = _rotation[i] - _life[i];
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

  /// Advances the clips by [dt] seconds. [travel] is how far the figure
  /// moved forward in the world since the last update (negative when pushed
  /// back); it shakes the springy parts.
  void update(double dt, {double travel = 0}) {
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
    _addLife(dt, travel);
  }

  List<int> _springOrder() {
    int depth(int i) {
      var d = 0;
      for (var p = rig.parts[i].parentIndex; p >= 0; p = rig.parts[p].parentIndex) {
        d++;
      }
      return d;
    }

    final springs = [
      for (var i = 0; i < rig.parts.length; i++)
        if ((_secondary.parts[rig.parts[i].name]?.max ?? 0) > 0) i,
    ];
    return springs..sort((a, b) => depth(a).compareTo(depth(b)));
  }

  /// World angle (radians) of the frame [index] hangs from: the root, if it
  /// moves with it, and every ancestor.
  double _parentWorldAngle(int index) {
    final part = rig.parts[index];
    var angle = part.detached ? 0.0 : _rootRotation;
    for (var p = part.parentIndex; p >= 0; p = rig.parts[p].parentIndex) {
      angle += _rotation[p];
    }
    return angle;
  }

  void _addLife(double dt, double travel) {
    _life.fillRange(0, _life.length, 0);
    final body = _bodyIndex;
    if (body >= 0) {
      _lifeClock += dt;
      final target = (_clip?.loop ?? false) ? 1.0 : 0.0;
      _swayWeight += (target - _swayWeight) * math.min(1, dt / 0.3);
      final phase = _lifeClock / _secondary.swayPeriod + seed;
      final wave = 0.62 * math.sin(2 * math.pi * phase) + 0.38 * math.sin(2 * math.pi * (phase * 1.73 + seed * 2.3));
      final sway = _secondary.sway * _degrees * _swayWeight * wave;
      _rotation[body] += sway;
      _life[body] += sway;
    }
    if (_springs.isEmpty) return;

    final step = dt > 0 && _springsPrimed;
    // Forward acceleration of the whole figure (world units/s²), from its
    // travel and the clip's own root motion, through a smoothed speed.
    final rootShift = (_rootDx - _lastRootDx) * rig.scale;
    _lastRootDx = _rootDx;
    var acceleration = 0.0;
    if (step) {
      final speed = (travel + rootShift) / dt;
      final smoothed = _forwardSpeed + (speed - _forwardSpeed) * (1 - math.exp(-dt / _speedSmoothing));
      acceleration = (smoothed - _forwardSpeed) / dt;
      _forwardSpeed = smoothed;
    }
    for (var s = 0; s < _springs.length; s++) {
      final i = _springs[s];
      final spec = _springSpecs[s];
      final parent = _parentWorldAngle(i);
      var spinAcceleration = 0.0;
      if (step) {
        final spin = (parent - _parentAngle[s]) / dt;
        spinAcceleration = (spin - _parentSpin[s]) / dt;
        _parentSpin[s] = spin;
      }
      _parentAngle[s] = parent;
      if (step) _stepSpring(s, spec, dt, -spec.follow * spinAcceleration + spec.sway * _degrees * acceleration);
      _rotation[i] += _springAngle[s];
      _life[i] += _springAngle[s];
    }
    if (dt > 0) _springsPrimed = true;
  }

  /// Damped spring on the offset angle, pushed by [drive] (radians/s²).
  void _stepSpring(int s, SpringSpec spec, double dt, double drive) {
    final omega = 2 * math.pi * spec.frequency;
    final limit = spec.max * _degrees;
    var angle = _springAngle[s];
    var speed = _springSpeed[s];
    final steps = math.max(1, (dt / _maxSpringStep).ceil());
    final h = dt / steps;
    for (var n = 0; n < steps; n++) {
      speed += (drive - omega * omega * angle - 2 * spec.damping * omega * speed) * h;
      angle += speed * h;
      if (angle > limit) {
        angle = limit;
        if (speed > 0) speed = 0;
      } else if (angle < -limit) {
        angle = -limit;
        if (speed < 0) speed = 0;
      }
    }
    _springAngle[s] = angle;
    _springSpeed[s] = speed;
  }

  void _pose() {
    _rotation.fillRange(0, _rotation.length, 0);
    _dx.fillRange(0, _dx.length, 0);
    _dy.fillRange(0, _dy.length, 0);
    _sx.fillRange(0, _sx.length, 1);
    _sy.fillRange(0, _sy.length, 1);
    for (var i = 0; i < _alpha.length; i++) {
      _alpha[i] = rig.parts[i].restAlpha;
    }
    _rootRotation = 0;
    _rootDx = 0;
    _rootDy = 0;
    _rootSx = 1;
    _rootSy = 1;
    final clip = _clip;
    if (clip != null) _apply(_bind(clip), _progress);
    if (_blend < 1) _mixFromSnapshot(_blend * _blend * (3 - 2 * _blend));
    final overlay = _overlay;
    if (overlay != null) _apply(_bind(overlay), _overlayProgress, overlay: true);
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

  /// Adds a clip's motion to the pose. The base clip's alpha keys set a
  /// part's alpha (so a part hidden at rest can be shown); an overlay's
  /// multiply it.
  void _apply(_BoundClip bound, double t, {bool overlay = false}) {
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
      if (alpha != null) _alpha[i] = overlay ? _alpha[i] * alpha.sample(t) : alpha.sample(t);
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
