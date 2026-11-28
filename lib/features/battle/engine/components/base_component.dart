import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../../../../core/theme/game_palette.dart';
import '../../domain/entities/battle_side.dart';
import '../entities/combat_target.dart';
import '../entities/turret_component.dart';
import '../game/art_library.dart';
import '../game/battle_colors.dart';

/// Stacking data of one base piece, in rig units, read from the SVG's
/// `data-stack-top`, `data-stack-x` and `data-turret-anchor`.
class _PieceGeometry {
  _PieceGeometry(
    ArtAsset? art, {
    required ui.Size size,
    required this.stackTop,
    required this.stackX,
    required this.anchor,
  }) : width = art?.rig.width ?? size.width,
       height = art?.rig.height ?? size.height {
    final rig = art?.rig;
    if (rig != null) {
      stackTop = rig.metaNumber('stackTop', stackTop);
      stackX = rig.metaNumber('stackX', stackX);
      anchor = rig.metaPoint('turretAnchor', anchor);
    }
  }

  final double width;
  final double height;
  double stackTop;
  double stackX;
  ui.Offset anchor;
}

/// A side's base: a ground building plus up to [maxLevels] − 1 stacked
/// floors, each level with one turret slot on its front ledge.
///
/// Geometry is authored facing right (battlefield on the right) and mirrored
/// for the enemy. Without art it draws simple blocks with the same layout.
class BaseComponent extends PositionComponent implements CombatTarget {
  BaseComponent({
    required this.side,
    required String displayName,
    required int maxHp,
    required this.maxLevels,
    required Vector2 position,
    required Vector2 size,
    ArtAsset? groundArt,
    ArtAsset? floorArt,
  }) : _displayName = displayName,
       _maxHp = maxHp,
       _currentHp = maxHp,
       _groundArt = groundArt,
       _floorArt = floorArt,
       turrets = List<TurretComponent?>.filled(maxLevels, null),
       _ground = _groundGeometry(groundArt, size),
       _floor = _floorGeometry(floorArt, size),
       super(position: position, size: size);

  static _PieceGeometry _groundGeometry(ArtAsset? art, Vector2 size) => _PieceGeometry(
    art,
    size: ui.Size(size.x * 2, size.y * 2),
    stackTop: 150,
    stackX: 50,
    anchor: const ui.Offset(396, 266),
  );

  static _PieceGeometry _floorGeometry(ArtAsset? art, Vector2 size) => _PieceGeometry(
    art,
    size: ui.Size(size.x * 2, size.y),
    stackTop: 20,
    stackX: -50,
    anchor: const ui.Offset(240, 176),
  );

  /// Rig units to world units.
  static const double _scale = 0.5;
  static const double _shakeSeconds = 0.15;
  static const double _shakeDistance = 3;
  static const double _hpBarHeight = 16;
  static const double _hpBarGap = 14;
  static const double _labelGap = 6;

  @override
  final BattleSide side;
  final int maxLevels;
  String _displayName;
  int _maxHp;
  ArtAsset? _groundArt;
  ArtAsset? _floorArt;

  /// Turret per level, index 0 = ground level.
  final List<TurretComponent?> turrets;

  _PieceGeometry _ground;
  _PieceGeometry _floor;

  String get displayName => _displayName;
  int get maxHp => _maxHp;

  /// Rebuilds the base in a new era's style: new art, name and maximum HP.
  /// Floors stay; the current HP becomes [hp] (callers keep its share).
  void enterEra({
    required String displayName,
    required int maxHp,
    required int hp,
    required ArtAsset? groundArt,
    required ArtAsset? floorArt,
  }) {
    _displayName = displayName;
    _maxHp = maxHp;
    _currentHp = hp.clamp(0, maxHp);
    _groundArt = groundArt;
    _floorArt = floorArt;
    _ground = _groundGeometry(groundArt, size);
    _floor = _floorGeometry(floorArt, size);
    _layoutPieces();
    if (isLoaded) {
      _label?.text = displayName;
      _layoutHud();
    }
  }

  int _currentHp;
  int _levels = 1;
  double _shakeTimer = 0;

  /// World-unit rectangles (local, unmirrored) of each built level's piece.
  final List<ui.Rect> _pieces = [];

  final ui.Paint _artPaint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  final ui.Paint _barBackPaint = ui.Paint()..color = GamePalette.ink;
  late final ui.Paint _teamPaint = ui.Paint()..color = side.teamColor;
  final ui.Paint _woodPaint = ui.Paint()..color = GamePalette.wood;
  final ui.Paint _outline = ui.Paint()
    ..color = GamePalette.ink
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 4;
  late ui.RRect _hpBarBack;
  late ui.Rect _hpFill;
  TextComponent? _label;
  TextComponent? _hpText;

  int get currentHp => _currentHp;
  double get hpRatio => _maxHp == 0 ? 0 : _currentHp / _maxHp;
  int get levels => _levels;

  @override
  bool get isAlive => _currentHp > 0;

  /// The wall facing the battlefield.
  @override
  double get frontX => side == BattleSide.player ? position.x + width : position.x;

  @override
  double get aimY => position.y + height * 0.45;

  @override
  int get defense => 0;

  /// Bases have no defense, so the scaling never matters.
  @override
  double get defenseScaling => 1;

  @override
  int receiveDamage(int amount, {bool ranged = false}) {
    if (!isAlive || amount <= 0) return 0;
    final before = _currentHp;
    setHp(_currentHp - amount);
    _shakeTimer = _shakeSeconds;
    return before - _currentHp;
  }

