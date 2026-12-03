import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_evolution/app/app.dart';
import 'package:project_evolution/app/router/app_router.dart';
import 'package:project_evolution/core/constants/app_strings.dart';
import 'package:project_evolution/data/config/game_catalog.dart';
import 'package:project_evolution/features/battle/domain/usecases/prepare_battle.dart';
import 'package:project_evolution/features/battle/presentation/widgets/battle_hud.dart';
import 'package:project_evolution/features/battle/presentation/widgets/summon_card.dart';

import '../helpers/test_catalog.dart';

void main() {
  late GameCatalog catalog;

  setUpAll(() async => catalog = await loadBundledCatalog());

  /// A common Android phone in landscape, to catch layout overflow.
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The menu backdrop animates forever; reduced motion holds it still so
    // pumpAndSettle can settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProjectEvolutionApp(
        router: AppRouter(catalog: catalog, prepareBattle: PrepareBattle(catalog)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.text(label.toUpperCase());

  testWidgets('main menu shows the title, both play modes and the other actions', (tester) async {
    await pumpApp(tester);

    expect(find.text(AppStrings.titleMain), findsOneWidget);
    expect(find.text('Hạ Giới · 7 thời tiến hóa'), findsOneWidget);
    expect(button(AppStrings.modeMatch), findsOneWidget);
    expect(button(AppStrings.modeTrial), findsOneWidget);
    expect(button(AppStrings.army), findsOneWidget);
    expect(button(AppStrings.settings), findsOneWidget);
  });

  testWidgets('the realm map floats every realm as an island, the undesigned ones locked', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.modeMatch));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.chooseRealm), findsOneWidget);
    expect(find.text(AppStrings.modeMatch), findsOneWidget);
    for (final id in ['mortal_realm', 'celestial_realm', 'infernal_realm']) {
      expect(find.byKey(ValueKey('realm-island-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('realm-plate-$id')), findsOneWidget);
    }
    // The playable realm starts selected: its plate and the panel name it.
    expect(find.text('Hạ Giới'), findsNWidgets(2));
    expect(find.text('Thiên Giới'), findsOneWidget);
    expect(find.text('Địa Ngục'), findsOneWidget);
    expect(find.text(AppStrings.matchSpan(1, 7)), findsOneWidget);
    expect(button(AppStrings.enterBattle), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets, reason: 'locked islands and plates show a lock');

    // Heaven floats above the mortal world, the underworld below it.
    final mortal = tester.getRect(find.byKey(const ValueKey('realm-island-mortal_realm')));
    final celestial = tester.getRect(find.byKey(const ValueKey('realm-island-celestial_realm')));
    final infernal = tester.getRect(find.byKey(const ValueKey('realm-island-infernal_realm')));
    expect(celestial.top, lessThan(mortal.top));
    expect(infernal.top, greaterThan(mortal.top));
    expect(mortal.left, lessThan(celestial.left));
    expect(celestial.left, lessThan(infernal.left));

    // Selecting a locked realm shows it, but it cannot be entered.
    await tester.tap(find.byKey(const ValueKey('realm-plate-celestial_realm')));
    await tester.pumpAndSettle();
    expect(find.text('Thiên Giới'), findsNWidgets(2));
    expect(button(AppStrings.comingSoon), findsOneWidget);
    expect(button(AppStrings.enterBattle), findsNothing);

    // Tapping the island body selects it too.
    await tester.tap(find.byKey(const ValueKey('realm-island-mortal_realm')));
    await tester.pumpAndSettle();
    expect(button(AppStrings.enterBattle), findsOneWidget);
  });

  testWidgets('the underworld island opens with its first era and leads into its battle', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.modeMatch));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('realm-plate-infernal_realm')));
    await tester.pumpAndSettle();
    expect(find.text('Địa Ngục'), findsNWidgets(2), reason: 'its plate and the panel name it');
    expect(find.text(AppStrings.matchSpan(1, 7)), findsOneWidget);
    expect(button(AppStrings.comingSoon), findsNothing);

    // Regression: the longer era name once squeezed the stage chip beside it
    // into an overflow; the chip now steps aside when there is no room.
    await tester.tap(button(AppStrings.enterBattle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byWidgetPredicate((widget) => widget is GameWidget), findsOneWidget);
    expect(find.text('Thời 01 · Hồng Hoang Ngục'), findsOneWidget);
    expect(find.text('Lava Behemoth'), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.summonTooltip('Pit Imp', 50)), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.pause));
    await tester.pump();
    await tester.tap(button(AppStrings.leaveBattle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(AppStrings.chooseRealm), findsOneWidget);
  });

  testWidgets('the era-trial mode lists one trial per era of the realm', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.modeTrial));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseRealm), findsOneWidget);
    expect(find.text(AppStrings.modeTrial), findsOneWidget);
    expect(find.text(AppStrings.trialCount(7)), findsOneWidget);

    await tester.tap(button(AppStrings.chooseEra));
    await tester.pumpAndSettle();
    expect(find.text('${AppStrings.modeTrial} · Hạ Giới'), findsOneWidget);
    expect(find.text('Thung Lũng Khói'), findsOneWidget);
    expect(find.text('Đồng Bằng Mặt Trời'), findsOneWidget);
    expect(find.text('THỜI 01 · NGUYÊN THỦY'), findsOneWidget);
  });

  testWidgets('army screen lists the era roster from config and goes back', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.army));
    await tester.pumpAndSettle();

    expect(find.text('Thời 01 · Nguyên Thủy'), findsOneWidget);
    expect(find.text('Stone Warrior'), findsOneWidget);
    expect(find.text('Mammoth King'), findsOneWidget);
    expect(find.text('Đập Đá'), findsOneWidget, reason: 'unit skills are listed');
    expect(find.text('Tiếng Gầm Cổ Đại'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.titleMain), findsOneWidget);
  });

  testWidgets('settings opens its placeholder', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.settings));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.settingsComingTitle), findsOneWidget);
  });

  testWidgets('battle opens with the HUD, pauses and returns to the menu', (tester) async {
    await pumpApp(tester);

    await tester.tap(button(AppStrings.modeMatch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseRealm), findsOneWidget);

    await tester.tap(button(AppStrings.enterBattle));
    // The Flame game loop keeps scheduling frames, so pump fixed durations
    // instead of pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final gameWidget = find.byWidgetPredicate((widget) => widget is GameWidget);
    expect(gameWidget, findsOneWidget);
    // Regression: the battle Stack once collapsed to 0x0 and hid everything.
    expect(tester.getSize(gameWidget), const Size(915, 412));
    expect(tester.getSize(find.byType(BattleHud)).width, greaterThan(800));
    // The pause button hugs the right edge.
    expect(tester.getRect(find.byTooltip(AppStrings.pause)).right, greaterThan(880));
    expect(find.text('Thời 01 · Nguyên Thủy'), findsOneWidget);
    expect(find.text('Mammoth King'), findsOneWidget);
    expect(find.text('175'), findsOneWidget, reason: 'starting Battle Gold');
    expect(find.text(AppStrings.xpProgress(0, 1000)), findsOneWidget);
    expect(find.text(AppStrings.enemyEra(1)), findsOneWidget, reason: 'the enemy era is shown');
    expect(find.bySemanticsLabel(AppStrings.evolve), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.summonTooltip('Stone Warrior', 50)), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.build));
    await tester.pump();
    expect(find.text(AppStrings.levelLabel(1)), findsOneWidget);
    expect(find.text('Ná Đá'), findsOneWidget);
    expect(find.text('Cần Bật Đá'), findsOneWidget);
    await tester.tap(find.byTooltip(AppStrings.close));
    await tester.pump();
    expect(find.text(AppStrings.levelLabel(1)), findsNothing);

    await tester.tap(find.byTooltip(AppStrings.pause));
    await tester.pump();
    expect(button(AppStrings.resume), findsOneWidget);

    await tester.tap(button(AppStrings.leaveBattle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(AppStrings.chooseRealm), findsOneWidget, reason: 'back on the realm map');
    expect(find.byWidgetPredicate((widget) => widget is GameWidget), findsNothing);
  });

  testWidgets('the summon bar folds into one low row, stays folded and opens again', (tester) async {
    addTearDown(() => BattleHud.compact.value = false);
    await pumpApp(tester);

    Future<void> enterBattle() async {
      await tester.tap(button(AppStrings.modeMatch));
      await tester.pumpAndSettle();
      await tester.tap(button(AppStrings.enterBattle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await enterBattle();
    final fullHeight = tester.getSize(find.byType(SummonCard).first).height;
    final fullTop = tester.getTopLeft(find.byType(SummonCard).first).dy;
    expect(find.text('Mammoth King'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.collapseHud));
    await tester.pump();
    expect(BattleHud.compact.value, isTrue);
    expect(find.text('Mammoth King'), findsNothing, reason: 'small cards show no names');
    expect(find.bySemanticsLabel(AppStrings.summonTooltip('Stone Warrior', 50)), findsOneWidget);
    expect(tester.getSize(find.byType(SummonCard).first).height, lessThan(fullHeight * 0.75));
    expect(tester.getTopLeft(find.byType(SummonCard).first).dy, greaterThan(fullTop), reason: 'the bar sits lower');
    expect(find.byTooltip(AppStrings.build), findsOneWidget, reason: 'every control is still there');
    expect(find.byTooltip(AppStrings.expandHud), findsOneWidget);

    // The next battle opens folded too.
    await tester.tap(find.byTooltip(AppStrings.pause));
    await tester.pump();
    await tester.tap(button(AppStrings.leaveBattle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    await enterBattle();
    expect(find.byTooltip(AppStrings.expandHud), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.expandHud));
    await tester.pump();
    expect(find.text('Mammoth King'), findsOneWidget);
    expect(tester.getSize(find.byType(SummonCard).first).height, fullHeight);
  });

  testWidgets('the drag hint fades out after a few seconds', (tester) async {
    await pumpApp(tester);
    await tester.tap(button(AppStrings.modeMatch));
    await tester.pumpAndSettle();
    await tester.tap(button(AppStrings.enterBattle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    double hintOpacity() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: find.text(AppStrings.dragHint), matching: find.byType(AnimatedOpacity)),
        )
        .opacity;
    expect(hintOpacity(), 1);
    for (var i = 0; i < BattleHud.hintSeconds * 2 + 1; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(hintOpacity(), 0);
  });
}
