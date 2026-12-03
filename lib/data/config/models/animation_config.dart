import 'dart:math' as math;

import '../../../core/errors/config_exception.dart';
import '../json_reader.dart';

/// How a track moves between its keys.
///
/// * smooth: a curve through the keys (Catmull-Rom), so motion keeps
///   flowing through a key instead of stopping at it; it only comes to rest
///   at the first and last key of a non-looping clip, at turning points and
///   at the edges of a hold, and never overshoots past a key.
/// * ease: eases in and out at every key (a full stop at each one).
/// * linear: constant rate, for wheels that must spin evenly.
enum KeyCurve { smooth, ease, linear }

/// Keyed values over normalised time 0..1.
class Keyframes {
  Keyframes(this.times, this.values, {this.curve = KeyCurve.smooth, this.loop = false})
    : _slopes = _slopesFor(times, values, loop: loop);

  factory Keyframes.fromJson(JsonReader json, String key, {required KeyCurve curve, bool loop = false}) {
    final tuples = json.numberTuples(key);
    if (tuples.isEmpty) throw ConfigException('${json.context}: "$key" needs at least one key');
    for (final tuple in tuples) {
      if (tuple.length != 2) throw ConfigException('${json.context}: "$key" keys must be [time, value]');
    }
    for (var i = 1; i < tuples.length; i++) {
      if (tuples[i][0] < tuples[i - 1][0]) throw ConfigException('${json.context}: "$key" times must increase');
    }
    return Keyframes([for (final t in tuples) t[0]], [for (final t in tuples) t[1]], curve: curve, loop: loop);
  }

  final List<double> times;
  final List<double> values;
  final KeyCurve curve;

  /// The track belongs to a looping clip: its two ends join smoothly.
  final bool loop;

  /// Rate of change at each key (value per unit of normalised time).
  final List<double> _slopes;

  static List<double> _slopesFor(List<double> times, List<double> values, {required bool loop}) {
    final n = times.length;
    final slopes = List<double>.filled(n, 0);
    double secant(int a, int b) {
      final span = times[b] - times[a];
      return span <= 0 ? 0 : (values[b] - values[a]) / span;
    }

    for (var k = 1; k < n - 1; k++) {
      final span = times[k + 1] - times[k - 1];
      final slope = span <= 0 ? 0.0 : (values[k + 1] - values[k - 1]) / span;
      slopes[k] = _limited(slope, secant(k - 1, k), secant(k, k + 1));
    }
    // A loop that starts and ends on the same value carries its speed
    // through the seam; anything else starts and ends at rest.
    if (loop && n >= 3 && (values.first - values.last).abs() < 1e-9) {
      final span = (times[1] - times[0]) + (times[n - 1] - times[n - 2]);
      final slope = span <= 0 ? 0.0 : (values[1] - values[n - 2]) / span;
      final limited = _limited(slope, secant(n - 2, n - 1), secant(0, 1));
      slopes[0] = limited;
      slopes[n - 1] = limited;
    }
    return slopes;
  }

  /// Keeps the curve from overshooting the keys on either side: no speed at
  /// a peak, a dip or the edge of a hold, and never more than three times
  /// the slope of the steeper neighbour (the cubic then stays monotone).
  static double _limited(double slope, double before, double after) {
    if (before == 0 || after == 0 || before.sign != after.sign) return 0;
    final cap = 3 * math.min(before.abs(), after.abs());
    return slope.abs() > cap ? cap * slope.sign : slope;
  }

  double sample(double t) {
    if (t <= times.first) return values.first;
    if (t >= times.last) return values.last;
    var i = 1;
    while (times[i] < t) {
      i++;
    }
    final t0 = times[i - 1];
    final span = times[i] - t0;
    final u = span <= 0 ? 1.0 : (t - t0) / span;
    final v0 = values[i - 1];
    final v1 = values[i];
    switch (curve) {
      case KeyCurve.linear:
        return v0 + (v1 - v0) * u;
      case KeyCurve.ease:
        return v0 + (v1 - v0) * (u * u * (3 - 2 * u));
      case KeyCurve.smooth:
        final u2 = u * u;
        final u3 = u2 * u;
        return (2 * u3 - 3 * u2 + 1) * v0 +
            (u3 - 2 * u2 + u) * span * _slopes[i - 1] +
            (-2 * u3 + 3 * u2) * v1 +
            (u3 - u2) * span * _slopes[i];
    }
  }
}

/// Motion of one rig part: rotation in degrees, offset in rig units,
/// scale (1 = rest) around the part's pivot, and alpha.
class PartTrack {
  const PartTrack({this.rotate, this.x, this.y, this.scaleX, this.scaleY, this.alpha});

  factory PartTrack.fromJson(JsonReader json, {bool loop = false}) {
    final curve = switch (json.optionalString('curve')) {
      'linear' => KeyCurve.linear,
      'ease' => KeyCurve.ease,
      _ => KeyCurve.smooth,
    };
    Keyframes? read(String key, [KeyCurve? override]) =>
        json.has(key) ? Keyframes.fromJson(json, key, curve: override ?? curve, loop: loop) : null;
    return PartTrack(
      rotate: read('rotate'),
      x: read('x'),
      y: read('y'),
      scaleX: read('scaleX'),
      scaleY: read('scaleY'),
      // Fades go key to key without overshooting.
      alpha: read('alpha', curve == KeyCurve.linear ? KeyCurve.linear : KeyCurve.ease),
    );
  }

