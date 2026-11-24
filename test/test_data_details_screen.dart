import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/update_controller.dart';
import 'package:usa_gas_price/model/data_info.dart';
import 'package:usa_gas_price/new_flow/data_details_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class MockUpdateController extends UpdateController {
  List<DataInfo> mockDataToReturn = [];
  bool simulateLoading = false;

  @override
  Future<void> getData(String endPoint) async {
    if (simulateLoading) {
      showDataLoading.value = true;
      getdata.clear();
      return;
    }
    showDataLoading.value = false;
    getdata.clear();
    getdata.addAll(mockDataToReturn);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockUpdateController mockController;

  setUp(() {
    Get.testMode = true;
    mockController = MockUpdateController();
    Get.put<UpdateController>(mockController);
  });

  tearDown(() {
    Get.reset();
  });

  group('DataDetailsScreen Tests', () {
    testWidgets('Renders loading state when showDataLoading is true',
        (WidgetTester tester) async {
      mockController.simulateLoading = true;

      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const DataDetailsScreen(
            title: "GDP Growth Rate By Country",
            endPoint: "mock_endpoint",
          ),
        ),
      );
      await tester.pump();

      expect(find.text("Loading GDP Growth Rate By Country..."), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Renders empty error state when no data and not loading',
        (WidgetTester tester) async {
      mockController.simulateLoading = false;
      mockController.mockDataToReturn = [];

      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const DataDetailsScreen(
            title: "GDP Growth Rate By Country",
            endPoint: "mock_endpoint",
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("No data available"), findsOneWidget);
      expect(find.text("Try Again"), findsOneWidget);
    });

    testWidgets(
        'Renders table with sticky country column, scroll affordances, and scroll icon',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      mockController.simulateLoading = false;
      mockController.mockDataToReturn = [
        DataInfo(
          one: "Country",
          two: "Last",
          three: "Previous",
          four: "Reference",
          five: "Unit",
        ),
        DataInfo(
          one: "Rwanda",
          two: "9",
          three: "-9",
          four: "Jun/26",
          five: "%",
        ),
        DataInfo(
          one: "Ireland",
          two: "5.5",
          three: "10.2",
          four: "Sep/26",
          five: "%",
        ),
        DataInfo(
          one: "United States",
          two: "3.4",
          three: "2.2",
          four: "Sep/26",
          five: "%",
        ),
      ];

      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const DataDetailsScreen(
            title: "GDP Growth Rate By Country",
            endPoint: "mock_endpoint",
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header and Countries rendered
      expect(find.text("GDP Growth Rate By Country"), findsOneWidget);
      expect(find.text("Country"), findsOneWidget);
      expect(find.text("Rwanda"), findsOneWidget);
      expect(find.text("Ireland"), findsOneWidget);
      expect(find.text("United States"), findsOneWidget);

      // Verify scroll hint bar & scroll icon are present
      expect(find.text("3 records"), findsOneWidget);
      expect(find.text("Swipe for more"), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);

      // Verify floating scroll cue button
      expect(find.text("More"), findsOneWidget);

      // Verify values
      expect(find.text("Last"), findsOneWidget);
      expect(find.text("Previous"), findsOneWidget);
      expect(find.text("Reference"), findsOneWidget);
      expect(find.text("9"), findsOneWidget);
      expect(find.text("-9"), findsOneWidget);
    });

    testWidgets('Search filters table rows by query',
        (WidgetTester tester) async {
      mockController.simulateLoading = false;
      mockController.mockDataToReturn = [
        DataInfo(
          one: "Country",
          two: "Last",
          three: "Previous",
          four: "Reference",
          five: "Unit",
        ),
        DataInfo(
          one: "Rwanda",
          two: "9",
          three: "-9",
          four: "Jun/26",
          five: "%",
        ),
        DataInfo(
          one: "Ireland",
          two: "5.5",
          three: "10.2",
          four: "Sep/26",
          five: "%",
        ),
        DataInfo(
          one: "United States",
          two: "3.4",
          three: "2.2",
          four: "Sep/26",
          five: "%",
        ),
      ];

      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const DataDetailsScreen(
            title: "GDP Growth Rate By Country",
            endPoint: "mock_endpoint",
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap search icon in AppBar
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();

      // Enter search query "United"
      await tester.enterText(find.byType(TextField), "United");
      await tester.pumpAndSettle();

      // United States should be found, Ireland and Rwanda should not be in filtered rows
      expect(find.text("United States"), findsOneWidget);
      expect(find.text("Rwanda"), findsNothing);
      expect(find.text("Ireland"), findsNothing);
      expect(find.text("1 of 3 results"), findsOneWidget);
    });
  });
}
