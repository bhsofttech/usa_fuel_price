import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/pages/home_setup_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (MethodCall methodCall) async {
        return <String>['wifi'];
      },
    );
  });

  testWidgets('Gas and Stock tabs are locked by default and show popup on tap',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const HomeSetupScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Verify Gas and Stock labels exist in navigation
    expect(find.text('Gas'), findsWidgets);
    expect(find.text('Stock'), findsWidgets);

    final state =
        tester.state<HomeSetupScreenState>(find.byType(HomeSetupScreen));

    // Tap Gas tab (Index 2)
    await state.handleTabTap(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify popup appears with title, content, and buttons
    expect(find.text('Unlock Gas'), findsOneWidget);
    expect(find.text('Watch a short video ad to unlock Gas.'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Watch'), findsOneWidget);

    // Verify "24 hours" is NOT mentioned anywhere in popup
    expect(find.textContaining('24 hour'), findsNothing);
    expect(find.textContaining('24 hr'), findsNothing);

    // Tap Cancel button
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify popup is dismissed
    expect(find.text('Unlock Gas'), findsNothing);

    // Tap Stock tab (Index 4)
    await state.handleTabTap(4);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify popup appears for Stock
    expect(find.text('Unlock Stock'), findsOneWidget);
    expect(find.text('Watch a short video ad to unlock Stock.'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Watch'), findsOneWidget);

    // Verify "24 hours" is NOT mentioned anywhere in popup
    expect(find.textContaining('24 hour'), findsNothing);
    expect(find.textContaining('24 hr'), findsNothing);

    // Tap Cancel button
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Unlock Stock'), findsNothing);
  });

  testWidgets('Unlocked tabs do not show popup when within 24 hours',
      (WidgetTester tester) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final unlockUntil = now + (24 * 60 * 60 * 1000); // 24 hours

    // Simulate already unlocked in SharedPreferences
    SharedPreferences.setMockInitialValues({
      'gas_unlock_time': unlockUntil,
      'stock_unlock_time': unlockUntil,
    });

    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const HomeSetupScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final state =
        tester.state<HomeSetupScreenState>(find.byType(HomeSetupScreen));

    // Tap on Gas tab
    await state.handleTabTap(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify popup does NOT appear
    expect(find.text('Unlock Gas'), findsNothing);

    // Tap on Stock tab
    await state.handleTabTap(4);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify popup does NOT appear
    expect(find.text('Unlock Stock'), findsNothing);
  });
}
