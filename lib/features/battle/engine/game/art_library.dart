import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flutter/foundation.dart';

import '../../../../data/config/models/animation_config.dart';
import '../../../../data/config/models/realm_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_side.dart';
import '../animation/rig.dart';
import '../animation/rig_animator.dart';

/// Where `tools/build_art.py` writes each kind of art.
abstract final class ArtPaths {
  static String _image(String folder, String eraId, String name, String suffix) => '$folder/$eraId/${name}_$suffix.png';
  static String _rig(String folder, String eraId, String name) => 'images/$folder/$eraId/$name.rig.json';

  /// Full asset path of a unit's portrait, for Flutter's `Image.asset`.
  static String unitPortrait(UnitConfig unit) => 'assets/images/units/${unit.eraId}/${unit.id}_portrait.png';

  static String turretPortrait(TurretConfig turret) =>
      'assets/images/turrets/${turret.eraId}/${turret.id}_portrait.png';

  static ({String image, String rig}) unit(UnitConfig unit, BattleSide side) =>
      (image: _image('units', unit.eraId, unit.id, side.name), rig: _rig('units', unit.eraId, unit.id));

  static ({String image, String rig}) turret(TurretConfig turret, BattleSide side) =>
      (image: _image('turrets', turret.eraId, turret.id, side.name), rig: _rig('turrets', turret.eraId, turret.id));

  static ({String image, String rig}) base(String eraId, String piece, BattleSide side) =>
      (image: _image('bases', eraId, 'base_$piece', side.name), rig: _rig('bases', eraId, 'base_$piece'));

  /// Full asset path of a realm's floating island on the realm map (a whole
  /// picture on a 1000x800 frame), for Flutter's `Image.asset`.
  static String realmIsland(RealmTheme theme) => 'assets/images/world/island_${theme.name}.png';
}

/// A rig with the atlas for one team colour.
class ArtAsset {
  const ArtAsset(this.rig, this.image);

  final Rig rig;
  final Image image;

  RigAnimator animate(AnimationSet clips) => RigAnimator(rig: rig, image: image, clips: clips);
}

/// Loads atlases and rigs up front so summoning or building never waits on
/// disk. Missing art is logged once and the caller falls back to placeholders.
class ArtLibrary {
  ArtLibrary({required Images images, required AssetsCache assets}) : _images = images, _assets = assets;

  final Images _images;
  final AssetsCache _assets;
  final Map<String, ArtAsset> _loaded = {};
  final Map<String, Rig> _rigs = {};

  Future<void> loadUnit(UnitConfig unit, BattleSide side) => _load(ArtPaths.unit(unit, side));

  Future<void> loadTurret(TurretConfig turret, BattleSide side) => _load(ArtPaths.turret(turret, side));

  Future<void> loadBase(String eraId, BattleSide side) async {
    await _load(ArtPaths.base(eraId, 'ground', side));
    await _load(ArtPaths.base(eraId, 'floor', side));
  }

  ArtAsset? unit(UnitConfig unit, BattleSide side) => _loaded[ArtPaths.unit(unit, side).image];

  ArtAsset? turret(TurretConfig turret, BattleSide side) => _loaded[ArtPaths.turret(turret, side).image];

  ArtAsset? baseGround(String eraId, BattleSide side) => _loaded[ArtPaths.base(eraId, 'ground', side).image];

  ArtAsset? baseFloor(String eraId, BattleSide side) => _loaded[ArtPaths.base(eraId, 'floor', side).image];

  Future<void> _load(({String image, String rig}) paths) async {
    if (_loaded.containsKey(paths.image)) return;
    try {
      final rig = _rigs[paths.rig] ??= Rig.fromJson(await _assets.readJson(paths.rig));
      _loaded[paths.image] = ArtAsset(rig, await _images.load(paths.image));
    } on Object catch (error) {
      debugPrint('Art missing, using placeholder: ${paths.image} ($error)');
    }
  }
}
