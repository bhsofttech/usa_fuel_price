import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/pages/onboarding/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('OnboardingScreen renders Step 1 with Fuel & EV Prices content',
      (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: OnboardingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title & Eyebrow
    expect(find.text('USA FUEL'), findsOneWidget);
    expect(find.text('Skip Tour'), findsOneWidget);
    expect(find.text('STEP 1 OF 3 • USA FUEL INTELLIGENCE'), findsOneWidget);
    expect(find.text('USA Fuel &\nEV Energy Prices'), findsOneWidget);

    // Verify Step 1 preview mockup elements
    expect(find.text('USA National Fuel Average'), findsOneWidget);
    expect(find.text('Regular Gas'), findsOneWidget);
    expect(find.text('Mid-Grade'), findsOneWidget);
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text('Diesel Fuel'), findsOneWidget);
    expect(find.text('EV Charging'), findsOneWidget);
    expect(find.text('Lowest: Texas (\$2.89)'), findsOneWidget);

    // Verify button says "Continue"
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets(
      'Tapping Continue advances through Step 2 and Step 3, then completes onboarding',
      (tester) async {
    bool completed = false;
    await tester.pumpWidget(
      GetMaterialApp(
        home: OnboardingScreen(
          onCompleted: () {
            completed = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Continue to go to Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Verify Step 2: Route Trip Calculator
    expect(find.text('STEP 2 OF 3 • ROUTE TRIP CALCULATOR'), findsOneWidget);
    expect(find.text('Plan Road Trips &\nPredict Fuel Costs'), findsOneWidget);
    expect(find.text('Austin, TX  ➔  Denver, CO'), findsOneWidget);
    expect(find.text('924 MILES'), findsOneWidget);
    expect(find.text('Fuel Required'), findsOneWidget);
    expect(find.text('Est. Fuel Cost'), findsOneWidget);
    expect(find.text('Est. Tolls'), findsOneWidget);

    // Tap Continue to go to Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Verify Step 3: Garage & Compare
    expect(find.text('STEP 3 OF 3 • SMART DRIVING TOOLS'), findsOneWidget);
    expect(find.text('Garage Tracker &\nGas vs. EV Compare'), findsOneWidget);
    expect(find.text('2024 Ford F-150 vs. Tesla Model Y'), findsOneWidget);
    expect(find.text('TCO COMPARED'), findsOneWidget);

    // Verify button says "Get Started"
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);

    // Verify SharedPreferences flag was written
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kHasCompletedOnboardingKey), isTrue);
  });

  testWidgets('Tapping Skip Tour immediately marks onboarding as completed',
      (tester) async {
    bool completed = false;
    await tester.pumpWidget(
      GetMaterialApp(
        home: OnboardingScreen(
          onCompleted: () {
            completed = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Skip Tour on Step 1
    await tester.tap(find.text('Skip Tour'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);

    // Verify SharedPreferences flag was written
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kHasCompletedOnboardingKey), isTrue);
  });

  testWidgets('OnboardingScreen in revisit mode shows Close button and closes',
      (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: OnboardingScreen(isRevisit: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // In revisit mode, button says "Close"
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('OnboardingScreen does not overflow on narrow screens (320px width)',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const GetMaterialApp(
        home: OnboardingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Step 1 renders without error
    expect(tester.takeException(), isNull);

    // Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Round-Trip Mode'), findsOneWidget);

    // Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('TCO COMPARED'), findsOneWidget);
  });
}
