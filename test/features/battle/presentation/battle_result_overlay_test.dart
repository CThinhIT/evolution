import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/core/constants/app_strings.dart';
import 'package:project_evolution/features/battle/domain/entities/battle_summary.dart';
import 'package:project_evolution/features/battle/presentation/widgets/battle_result_overlay.dart';

void main() {
  Future<void> pumpOverlay(WidgetTester tester, BattleOutcome outcome, {VoidCallback? onPlayAgain}) async {
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BattleResultOverlay(
            summary: BattleSummary(
              outcome: outcome,
              duration: const Duration(minutes: 3, seconds: 7),
              unitsSummoned: 14,
              enemiesDefeated: 11,
              unitsLost: 6,
              eraReached: 'Thời 02 · Cổ Đại',
            ),
            onPlayAgain: onPlayAgain ?? () {},
            onLeave: () {},
          ),
        ),
      ),
    );
  }

  testWidgets('shows a victory with the match statistics', (tester) async {
    var replays = 0;
    await pumpOverlay(tester, BattleOutcome.victory, onPlayAgain: () => replays++);

    expect(find.text(AppStrings.victory.toUpperCase()), findsOneWidget);
    expect(find.text('3:07'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    await tester.tap(find.text(AppStrings.playAgain.toUpperCase()));
    expect(replays, 1);
  });

  testWidgets('shows a defeat', (tester) async {
    await pumpOverlay(tester, BattleOutcome.defeat);

    expect(find.text(AppStrings.defeat.toUpperCase()), findsOneWidget);
    expect(find.text(AppStrings.defeatBody), findsOneWidget);
  });

  test('formats durations as minutes and seconds', () {
    expect(BattleResultOverlay.formatDuration(const Duration(seconds: 59)), '0:59');
    expect(BattleResultOverlay.formatDuration(const Duration(minutes: 12, seconds: 5)), '12:05');
  });
}
