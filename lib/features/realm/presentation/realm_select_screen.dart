import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/game_palette.dart';
import '../../../core/utils/ui_scale.dart';
import '../../../data/config/game_catalog.dart';
import '../../../data/config/models/realm_config.dart';
import '../../../data/config/models/stage_config.dart';
import '../../../shared/widgets/game_button.dart';
import '../../../shared/widgets/game_panel.dart';
import '../../battle/engine/game/art_library.dart';
import 'realm_map_painters.dart';

/// The realm map: every realm is a floating island in one sky, heaven high,
/// the mortal world in the middle, the underworld low, in realm order from
/// left to right along a dashed trail. Tapping an island (or its name plate)
/// selects it; the panel on the left describes the selected realm and leads
/// into it. Realms that are not designed yet are dimmed and locked ("coming
/// soon").
///
/// In [StageMode.match] a playable realm goes straight into its main battle;
/// in [StageMode.trial] it opens the list of era trials. The sky and islands
/// move (bobbing, clouds, particles) unless the platform asks for reduced
/// motion.
class RealmSelectScreen extends StatefulWidget {
  const RealmSelectScreen({super.key, required this.catalog, required this.mode});

  final GameCatalog catalog;
  final StageMode mode;

  @override
  State<RealmSelectScreen> createState() => _RealmSelectScreenState();
}

