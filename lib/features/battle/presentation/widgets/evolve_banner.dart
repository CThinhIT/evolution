import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../core/utils/ui_scale.dart';
import '../../engine/game/battle_hud_model.dart';

/// Big banner that slides in for a moment after each evolution: amber for
/// the player's, crimson when the enemy moves to a new era.
class EvolveBanner extends StatefulWidget {
  const EvolveBanner({super.key, required this.evolutions, required this.era, required this.enemyEra});

  final ValueListenable<int> evolutions;
  final ValueListenable<EraStatus> era;
  final ValueListenable<EraConfig> enemyEra;

  @override
  State<EvolveBanner> createState() => _EvolveBannerState();
}

class _EvolveBannerState extends State<EvolveBanner> {
  static const _visibleFor = Duration(milliseconds: 2400);

  bool _visible = false;
  bool _enemy = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    widget.evolutions.addListener(_showPlayer);
    widget.enemyEra.addListener(_showEnemy);
  }

  @override
  void dispose() {
    widget.evolutions.removeListener(_showPlayer);
    widget.enemyEra.removeListener(_showEnemy);
    _hide?.cancel();
    super.dispose();
  }

  void _showPlayer() => _show(enemy: false);

  void _showEnemy() => _show(enemy: true);

  void _show({required bool enemy}) {
    setState(() {
      _visible = true;
      _enemy = enemy;
    });
    _hide?.cancel();
    _hide = Timer(_visibleFor, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final era = _enemy ? widget.enemyEra.value : widget.era.value.era;
    final label = AppStrings.eraLabel(era.order, era.name);
    final text = _enemy ? AppStrings.enemyEvolvedTo(label) : AppStrings.evolvedTo(label);
    return Align(
      alignment: const Alignment(0, -0.35),
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, -0.4),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 28 * scale, vertical: 12 * scale),
            decoration: BoxDecoration(
              color: GamePalette.ink.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18 * scale),
              border: Border.all(color: _enemy ? GamePalette.enemyTeam : GamePalette.amber, width: 3),
            ),
            child: Text(
              text.toUpperCase(),
              style: AppTextStyles.screenTitle(
                scale,
              ).copyWith(color: _enemy ? GamePalette.enemyTeamLight : GamePalette.amberLight),
            ),
          ),
        ),
      ),
    );
  }
}