  /// Sets HP within 0..maxHp and refreshes the bar and label.
  void setHp(int value) {
    final clamped = value.clamp(0, maxHp);
    if (clamped == _currentHp) return;
    _currentHp = clamped;
    if (isLoaded) _refreshHpBar();
  }

  /// Adds a floor. Callers check cost and the level cap first.
  void addLevel() {
    if (_levels >= maxLevels) return;
    _levels += 1;
    _layoutPieces();
    if (isLoaded) _layoutHud();
  }

  /// World point where the turret of [level] (0-based) stands.
  Vector2 turretStandPoint(int level) {
    final local = _anchorLocal(level);
    final x = side == BattleSide.player ? local.dx : width - local.dx;
    return Vector2(position.x + x, position.y + local.dy);
  }

  ui.Offset _anchorLocal(int level) {
    final piece = _pieces.length > level ? _pieces[level] : _pieceRect(level);
    final geometry = level == 0 ? _ground : _floor;
    return ui.Offset(piece.left + geometry.anchor.dx * _scale, piece.top + geometry.anchor.dy * _scale);
  }

  ui.Rect _pieceRect(int level) {
    var rect = ui.Rect.fromLTWH(0, height - _ground.height * _scale, _ground.width * _scale, _ground.height * _scale);
    var below = _ground;
    for (var i = 1; i <= level; i++) {
      final left = rect.left + below.stackX * _scale;
      final bottom = rect.top + below.stackTop * _scale;
      rect = ui.Rect.fromLTWH(left, bottom - _floor.height * _scale, _floor.width * _scale, _floor.height * _scale);
      below = _floor;
    }
    return rect;
  }

  void _layoutPieces() {
    _pieces
      ..clear()
      ..addAll([for (var i = 0; i < _levels; i++) _pieceRect(i)]);
  }

  double get _topY => _pieces.isEmpty ? 0 : _pieces.map((r) => r.top).reduce((a, b) => a < b ? a : b);

  @override
  Future<void> onLoad() async {
    _layoutPieces();
    final shadows = [
      for (final offset in const [ui.Offset(-2, -2), ui.Offset(2, 2), ui.Offset(2, -2), ui.Offset(-2, 2)])
        Shadow(color: GamePalette.ink, offset: offset),
    ];
    _label = TextComponent(
      text: displayName,
      anchor: Anchor.bottomCenter,
      textRenderer: TextPaint(
        style: TextStyle(color: GamePalette.textLight, fontSize: 22, fontWeight: FontWeight.w900, shadows: shadows),
      ),
    );
    _hpText = TextComponent(
      text: _hpLabel,
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(color: GamePalette.textLight, fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
    await addAll([_label!, _hpText!]);
    _layoutHud();
  }

  String get _hpLabel => '$_currentHp / $maxHp';

  void _layoutHud() {
    final barTop = _topY - _hpBarGap - _hpBarHeight;
    _hpBarBack = ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(width * 0.08, barTop, width * 0.84, _hpBarHeight),
      const ui.Radius.circular(6),
    );
    _label?.position = Vector2(width / 2, barTop - _labelGap);
    _hpText?.position = Vector2(width / 2, barTop + _hpBarHeight / 2);
    _refreshHpBar();
  }

  void _refreshHpBar() {
    final track = _hpBarBack.outerRect.deflate(3);
    _hpFill = ui.Rect.fromLTWH(track.left, track.top, track.width * hpRatio, track.height);
    _hpText?.text = _hpLabel;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_shakeTimer > 0) _shakeTimer -= dt;
  }

  @override
  void render(ui.Canvas canvas) {
    canvas.save();
    if (_shakeTimer > 0) {
      canvas.translate((_shakeTimer * 97).floor().isEven ? _shakeDistance : -_shakeDistance, 0);
    }
    if (side == BattleSide.enemy) {
      canvas
        ..translate(width, 0)
        ..scale(-1, 1);
    }
    for (var level = 0; level < _pieces.length; level++) {
      final art = level == 0 ? _groundArt : _floorArt;
      final piece = _pieces[level];
      if (art != null) {
        _drawArt(canvas, art, piece);
      } else {
        _drawPlaceholder(canvas, piece, level);
      }
    }
    canvas.restore();

    canvas
      ..drawRRect(_hpBarBack, _barBackPaint)
      ..drawRect(_hpFill, _teamPaint);
  }

  void _drawArt(ui.Canvas canvas, ArtAsset art, ui.Rect piece) {
    canvas
      ..save()
      ..translate(piece.left, piece.top)
      ..scale(_scale);
    for (final part in art.rig.parts) {
      canvas.drawImageRect(art.image, part.source, part.destination, _artPaint);
    }
    canvas.restore();
  }

  void _drawPlaceholder(ui.Canvas canvas, ui.Rect piece, int level) {
    final geometry = level == 0 ? _ground : _floor;
    final deckY = piece.top + geometry.anchor.dy * _scale;
    final body = ui.Rect.fromLTRB(
      piece.left + piece.width * 0.08,
      piece.top + 12,
      piece.left + piece.width * 0.7,
      piece.bottom,
    );
    final ledge = ui.Rect.fromLTRB(body.right - 8, deckY, piece.right - 6, deckY + 12);
    canvas
      ..drawRect(body, _woodPaint)
      ..drawRect(body, _outline)
      ..drawRect(ledge, _teamPaint)
      ..drawRect(ledge, _outline);
  }
}
