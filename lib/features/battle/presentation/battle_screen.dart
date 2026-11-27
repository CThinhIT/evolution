import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/router/app_routes.dart';
import '../domain/entities/battle_setup.dart';
import '../engine/game/evolution_battle_game.dart';
import 'cubit/battle_cubit.dart';
import '../../../core/utils/ui_scale.dart';
import '../domain/entities/battle_side.dart';
import 'widgets/battle_hud.dart';
import 'widgets/build_panel.dart';
import 'widgets/evolve_banner.dart';
import 'widgets/battle_result_overlay.dart';
import 'widgets/pause_overlay.dart';

/// Hosts the Flame game and the Flutter HUD for one match.
///
/// The game instance lives as long as this screen: created once in the state,
/// paused when the app goes to the background or the back button is pressed,
/// frozen when a base falls.
class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key, required this.setup, required this.routeArgs});

  final BattleSetup setup;

  /// Used to restart the same match from the result screen.
  final BattleRouteArgs routeArgs;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  final BattleCubit _cubit = BattleCubit();
  late final EvolutionBattleGame _game = EvolutionBattleGame(setup: widget.setup, onBattleEnded: _cubit.finish);
  late final AppLifecycleListener _lifecycle;
  bool _buildOpen = false;

  void _toggleBuild() => setState(() => _buildOpen = !_buildOpen);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _cubit.pause);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _cubit.close();
    // Children (HUD listeners) are disposed before this state, so the
    // notifiers can be released safely here.
    _game.hud.dispose();
    super.dispose();
  }

  void _onStatusChanged(BuildContext context, BattleState state) {
    if (state.isRunning) {
      _game.resumeEngine();
    } else {
      _game.pauseEngine();
    }
  }

  void _leave() => Navigator.of(context).pop();

  void _playAgain() => Navigator.of(context).pushReplacementNamed(AppRoutes.battle, arguments: widget.routeArgs);

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<BattleCubit, BattleState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_cubit.state.isFinished) {
              _leave();
            } else {
              _cubit.pause();
            }
          },
          child: Scaffold(
            // StackFit.expand: every layer covers the whole screen. Without it
            // the Stack would size itself to its non-positioned children.
            body: Stack(
              fit: StackFit.expand,
              children: [
                GameWidget(game: _game),
                SafeArea(
                  child: BattleHud(
                    setup: widget.setup,
                    hud: _game.hud,
                    onSummon: _game.summonForPlayer,
                    onPause: _cubit.pause,
                    onToggleBuild: _toggleBuild,
                    onEvolve: () => _game.evolve(BattleSide.player),
                    onAbility: () => _game.useAbility(BattleSide.player),
                  ),
                ),
                IgnorePointer(
                  child: EvolveBanner(
                    evolutions: _game.hud.evolutions,
                    era: _game.hud.era,
                    enemyEra: _game.hud.enemyEra,
                  ),
                ),
                if (_buildOpen)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(10 * context.uiScale, 72 * context.uiScale, 0, 0),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 420 * context.uiScale,
                            maxHeight: MediaQuery.sizeOf(context).height - 200 * context.uiScale,
                          ),
                          child: BuildPanel(
                            controller: _game,
                            hud: _game.hud,
                            onClose: _toggleBuild,
                          ),
                        ),
                      ),
                    ),
                  ),
                BlocBuilder<BattleCubit, BattleState>(
                  builder: (context, state) => switch (state.status) {
                    BattleStatus.running => const SizedBox.shrink(),
                    BattleStatus.paused => PauseOverlay(onResume: _cubit.resume, onLeave: _leave),
                    BattleStatus.finished => BattleResultOverlay(
                      summary: state.summary!,
                      onPlayAgain: _playAgain,
                      onLeave: _leave,
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