class _RealmSelectScreenState extends State<RealmSelectScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _time = ValueNotifier(0);
  late RealmConfig _selected;

  @override
  void initState() {
    super.initState();
    final realms = widget.catalog.realms;
    _selected = realms.firstWhere(widget.catalog.canPlay, orElse: () => realms.first);
  }

  void _tick(Duration elapsed) => _time.value = elapsed.inMicroseconds / 1e6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _ticker.isActive) {
      _ticker.stop();
    } else if (!still && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final panelWidth = math.min(300 * scale, MediaQuery.sizeOf(context).width * 0.32);
    final modeName = widget.mode == StageMode.match ? AppStrings.modeMatch : AppStrings.modeTrial;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: RealmSkyPainter(_time)),
          SafeArea(
            minimum: EdgeInsets.all(12 * scale),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: panelWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          GameIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: AppStrings.back,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          SizedBox(width: 12 * scale),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  modeName,
                                  style: AppTextStyles.eyebrow(scale).copyWith(fontSize: 13 * scale, letterSpacing: 3),
                                ),
                                Text(
                                  AppStrings.chooseRealm,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.screenTitle(scale),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12 * scale),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _RealmPanel(
                              key: ValueKey(_selected.id),
                              realm: _selected,
                              catalog: widget.catalog,
                              mode: widget.mode,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12 * scale),
                Expanded(
                  child: _IslandMap(
                    catalog: widget.catalog,
                    selectedId: _selected.id,
                    time: _time,
                    onSelect: (realm) => setState(() => _selected = realm),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on RealmTheme {
  /// How high the realm floats: heaven at the top, the underworld at the
  /// bottom (0 = top of the map, 1 = bottom).
  double get height => switch (this) {
    RealmTheme.celestial => 0,
    RealmTheme.mortal => 0.5,
    RealmTheme.infernal => 1,
  };

  IconData get icon => switch (this) {
    RealmTheme.mortal => Icons.landscape_rounded,
    RealmTheme.celestial => Icons.wb_sunny_rounded,
    RealmTheme.infernal => Icons.local_fire_department_rounded,
  };

  Color get accent => switch (this) {
    RealmTheme.mortal => GamePalette.playerTeamDark,
    RealmTheme.celestial => GamePalette.amberDark,
    RealmTheme.infernal => GamePalette.enemyTeamDark,
  };
}

/// Lays the islands out over the map area: realm order from left to right,
/// height by theme. Islands get wider when the area is tall enough to keep
/// neighbours apart vertically.
class _IslandMap extends StatelessWidget {
  const _IslandMap({required this.catalog, required this.selectedId, required this.time, required this.onSelect});

  final GameCatalog catalog;
  final String selectedId;
  final ValueListenable<double> time;
  final ValueChanged<RealmConfig> onSelect;

  /// Island pictures are drawn on a 1000x800 frame.
  static const double _aspect = 0.8;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final realms = [...catalog.realms]..sort((a, b) => a.order.compareTo(b.order));
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final plateHeight = 30 * scale;
        final reserve = plateHeight * 0.6;
        var islandWidth = w * 0.46;
        if ((h - islandWidth * _aspect - reserve) / 2 < islandWidth * _aspect * 0.6) islandWidth = w * 0.38;
        islandWidth = math.min(islandWidth, (h - reserve) / _aspect * 0.62);
        final islandHeight = islandWidth * _aspect;
        final n = realms.length;
        final slots = [
          for (var i = 0; i < n; i++)
            (
              realm: realms[i],
              rect: Rect.fromLTWH(
                n == 1 ? (w - islandWidth) / 2 : (w - islandWidth) * i / (n - 1),
                (h - islandHeight - reserve) * realms[i].theme.height,
                islandWidth,
                islandHeight,
              ),
            ),
        ];
        // Higher islands first, so lower ones overlap them.
        final drawOrder = [...slots]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: RealmRoutePainter(
                  points: [for (final slot in slots) slot.rect.center],
                  strokeWidth: 3 * scale,
                ),
              ),
            ),
            for (final slot in drawOrder)
              Positioned.fromRect(
                rect: slot.rect,
                child: _Island(
                  key: ValueKey('realm-island-${slot.realm.id}'),
                  realm: slot.realm,
                  open: catalog.canPlay(slot.realm),
                  selected: slot.realm.id == selectedId,
                  time: time,
                  phase: slot.rect.left / math.max(1, w) * math.pi * 2,
                  onTap: () => onSelect(slot.realm),
                ),
              ),
            for (final slot in slots)
              Positioned(
                left: slot.rect.left,
                width: slot.rect.width,
                top: slot.rect.bottom - plateHeight * 0.4,
                height: plateHeight,
                child: Center(
                  child: _NamePlate(
                    key: ValueKey('realm-plate-${slot.realm.id}'),
                    realm: slot.realm,
                    open: catalog.canPlay(slot.realm),
                    selected: slot.realm.id == selectedId,
                    height: plateHeight,
                    onTap: () => onSelect(slot.realm),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Only the island's body answers taps, not the empty corners of its frame,
/// so overlapping frames do not steal taps from their neighbours.
class _BodyClipper extends CustomClipper<Rect> {
  const _BodyClipper();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width * 0.08, size.height * 0.1, size.width * 0.92, size.height * 0.94);

  @override
  bool shouldReclip(_BodyClipper oldClipper) => false;
}

class _Island extends StatelessWidget {
  const _Island({
    super.key,
    required this.realm,
    required this.open,
    required this.selected,
    required this.time,
    required this.phase,
    required this.onTap,
  });

  final RealmConfig realm;
  final bool open;
  final bool selected;
  final ValueListenable<double> time;
  final double phase;
  final VoidCallback onTap;

  /// Locked islands lose some colour and light.
  static const _dimmed = ColorFilter.matrix([
    0.6165, 0.2575, 0.026, 0, 0, //
    0.0765, 0.7975, 0.026, 0, 0, //
    0.0765, 0.2575, 0.566, 0, 12, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final picture = Image.asset(
      ArtPaths.realmIsland(realm.theme),
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => Icon(realm.theme.icon, size: 64 * scale, color: GamePalette.textLight),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: realm.name,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: ClipOval(
          clipper: const _BodyClipper(),
          clipBehavior: Clip.none,
          child: AnimatedBuilder(
            animation: time,
            builder: (context, child) =>
                Transform.translate(offset: Offset(0, math.sin(time.value * 0.9 + phase) * 5 * scale), child: child),
            child: AnimatedScale(
              scale: selected ? 1 : 0.9,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: IslandFxPainter(
                      theme: realm.theme,
                      time: time,
                      selected: selected,
                      locked: !open,
                      front: false,
                    ),
                  ),
                  if (open) picture else ColorFiltered(colorFilter: _dimmed, child: picture),
                  CustomPaint(
                    painter: IslandFxPainter(
                      theme: realm.theme,
                      time: time,
                      selected: selected,
                      locked: !open,
                      front: true,
                    ),
                  ),
                  if (!open)
                    Align(
                      alignment: const Alignment(0, -0.05),
                      child: Container(
                        width: 44 * scale,
                        height: 44 * scale,
                        decoration: BoxDecoration(
                          color: GamePalette.parchment,
                          shape: BoxShape.circle,
                          border: Border.all(color: GamePalette.ink, width: 3),
                          boxShadow: [BoxShadow(color: GamePalette.ink, offset: Offset(0, 3 * scale))],
                        ),
                        child: Icon(Icons.lock_rounded, size: 24 * scale, color: GamePalette.woodDark),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NamePlate extends StatelessWidget {
  const _NamePlate({
    super.key,
    required this.realm,
    required this.open,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final RealmConfig realm;
  final bool open;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        padding: EdgeInsets.symmetric(horizontal: 14 * scale),
        decoration: BoxDecoration(
          color: selected ? GamePalette.amberLight : GamePalette.parchment,
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: GamePalette.ink, width: selected ? 3 : 2.5),
          boxShadow: [BoxShadow(color: GamePalette.ink, offset: Offset(0, 3 * scale))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              open ? realm.theme.icon : Icons.lock_rounded,
              size: 16 * scale,
              color: open ? realm.theme.accent : GamePalette.woodDark,
            ),
            SizedBox(width: 6 * scale),
            Text(realm.name, style: AppTextStyles.panelTitle(scale).copyWith(fontSize: 15 * scale)),
          ],
        ),
      ),
    );
  }
}

/// Name, state, description and the way in for the selected realm.
class _RealmPanel extends StatelessWidget {
  const _RealmPanel({super.key, required this.realm, required this.catalog, required this.mode});

  final RealmConfig realm;
  final GameCatalog catalog;
  final StageMode mode;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final open = catalog.canPlay(realm);
    final eras = catalog.erasOf(realm);
    final ready = eras.takeWhile((era) => era.designed).length;
    final status = !open
        ? AppStrings.comingSoon
        : mode == StageMode.trial
        ? AppStrings.trialCount(catalog.trialsOf(realm).length)
        : ready < eras.length
        ? AppStrings.matchPartial(ready, eras.length)
        : AppStrings.matchSpan(eras.first.order, eras.last.order);
    return GamePanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(realm.theme.icon, size: 24 * scale, color: realm.theme.accent),
              SizedBox(width: 8 * scale),
              Expanded(
                child: Text(realm.name, style: AppTextStyles.panelTitle(scale).copyWith(fontSize: 24 * scale)),
              ),
            ],
          ),
          SizedBox(height: 4 * scale),
          Text(
            status,
            style: AppTextStyles.label(
              scale,
            ).copyWith(color: open ? GamePalette.playerTeamDark : GamePalette.amberDark),
          ),
          SizedBox(height: 8 * scale),
          Flexible(
            child: SingleChildScrollView(child: Text(realm.description, style: AppTextStyles.body(scale))),
          ),
          SizedBox(height: 12 * scale),
          GameButton(
            label: !open
                ? AppStrings.comingSoon
                : mode == StageMode.match
                ? AppStrings.enterBattle
                : AppStrings.chooseEra,
            icon: !open
                ? Icons.lock_rounded
                : mode == StageMode.match
                ? Icons.play_arrow_rounded
                : Icons.hourglass_bottom_rounded,
            onPressed: open ? () => _open(context) : null,
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context) {
    final navigator = Navigator.of(context);
    if (mode == StageMode.trial) {
      navigator.pushNamed(AppRoutes.trials, arguments: TrialsRouteArgs(realmId: realm.id));
      return;
    }
    final match = catalog.matchOf(realm);
    if (match == null) return;
    navigator.pushNamed(
      AppRoutes.battle,
      arguments: BattleRouteArgs(stageId: match.id, difficultyId: catalog.defaultDifficultyId),
    );
  }
}
