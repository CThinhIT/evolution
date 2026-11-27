import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/battle_summary.dart';

enum BattleStatus { running, paused, finished }

/// App-level battle state only. Per-frame data (positions, HP ticks) stays
/// inside the Flame game and never goes through this cubit.
class BattleState extends Equatable {
  const BattleState({this.status = BattleStatus.running, this.summary});

  final BattleStatus status;

  /// Set when [status] is [BattleStatus.finished].
  final BattleSummary? summary;

  bool get isRunning => status == BattleStatus.running;
  bool get isPaused => status == BattleStatus.paused;
  bool get isFinished => status == BattleStatus.finished;

  @override
  List<Object?> get props => [status, summary];
}

class BattleCubit extends Cubit<BattleState> {
  BattleCubit() : super(const BattleState());

  void pause() {
    if (state.isRunning) emit(const BattleState(status: BattleStatus.paused));
  }

  void resume() {
    if (state.isPaused) emit(const BattleState());
  }

  void finish(BattleSummary summary) {
    if (!state.isFinished) emit(BattleState(status: BattleStatus.finished, summary: summary));
  }
}
