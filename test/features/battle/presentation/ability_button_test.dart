import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/core/constants/app_strings.dart';
import 'package:project_evolution/features/battle/engine/game/battle_hud_model.dart';
import 'package:project_evolution/features/battle/engine/systems/ability_system.dart';
import 'package:project_evolution/features/battle/presentation/widgets/ability_button.dart';

void main() {
  Future<ValueNotifier<AbilityStatus>> pumpButton(
    WidgetTester tester,
    AbilityBlock block,
    VoidCallback onPressed,
  ) async {
    final status = ValueNotifier<AbilityStatus>((
      name: 'Mưa Đá Núi Lửa',
      block: block,
      cooldown: 0,
      lockedSeconds: 0,
      xpCost: 200,
    ));
    addTearDown(status.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AbilityButton(status: status, onPressed: onPressed),
          ),
        ),
      ),
    );
    return status;
  }

  testWidgets('shows the XP cost and fires when ready', (tester) async {
    var uses = 0;
    await pumpButton(tester, AbilityBlock.none, () => uses++);

    expect(find.text(AppStrings.xpCost(200)), findsOneWidget);
    expect(find.bySemanticsLabel('Mưa Đá Núi Lửa · tốn 200 KN'), findsOneWidget);
    await tester.tap(find.byType(AbilityButton));
    expect(uses, 1);
  });

  testWidgets('does nothing while the XP bar holds less than the cost', (tester) async {
    var uses = 0;
    await pumpButton(tester, AbilityBlock.notEnoughXp, () => uses++);

    await tester.tap(find.byType(AbilityButton));
    expect(uses, 0);
    expect(find.text(AppStrings.xpCost(200)), findsOneWidget);
  });
}
