import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  group('GoogleAdsController Tests', () {
    test('onInit does not load ads initially', () {
      final controller = GoogleAdsController();
      controller.onInit();
      // Should not throw and navigationFrequency should be 3
      expect(GoogleAdsController.navigationFrequency, 3);
      expect(GoogleAdsController.maxFailedLoadAttempts, 3);
    });

    test('1st and 2nd tap directly execute action without ad loading', () async {
      final controller = GoogleAdsController();
      int actionCalls = 0;

      // 1st tap
      await controller.navigateWithAd(onAction: () {
        actionCalls++;
      });
      expect(actionCalls, 1);

      // 2nd tap
      await controller.navigateWithAd(onAction: () {
        actionCalls++;
      });
      expect(actionCalls, 2);
    });
  });

  group('AdLoadingDialog Widget Tests', () {
    testWidgets('AdLoadingDialog renders attractive UI with spinner and copy',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdLoadingDialog(),
          ),
        ),
      );

      // Verify text
      expect(find.text('Loading Ad...'), findsOneWidget);
      expect(find.text('Please wait a moment'), findsOneWidget);

      // Verify spinner and icon
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.local_gas_station_rounded), findsOneWidget);

      // Verify non-pop barrier
      expect(find.byType(PopScope), findsOneWidget);
    });
  });
}
