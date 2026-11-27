import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/data/config/json_reader.dart';
import 'package:project_evolution/data/config/models/animation_config.dart';
import 'package:project_evolution/features/battle/engine/animation/rig.dart';
import 'package:project_evolution/features/battle/engine/animation/rig_animator.dart';

import '../../../helpers/test_catalog.dart';

Rig _rig() => Rig.fromJson({
  'name': 'test',
  'width': 256,
  'height': 256,
  'scale': 0.5,
  'meta': {'muzzle': [150, 70]},
  'parts': [
    for (final (name, parent) in [
      ('shadow', null),
      ('legBack', null),
      ('legFront', null),
      ('body', null),
      ('head', 'body'),
      ('armFront', 'body'),
      ('weapon', 'armFront'),
    ])
      {
        'name': name,
        'parent': parent,
        'detached': name == 'shadow',
        'pivot': [128, 170],
        'rect': [0, 0, 10, 10],
        'offset': [120, 160],
      },
  ],
});

Future<ui.Image> _image() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 4, 4), ui.Paint());
  return recorder.endRecording().toImage(4, 4);
}

void main() {
  late GameCatalog catalog;
  late ui.Image image;

  setUpAll(() async {
    catalog = await loadBundledCatalog();
    image = await _image();
  });

  group('Keyframes', () {
    Keyframes keys(String json, {KeyCurve curve = KeyCurve.smooth, bool loop = false}) => Keyframes.fromJson(
      JsonReader({'k': [for (final pair in json.split(';')) pair.split(',').map(double.parse).toList()]}, 'test'),
      'k',
      curve: curve,
      loop: loop,
    );

    test('holds the first and last values outside the keyed range', () {
      final k = keys('0.2,5;0.8,9');
      expect(k.sample(0), 5);
      expect(k.sample(1), 9);
    });

    test('eases in and out between keys', () {
      final k = keys('0,0;1,10', curve: KeyCurve.ease);
      expect(k.sample(0.5), closeTo(5, 1e-9));
      expect(k.sample(0.25), lessThan(2.5));
    });

    test('moves at a constant rate when linear', () {
      final k = keys('0,0;1,360', curve: KeyCurve.linear);
      expect(k.sample(0.25), closeTo(90, 1e-9));
    });

    test('a smooth curve passes through every key without stopping at it', () {
      final smooth = keys('0,0;0.5,5;1,10');
      final eased = keys('0,0;0.5,5;1,10', curve: KeyCurve.ease);
      expect(smooth.sample(0.5), closeTo(5, 1e-9));
      final smoothSpeed = smooth.sample(0.51) - smooth.sample(0.49);
      final easedSpeed = eased.sample(0.51) - eased.sample(0.49);
      expect(smoothSpeed, greaterThan(0.15), reason: 'keeps moving through the middle key');
      expect(easedSpeed, lessThan(0.05), reason: 'ease stops at every key');
      expect(smooth.sample(0.01), lessThan(0.03), reason: 'a one-shot clip still starts at rest');
    });

    test('a looping curve keeps its speed across the seam', () {
      final loop = keys('0,0;0.25,10;0.5,0;0.75,-10;1,0', loop: true);
      final once = keys('0,0;0.25,10;0.5,0;0.75,-10;1,0');
      expect(loop.sample(0.02), greaterThan(0.5));
      expect(once.sample(0.02), lessThan(0.5));
    });

    test('alpha keys never overshoot', () {
      final track = PartTrack.fromJson(
        JsonReader({
          'alpha': [[0, 1], [0.6, 1], [0.62, 0], [0.9, 0], [1, 1]],
        }, 'test'),
      );
      for (var t = 0.0; t <= 1; t += 0.01) {
        expect(track.alpha!.sample(t), inInclusiveRange(0, 1));
      }
    });
  });

  group('AnimationLibrary', () {
    test('child sets inherit clips they do not override', () {
      final swing = catalog.animations['biped_swing']!;
      expect(swing['walk'], same(catalog.animations['biped']!['walk']));
      expect(swing['attack']!.impact, 0.45);
    });

    test('every set a unit or turret uses exists with the clips it needs', () {
      for (final unit in catalog.units) {
        final set = catalog.animations[unit.animationSet];
        expect(set, isNotNull, reason: unit.id);
        for (final clip in ['idle', 'walk', 'attack', 'hurt', 'death']) {
          expect(set![clip], isNotNull, reason: '${unit.id} $clip');
        }
      }
      for (final turret in catalog.turrets) {
        expect(catalog.animations[turret.animationSet]?['attack'], isNotNull, reason: turret.id);
      }
    });
  });

  group('RigAnimator', () {
    late RigAnimator animator;

    setUp(() {
      animator = RigAnimator(rig: _rig(), image: image, clips: catalog.animations['biped_throw']!);
    });

    test('poses a looping walk and swings the legs in opposite directions', () {
      animator
        ..play('walk')
        ..update(0);
      final start = animator.poseOf('legFront').rotation;
      expect(start, closeTo(-24 * math.pi / 180, 1e-9));
      expect(animator.poseOf('legBack').rotation, closeTo(24 * math.pi / 180, 1e-9));

      final walk = catalog.animations['biped_throw']!['walk']!;
      animator.update(walk.duration / 2);
      expect(animator.poseOf('legFront').rotation, closeTo(24 * math.pi / 180, 1e-6));

      animator.update(walk.duration / 2);
      expect(animator.isFinished, isFalse, reason: 'walk loops');
    });

    test('finishes a one-shot attack and hides the thrown weapon after release', () {
      final attack = catalog.animations['biped_throw']!['attack']!;
      animator
        ..play('attack', restart: true)
        ..update(attack.duration * 0.3);
      expect(animator.poseOf('weapon').alpha, 1);

      animator.update(attack.duration * 0.4);
      expect(animator.poseOf('weapon').alpha, 0);

      animator.update(attack.duration);
      expect(animator.isFinished, isTrue);
    });

    test('adds the hurt overlay on top of the base clip, then drops it', () {
      animator
        ..play('idle')
        ..playOverlay('hurt')
        ..update(0.25 * 0.3);
      expect(animator.rootPose.rotation, lessThan(0));

      animator.update(1);
      expect(animator.rootPose.rotation, 0);
    });

    test('plays faster when asked', () {
      final attack = catalog.animations['biped_throw']!['attack']!;
      animator
        ..play('attack', speed: 2, restart: true)
        ..update(attack.duration / 2 + 0.01);
      expect(animator.isFinished, isTrue);
    });

    test('tracks a point carried by a moving part', () {
      const tip = ui.Offset(200, 100);
      animator
        ..play('idle')
        ..update(0);
      final rest = animator.transformPoint('weapon', tip);

      final attack = catalog.animations['biped_throw']!['attack']!;
      animator
        ..play('attack', restart: true)
        ..update(attack.duration * 0.4);
      final cocked = animator.transformPoint('weapon', tip);

      // The throw winds the arm back (counter-clockwise), lifting the tip.
      expect(cocked.dy, lessThan(rest.dy));
      expect(animator.transformPoint('missing', tip), tip);
    });

    test('blends into a new clip instead of snapping to it', () {
      animator
        ..play('walk')
        ..update(0);
      final stride = animator.poseOf('legFront').rotation;
      expect(stride, closeTo(-24 * math.pi / 180, 1e-9));

      animator
        ..play('idle')
        ..update(0);
      expect(animator.poseOf('legFront').rotation, closeTo(stride, 1e-9), reason: 'starts from the pose on screen');
      expect(animator.isBlending, isTrue);

      animator.update(RigAnimator.defaultBlend / 2);
      final halfway = animator.poseOf('legFront').rotation;
      expect(halfway, greaterThan(stride));
      expect(halfway, lessThan(0));

      animator.update(RigAnimator.defaultBlend);
      expect(animator.isBlending, isFalse);
      expect(animator.poseOf('legFront').rotation, closeTo(0, 1e-9), reason: 'idle does not move the legs');
    });

    test('snaps when asked, and can start part way through a clip', () {
      animator
        ..play('walk')
        ..update(0)
        ..play('idle', blend: 0, startAt: 0.5)
        ..update(0);
      expect(animator.poseOf('legFront').rotation, 0);
      expect(animator.rootPose.scaleY, closeTo(1.022, 1e-9), reason: 'mid-breath');
    });

    test('squash and stretch scale the figure around its feet', () {
      animator
        ..play('idle', blend: 0, startAt: 0.5)
        ..update(0);
      // legBack has no idle motion of its own, so only the root moves it.
      final feet = animator.rig.rootPivot;
      final head = feet.translate(0, -100);
      final lift = animator.rootPose.dy;
      expect(animator.transformPoint('legBack', feet).dy, closeTo(feet.dy + lift, 1e-9));
      expect(animator.transformPoint('legBack', head).dy, closeTo(feet.dy + lift - 102.2, 1e-6));
    });

    test('reads data attributes from the rig', () {
      expect(animator.rig.metaPoint('muzzle', ui.Offset.zero), const ui.Offset(150, 70));
      expect(animator.rig.parts.firstWhere((p) => p.name == 'weapon').parentIndex, animator.rig.indexOf('armFront'));
    });
  });
}