  final Keyframes? rotate;
  final Keyframes? x;
  final Keyframes? y;
  final Keyframes? scaleX;
  final Keyframes? scaleY;
  final Keyframes? alpha;
}

class AnimationClip {
  const AnimationClip({required this.duration, required this.loop, required this.tracks, this.impact, this.stride});

  factory AnimationClip.fromJson(JsonReader json) {
    final tracksJson = json.object('tracks');
    final loop = json.boolean('loop');
    return AnimationClip(
      duration: json.number('duration'),
      loop: loop,
      impact: json.has('impact') ? json.number('impact') : null,
      stride: json.has('stride') ? json.number('stride') : null,
      tracks: {for (final part in tracksJson.keys) part: PartTrack.fromJson(tracksJson.object(part), loop: loop)},
    );
  }

  /// Seconds at normal speed.
  final double duration;
  final bool loop;

  /// Fraction of the clip where an attack lands.
  final double? impact;

  /// World units walked per cycle, for walk clips.
  final double? stride;

  /// Keyed by rig part name; `root` moves the whole figure.
  final Map<String, PartTrack> tracks;
}

/// A spring on one rig part, so it lags and wobbles behind the rest of the
/// figure (follow-through) instead of moving with it as one rigid block.
class SpringSpec {
  const SpringSpec({required this.frequency, required this.damping, required this.max, this.follow = 0, this.sway = 0});

  factory SpringSpec.fromJson(JsonReader json) => SpringSpec(
    frequency: json.number('frequency'),
    damping: json.number('damping'),
    max: json.number('max'),
    follow: json.numberOr('follow', 0),
    sway: json.numberOr('sway', 0),
  );

  /// Natural frequency of the wobble, Hz.
  final double frequency;

  /// Damping ratio: 1 settles without bouncing, lower values wobble longer.
  final double damping;

  /// Largest offset from the animated pose, degrees.
  final double max;

  /// 0..1: how much the part lags when its parent turns (1 hangs freely,
  /// 0 turns with the parent).
  final double follow;

  /// Degrees per world unit per second of change in the figure's forward
  /// speed (setting off, stopping, a lunge, a shove). Negative tips the
  /// part's top backwards when speeding up; positive swings a hanging part
  /// backwards.
  final double sway;
}

/// Procedural life added on top of every clip: springs on parts such as
/// heads, hair, capes and tails, and a slow weight shift.
class SecondaryMotion {
  const SecondaryMotion({this.parts = const {}, this.sway = 0, this.swayPeriod = 1});

  factory SecondaryMotion.fromJson(JsonReader json) {
    final partsJson = json.has('parts') ? json.object('parts') : null;
    return SecondaryMotion(
      parts: {
        if (partsJson != null)
          for (final name in partsJson.keys) name: SpringSpec.fromJson(partsJson.object(name)),
      },
      sway: json.numberOr('sway', 0),
      swayPeriod: json.numberOr('swayPeriod', 1),
    );
  }

  static const none = SecondaryMotion();

  /// Springs by rig part name; parts a rig does not have are ignored.
  final Map<String, SpringSpec> parts;

  /// Degrees the `body` part rocks as the figure slowly shifts its weight
  /// while idling or walking.
  final double sway;

  /// Seconds for one weight shift.
  final double swayPeriod;
}

/// Named clips (idle, walk, attack, hurt, death) for one kind of rig, and
/// the procedural motion laid over them.
class AnimationSet {
  const AnimationSet(this.clips, {this.secondary = SecondaryMotion.none});

  final Map<String, AnimationClip> clips;
  final SecondaryMotion secondary;

  AnimationClip? operator [](String name) => clips[name];
}

class AnimationLibrary {
  const AnimationLibrary(this.sets, {this.secondary = SecondaryMotion.none});

  /// Parses `animations.json`; a set with `extends` starts from its parent's
  /// clips and overrides the ones it defines. The top-level `secondary`
  /// motion applies to every set.
  factory AnimationLibrary.fromJson(JsonReader json) {
    final secondary = json.has('secondary') ? SecondaryMotion.fromJson(json.object('secondary')) : SecondaryMotion.none;
    final setsJson = json.object('sets');
    final raw = <String, Map<String, AnimationClip>>{};
    final parents = <String, String?>{};
    for (final name in setsJson.keys) {
      final setJson = setsJson.object(name);
      parents[name] = setJson.optionalString('extends');
      raw[name] = {
        for (final clip in setJson.keys)
          if (clip != 'extends') clip: AnimationClip.fromJson(setJson.object(clip)),
      };
    }
    Map<String, AnimationClip> resolve(String name, Set<String> visiting) {
      if (!visiting.add(name)) throw ConfigException('animations.json: "$name" extends itself');
      final parent = parents[name];
      if (parent == null) return raw[name]!;
      if (!raw.containsKey(parent)) throw ConfigException('animations.json: "$name" extends unknown set "$parent"');
      return {...resolve(parent, visiting), ...raw[name]!};
    }

    return AnimationLibrary({
      for (final name in raw.keys) name: AnimationSet(resolve(name, {}), secondary: secondary),
    }, secondary: secondary);
  }

  final Map<String, AnimationSet> sets;
  final SecondaryMotion secondary;

  AnimationSet? operator [](String name) => sets[name];
}
