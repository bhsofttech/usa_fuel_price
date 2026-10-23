import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:usa_gas_price/controller/trip_controller.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/pages/tools/trip_analytics_screen.dart';
import 'package:usa_gas_price/pages/tools/trip_calculator_screen.dart';
import 'package:usa_gas_price/services/trip_analytics_service.dart';
import 'package:usa_gas_price/services/trip_date_formatter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz.initializeTimeZones();
  });

  final dallas = CityLocation(
    name: 'Dallas',
    displayName: 'Dallas, TX',
    state: 'Texas',
    stateCode: 'TX',
    lat: 32.7767,
    lon: -96.7970,
  );

  final austin = CityLocation(
    name: 'Austin',
    displayName: 'Austin, TX',
    state: 'Texas',
    stateCode: 'TX',
    lat: 30.2672,
    lon: -97.7431,
  );

  final houston = CityLocation(
    name: 'Houston',
    displayName: 'Houston, TX',
    state: 'Texas',
    stateCode: 'TX',
    lat: 29.7604,
    lon: -95.3698,
  );

  group('Requirement 1: Save Trip Date and Time Tests', () {
    test('Automatically assigns createdAt and updatedAt timestamps on creation', () {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final trip = TripModel(
        id: 'trip_100',
        title: 'Austin Commute',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 182.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.25,
        fuelEfficiency: 28.0,
      );
      final after = DateTime.now().add(const Duration(seconds: 1));

      expect(trip.createdAt.isAfter(before), isTrue);
      expect(trip.createdAt.isBefore(after), isTrue);
      expect(trip.updatedAt.isAfter(before), isTrue);
      expect(trip.updatedAt.isBefore(after), isTrue);
    });

    test('Preserves original createdAt timestamp when editing a trip', () {
      final initialCreatedDate = DateTime(2026, 1, 15, 9, 30);
      final initialUpdatedDate = DateTime(2026, 1, 15, 9, 30);

      final originalTrip = TripModel(
        id: 'trip_edit_test',
        title: 'Original Title',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 182.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.20,
        fuelEfficiency: 25.0,
        createdAt: initialCreatedDate,
        updatedAt: initialUpdatedDate,
      );

      final editedTrip = originalTrip.copyWith(
        title: 'Updated Title',
        fuelPrice: 3.45,
        updatedAt: DateTime(2026, 10, 21, 14, 0),
      );

      // Verify createdAt was strictly preserved
      expect(editedTrip.createdAt, equals(initialCreatedDate));
      expect(editedTrip.updatedAt, isNot(equals(initialUpdatedDate)));
      expect(editedTrip.title, 'Updated Title');
      expect(editedTrip.fuelPrice, 3.45);
    });

    test('Formats date and time to US format "Oct 21, 2026 · 12:45 PM"', () {
      final sampleDate = DateTime(2026, 10, 21, 12, 45);
      final formatted = TripDateFormatter.formatTripDateTime(sampleDate);
      expect(formatted, equals('Oct 21, 2026 · 12:45 PM'));

      final morningDate = DateTime(2026, 5, 4, 8, 5);
      expect(TripDateFormatter.formatTripDateTime(morningDate), equals('May 4, 2026 · 8:05 AM'));
    });

    test('Timezone conversion produces consistent US formatting', () {
      // 12:45 PM UTC converted to America/New_York (EDT UTC-4) -> 8:45 AM
      final utcDate = DateTime.utc(2026, 10, 21, 12, 45);
      final formattedNY = TripDateFormatter.formatTripDateTime(
        utcDate,
        timeZoneName: 'America/New_York',
      );
      expect(formattedNY, equals('Oct 21, 2026 · 8:45 AM'));
    });

    test('Trip serialization preserves timestamps and optional vehicle & actualExpense fields', () {
      final trip = TripModel(
        id: 'trip_ser',
        title: 'Business Trip',
        fromCity: dallas,
        toCity: houston,
        distanceMiles: 239.0,
        fuelType: VehicleFuelType.diesel,
        fuelPrice: 3.80,
        fuelEfficiency: 32.0,
        vehicleName: 'Work Truck',
        actualExpense: 35.50,
        tripDurationMinutes: 210,
        createdAt: DateTime(2026, 8, 10, 14, 20),
        updatedAt: DateTime(2026, 8, 10, 14, 20),
      );

      final jsonMap = trip.toJson();
      final restored = TripModel.fromJson(jsonMap);

      expect(restored.id, trip.id);
      expect(restored.title, trip.title);
      expect(restored.vehicleName, 'Work Truck');
      expect(restored.actualExpense, 35.50);
      expect(restored.hasActualExpense, isTrue);
      expect(restored.tripDurationMinutes, 210);
      expect(restored.formattedDuration, '3h 30m');
      expect(restored.createdAt, trip.createdAt);
      expect(restored.updatedAt, trip.updatedAt);
    });

    test('TripController sorts saved trips by createdAt descending by default', () async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final controller = Get.put(TripController());

      final trip1 = TripModel(
        id: 't1',
        title: 'Older Trip',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 182.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.0,
        fuelEfficiency: 25.0,
        createdAt: DateTime(2026, 1, 1),
      );

      final trip2 = TripModel(
        id: 't2',
        title: 'Newer Trip',
        fromCity: dallas,
        toCity: houston,
        distanceMiles: 239.0,
        fuelType: VehicleFuelType.diesel,
        fuelPrice: 3.5,
        fuelEfficiency: 30.0,
        createdAt: DateTime(2026, 6, 1),
      );

      final trip3 = TripModel(
        id: 't3',
        title: 'Newest Trip',
        fromCity: austin,
        toCity: houston,
        distanceMiles: 165.0,
        fuelType: VehicleFuelType.ev,
        fuelPrice: 0.15,
        fuelEfficiency: 28.0,
        createdAt: DateTime(2026, 10, 1),
      );

      await controller.saveTrip(trip1);
      await controller.saveTrip(trip2);
      await controller.saveTrip(trip3);

      expect(controller.savedTrips.length, 3);
      expect(controller.savedTrips[0].id, 't3'); // Newest first
      expect(controller.savedTrips[1].id, 't2');
      expect(controller.savedTrips[2].id, 't1'); // Oldest last
    });
  });

  group('Requirement 2: Trip Analytics Summary Card Metrics Tests', () {
    test('Calculates accurate dynamic totals from saved trips', () async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final controller = Get.put(TripController());

      // Trip 1: 200 mi, 25 mpg, $3.00/gal -> 8 gal * $3.00 = $24.00, toll = $5 -> $29.00
      final trip1 = TripModel(
        id: 'sum_1',
        title: 'Trip 1',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 200.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.00,
        fuelEfficiency: 25.0,
        tolls: 5.0,
      );

      // Trip 2: 100 mi, 20 mpg, $4.00/gal -> 5 gal * $4.00 = $20.00, toll = $0 -> $20.00
      // with actual expense logged: $22.50
      final trip2 = TripModel(
        id: 'sum_2',
        title: 'Trip 2',
        fromCity: austin,
        toCity: houston,
        distanceMiles: 100.0,
        fuelType: VehicleFuelType.diesel,
        fuelPrice: 4.00,
        fuelEfficiency: 20.0,
        actualExpense: 22.50,
      );

      await controller.saveTrip(trip1);
      await controller.saveTrip(trip2);

      expect(controller.totalTripsCount, 2);
      expect(controller.totalDistanceMiles, 300.0);
      expect(controller.totalEstimatedCost, 49.00); // 29.00 + 20.00
      expect(controller.totalActualExpense, 22.50);
      expect(controller.hasAnyActualExpenses, isTrue);
      expect(controller.averageCostPerTrip, 24.50); // 49 / 2
      expect(controller.averageDistancePerTrip, 150.0); // 300 / 2
    });

    test('US currency and distance formatting', () {
      expect(TripDateFormatter.formatCurrency(1250.5), equals('\$1,250.50'));
      expect(TripDateFormatter.formatCurrency(0.0), equals('\$0.00'));
      expect(TripDateFormatter.formatDistance(1250.0), equals('1,250 mi'));
      expect(TripDateFormatter.formatDistance(45.5), equals('45.5 mi'));
    });
  });

  group('Requirement 3 & 4: Analytics Engine & Calculations Tests', () {
    final tJan = TripModel(
      id: 'jan_1',
      title: 'January Trip',
      fromCity: dallas,
      toCity: austin,
      distanceMiles: 180.0,
      fuelType: VehicleFuelType.gasoline,
      fuelPrice: 3.00,
      fuelEfficiency: 25.0,
      vehicleName: 'Gas Sedan',
      createdAt: DateTime(2026, 1, 10, 10, 0),
    ); // Cost: (180 / 25) * 3 = 7.2 * 3 = $21.60

    final tFeb = TripModel(
      id: 'feb_1',
      title: 'February Trip',
      fromCity: dallas,
      toCity: austin,
      distanceMiles: 200.0,
      fuelType: VehicleFuelType.gasoline,
      fuelPrice: 3.50,
      fuelEfficiency: 25.0,
      vehicleName: 'Gas Sedan',
      createdAt: DateTime(2026, 2, 14, 11, 0),
    ); // Cost: (200 / 25) * 3.5 = 8 * 3.5 = $28.00

    final tMarEV = TripModel(
      id: 'mar_ev',
      title: 'March EV Trip',
      fromCity: dallas,
      toCity: houston,
      distanceMiles: 240.0,
      fuelType: VehicleFuelType.ev,
      fuelPrice: 0.15,
      fuelEfficiency: 30.0, // 30 kWh / 100 mi -> 2.4 * 30 = 72 kWh * 0.15 = $10.80
      vehicleName: 'Electric Sedan',
      actualExpense: 11.20,
      createdAt: DateTime(2026, 3, 20, 15, 0),
    ); // Cost: $10.80

    final trips = [tJan, tFeb, tMarEV];

    test('Generates complete report with correct aggregate metrics', () {
      final report = TripAnalyticsService.generateReport(allTrips: trips);

      expect(report.totalTrips, 3);
      expect(report.totalDistanceMiles, 620.0);
      expect(report.totalEstimatedCost, closeTo(60.40, 0.01));
      expect(report.totalActualExpense, 11.20);
      expect(report.tripsWithActualExpenseCount, 1);
      expect(report.longestTrip?.id, 'mar_ev');
      expect(report.shortestTrip?.id, 'jan_1');
      expect(report.mostExpensiveTrip?.id, 'feb_1');
      expect(report.leastExpensiveTrip?.id, 'mar_ev');
    });

    test('Date range filtering isolates matching trips', () {
      final customReport = TripAnalyticsService.generateReport(
        allTrips: trips,
        timeFilter: TripTimeFilter.custom,
        customStartDate: DateTime(2026, 1, 1),
        customEndDate: DateTime(2026, 1, 31, 23, 59),
      );

      expect(customReport.totalTrips, 1);
      expect(customReport.filteredTrips.first.id, 'jan_1');
    });

    test('Fuel type breakdown calculates separate fuel groups and native units', () {
      final report = TripAnalyticsService.generateReport(allTrips: trips);

      expect(report.fuelBreakdown.length, 2); // Gasoline and EV

      final gasGroup = report.fuelBreakdown.firstWhere((f) => f.fuelType == VehicleFuelType.gasoline);
      expect(gasGroup.tripCount, 2);
      expect(gasGroup.totalCost, closeTo(49.60, 0.01));
      expect(gasGroup.totalDistance, 380.0);
      expect(gasGroup.priceUnit, '\$ / gallon');
      expect(gasGroup.consumptionUnit, 'gallons');

      final evGroup = report.fuelBreakdown.firstWhere((f) => f.fuelType == VehicleFuelType.ev);
      expect(evGroup.tripCount, 1);
      expect(evGroup.totalCost, closeTo(10.80, 0.01));
      expect(evGroup.totalDistance, 240.0);
      expect(evGroup.priceUnit, '\$ / kWh');
      expect(evGroup.consumptionUnit, 'kWh');
    });

    test('Route and destination frequency correctly identifies frequent corridors', () {
      final report = TripAnalyticsService.generateReport(allTrips: trips);

      expect(report.popularRoutes.isNotEmpty, isTrue);
      // Dallas to Austin was traveled twice
      final topRoute = report.popularRoutes.first;
      expect(topRoute.tripCount, 2);
      expect(topRoute.routeKey, 'Dallas, TX ➔ Austin, TX');
      expect(topRoute.avgCostPerTrip, closeTo(24.80, 0.01)); // (21.60 + 28.00) / 2

      // Destination rankings
      expect(report.topDestinations.isNotEmpty, isTrue);
      expect(report.topDestinations.first.cityName, 'Austin');
      expect(report.topDestinations.first.tripCount, 2);
    });

    test('Vehicle breakdown groups metrics by vehicle name', () {
      final report = TripAnalyticsService.generateReport(allTrips: trips);

      expect(report.vehicleBreakdown.length, 2);
      final sedan = report.vehicleBreakdown.firstWhere((v) => v.vehicleName == 'Gas Sedan');
      expect(sedan.tripCount, 2);
      expect(sedan.totalDistance, 380.0);
      expect(sedan.totalCost, closeTo(49.60, 0.01));

      final ev = report.vehicleBreakdown.firstWhere((v) => v.vehicleName == 'Electric Sedan');
      expect(ev.tripCount, 1);
      expect(ev.totalDistance, 240.0);
    });

    test('Handles empty datasets safely without division by zero', () {
      final emptyReport = TripAnalyticsService.generateReport(allTrips: []);

      expect(emptyReport.isEmpty, isTrue);
      expect(emptyReport.totalTrips, 0);
      expect(emptyReport.totalEstimatedCost, 0.0);
      expect(emptyReport.totalDistanceMiles, 0.0);
      expect(emptyReport.avgCostPerTrip, 0.0);
      expect(emptyReport.avgCostPerMile, 0.0);
      expect(emptyReport.longestTrip, isNull);
      expect(emptyReport.monthlyTrend, isEmpty);
      expect(emptyReport.fuelBreakdown, isEmpty);
      expect(emptyReport.insights.isNotEmpty, isTrue);
    });

    test('Rule-based insights generate accurate, factual highlights', () {
      final report = TripAnalyticsService.generateReport(allTrips: trips);

      expect(report.insights.isNotEmpty, isTrue);
      // Check that at least one insight mentions the top route or primary energy
      final hasRouteOrFuelInsight = report.insights.any((i) =>
          i.type == 'route' || i.type == 'fuel' || i.type == 'spending' || i.type == 'efficiency');
      expect(hasRouteOrFuelInsight, isTrue);
    });
  });

  group('Widget Tests: Trip List Summary Card & Analytics Screen', () {
    testWidgets('RouteTripCalculatorScreen displays Summary Card and saved trip date', (tester) async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final controller = Get.put(TripController());

      final testTrip = TripModel(
        id: 'ui_test_1',
        title: 'DFW to Austin Quick Trip',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 182.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.20,
        fuelEfficiency: 26.0,
        vehicleName: 'Family Sedan',
        createdAt: DateTime(2026, 10, 21, 12, 45),
      );

      await controller.saveTrip(testTrip);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: RouteTripCalculatorScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify Trip Analytics Summary Card is visible above the list
      expect(find.text('TRIP EXPENSE & MILEAGE SUMMARY'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Total Cost'), findsOneWidget);
      expect(find.text('Total Trips'), findsOneWidget);
      expect(find.text('Total Distance'), findsOneWidget);

      // 2. Verify Trip Card renders creation date and time in US format
      expect(find.text('Oct 21, 2026 · 12:45 PM'), findsOneWidget);
      expect(find.text('Family Sedan'), findsOneWidget);
    });

    testWidgets('TripAnalyticsScreen renders charts, tabs, and insights', (tester) async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final tripController = Get.put(TripController());

      final t1 = TripModel(
        id: 'widget_t1',
        title: 'Austin Drive',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 200.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.50,
        fuelEfficiency: 25.0,
        createdAt: DateTime(2026, 9, 15, 10, 30),
      );

      final t2 = TripModel(
        id: 'widget_t2',
        title: 'Houston Drive',
        fromCity: dallas,
        toCity: houston,
        distanceMiles: 240.0,
        fuelType: VehicleFuelType.ev,
        fuelPrice: 0.15,
        fuelEfficiency: 30.0,
        createdAt: DateTime(2026, 10, 20, 14, 0),
      );

      await tripController.saveTrip(t1);
      await tripController.saveTrip(t2);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: TripAnalyticsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Title & Hero Card
      expect(find.text('Trip Analytics'), findsOneWidget);
      expect(find.text('FILTERED EXPENSE SUMMARY'), findsOneWidget);
      expect(find.text('2 Trips'), findsOneWidget);

      // Verify TabBar
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Fuel & Energy'), findsOneWidget);
      expect(find.text('Routes'), findsOneWidget);
      expect(find.text('Trip Log'), findsOneWidget);

      // Switch to Fuel & Energy tab
      await tester.tap(find.text('Fuel & Energy'));
      await tester.pumpAndSettle();
      expect(find.text('Expense Distribution by Fuel Type'), findsOneWidget);

      // Switch to Routes tab
      await tester.tap(find.text('Routes'));
      await tester.pumpAndSettle();
      expect(find.text('Frequently Traveled Routes'), findsOneWidget);

      // Switch to Trip Log tab
      await tester.tap(find.text('Trip Log'));
      await tester.pumpAndSettle();
      expect(find.text('Austin Drive'), findsOneWidget);
      expect(find.text('Houston Drive'), findsOneWidget);
    });
  });
}
