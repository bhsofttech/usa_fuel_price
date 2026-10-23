import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/pages/garage/garage_hub_screen.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_vehicle_modal.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/services/fuel_mileage_export_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('1. Fuel Economy & Full-Tank MPG Engine Tests', () {
    test('Calculates true MPG across consecutive full-tank fill-ups', () {
      final fillUps = [
        FuelFillUpModel(
          id: 'f1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 1, 10, 9, 0),
          odometer: 10000.0,
          gallons: 12.0,
          totalCost: 39.60,
          pricePerGallon: 3.30,
          isFullTank: true,
        ),
        FuelFillUpModel(
          id: 'f2',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 1, 20, 10, 0),
          odometer: 10350.0,
          gallons: 10.0,
          totalCost: 33.00,
          pricePerGallon: 3.30,
          isFullTank: true,
        ),
      ];

      final processed =
          FuelAndMileageCalculatorService.computeFillUpsWithMpg(fillUps);

      expect(processed.length, 2);
      // First fill-up establishes baseline odometer
      expect(processed[0].calculatedMpg, isNull);
      expect(processed[0].distanceSincePrevious, isNull);

      // Second fill-up: 350 miles / 10 gallons = 35.0 MPG
      expect(processed[1].distanceSincePrevious, 350.0);
      expect(processed[1].calculatedMpg, 35.0);
      expect(processed[1].costPerMile, closeTo(33.00 / 350.0, 0.001));
    });

    test('Accumulates partial fill-up gallons into next full tank MPG', () {
      final fillUps = [
        FuelFillUpModel(
          id: 'f1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 2, 1),
          odometer: 20000.0,
          gallons: 14.0,
          totalCost: 46.20,
          pricePerGallon: 3.30,
          isFullTank: true,
        ),
        // Partial fill-up (added 5 gallons)
        FuelFillUpModel(
          id: 'f2',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 2, 8),
          odometer: 20160.0,
          gallons: 5.0,
          totalCost: 16.50,
          pricePerGallon: 3.30,
          isFullTank: false,
        ),
        // Full tank fill-up (added 5 gallons)
        FuelFillUpModel(
          id: 'f3',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 2, 15),
          odometer: 20360.0,
          gallons: 5.0,
          totalCost: 16.50,
          pricePerGallon: 3.30,
          isFullTank: true,
        ),
      ];

      final processed =
          FuelAndMileageCalculatorService.computeFillUpsWithMpg(fillUps);

      expect(processed.length, 3);
      // Partial fill-up cannot calculate standalone MPG
      expect(processed[1].calculatedMpg, isNull);
      expect(processed[1].distanceSincePrevious, 160.0);

      // Full fill-up: total miles = 20360 - 20000 = 360 miles
      // Total gallons = 5 (partial) + 5 (current full) = 10 gallons
      // MPG = 360 / 10 = 36.0 MPG
      expect(processed[2].calculatedMpg, 36.0);
      expect(processed[2].distanceSincePrevious, 200.0);
    });

    test('Chronological ordering handles out-of-order odometer entries', () {
      final fillUps = [
        FuelFillUpModel(
          id: 'f2',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 3, 10),
          odometer: 30300.0,
          gallons: 10.0,
          totalCost: 35.00,
          pricePerGallon: 3.50,
          isFullTank: true,
        ),
        FuelFillUpModel(
          id: 'f1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 3, 1),
          odometer: 30000.0,
          gallons: 12.0,
          totalCost: 42.00,
          pricePerGallon: 3.50,
          isFullTank: true,
        ),
      ];

      final processed =
          FuelAndMileageCalculatorService.computeFillUpsWithMpg(fillUps);

      // Should be sorted by odometer ascending
      expect(processed[0].odometer, 30000.0);
      expect(processed[1].odometer, 30300.0);
      expect(processed[1].calculatedMpg, 30.0);
    });
  });

  group('2. EV Charging Efficiency Engine Tests', () {
    test('Calculates kWh/100mi and cost/mile between sessions', () {
      final logs = [
        EvChargingLogModel(
          id: 'c1',
          vehicleId: 'ev1',
          dateTime: DateTime(2026, 4, 1),
          odometer: 5000.0,
          kwhAdded: 45.0,
          totalCost: 11.25,
          pricePerKwh: 0.25,
          chargingType: EvChargingType.home,
        ),
        EvChargingLogModel(
          id: 'c2',
          vehicleId: 'ev1',
          dateTime: DateTime(2026, 4, 8),
          odometer: 5200.0,
          kwhAdded: 50.0,
          totalCost: 12.50,
          pricePerKwh: 0.25,
          chargingType: EvChargingType.home,
        ),
      ];

      final processed =
          FuelAndMileageCalculatorService.computeChargingLogsWithEfficiency(logs);

      expect(processed.length, 2);
      expect(processed[0].distanceSincePrevious, isNull);

      // Log 2: 200 miles delta, 50 kWh added -> (50 / 200) * 100 = 25.0 kWh/100mi
      expect(processed[1].distanceSincePrevious, 200.0);
      expect(processed[1].kwhPer100Miles, 25.0);
      expect(processed[1].costPerMile, closeTo(12.50 / 200.0, 0.0001));
    });

    test('EV Charging stats aggregates totals cleanly', () {
      final logs = [
        EvChargingLogModel(
          id: 'c1',
          vehicleId: 'ev1',
          dateTime: DateTime(2026, 4, 1),
          odometer: 5000.0,
          kwhAdded: 40.0,
          totalCost: 10.00,
          pricePerKwh: 0.25,
          chargingType: EvChargingType.home,
        ),
      ];

      final stats = FuelAndMileageCalculatorService.calculateEvStats(logs);
      expect(stats.totalSessions, 1);
      expect(stats.totalKwhAdded, 40.0);
      expect(stats.totalChargingCost, 10.00);
      expect(stats.averageCostPerKwh, 0.25);
    });
  });

  group('3. Business Mileage & IRS Deduction Tests', () {
    test('Calculates business miles and tax deduction with user-configured rate', () {
      final trip = BusinessTripModel(
        id: 't1',
        vehicleId: 'v1',
        dateTime: DateTime(2026, 5, 1, 14, 0),
        startOdometer: 15000.0,
        endOdometer: 15120.0,
        businessMiles: 120.0,
        purpose: BusinessTripPurpose.clientMeeting,
        category: MileageCategory.business,
        clientOrBusinessName: 'Apex Logistics',
        businessUsePercentage: 100.0,
        createdAt: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1),
      );

      final calculated = FuelAndMileageCalculatorService.calculateBusinessTrip(
        trip: trip,
        taxRatePerMile: 0.670, // User-configured rate
      );

      expect(calculated.businessMiles, 120.0);
      expect(calculated.userRatePerMile, 0.670);
      // 120 miles * 100% * 0.670 = $80.40
      expect(calculated.estimatedDeduction, closeTo(80.40, 0.01));
    });

    test('Deduction is null if tax rate is not configured by user', () {
      final trip = BusinessTripModel(
        id: 't2',
        vehicleId: 'v1',
        dateTime: DateTime(2026, 5, 2),
        startOdometer: 15120.0,
        endOdometer: 15170.0,
        businessMiles: 50.0,
        purpose: BusinessTripPurpose.siteVisit,
        category: MileageCategory.business,
        createdAt: DateTime(2026, 5, 2),
        updatedAt: DateTime(2026, 5, 2),
      );

      final calculated = FuelAndMileageCalculatorService.calculateBusinessTrip(
        trip: trip,
        taxRatePerMile: null, // No rate set
      );

      expect(calculated.businessMiles, 50.0);
      expect(calculated.estimatedDeduction, isNull);
    });

    test('Personal trip is not deductible regardless of tax rate', () {
      final trip = BusinessTripModel(
        id: 't3',
        vehicleId: 'v1',
        dateTime: DateTime(2026, 5, 3),
        startOdometer: 15200.0,
        endOdometer: 15230.0,
        businessMiles: 30.0,
        purpose: BusinessTripPurpose.other,
        category: MileageCategory.personal,
        createdAt: DateTime(2026, 5, 3),
        updatedAt: DateTime(2026, 5, 3),
      );

      final calculated = FuelAndMileageCalculatorService.calculateBusinessTrip(
        trip: trip,
        taxRatePerMile: 0.670,
      );

      expect(calculated.isDeductible, isFalse);
      expect(calculated.estimatedDeduction, isNull);
    });

    test('Odometer conflict detection detects overlapping intervals on same vehicle', () {
      final existingTrips = [
        BusinessTripModel(
          id: 't1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 6, 1),
          startOdometer: 10000.0,
          endOdometer: 10100.0,
          businessMiles: 100.0,
          purpose: BusinessTripPurpose.clientMeeting,
          createdAt: DateTime(2026, 6, 1),
          updatedAt: DateTime(2026, 6, 1),
        ),
      ];

      // Overlaps [10000, 10100]
      expect(
        FuelAndMileageCalculatorService.hasOdometerConflict(
          vehicleId: 'v1',
          startOdo: 10050.0,
          endOdo: 10150.0,
          existingTrips: existingTrips,
        ),
        isTrue,
      );

      // Adjacent non-overlapping [10100, 10200]
      expect(
        FuelAndMileageCalculatorService.hasOdometerConflict(
          vehicleId: 'v1',
          startOdo: 10100.0,
          endOdo: 10200.0,
          existingTrips: existingTrips,
        ),
        isFalse,
      );

      // Different vehicle 'v2' does not conflict
      expect(
        FuelAndMileageCalculatorService.hasOdometerConflict(
          vehicleId: 'v2',
          startOdo: 10050.0,
          endOdo: 10150.0,
          existingTrips: existingTrips,
        ),
        isFalse,
      );
    });
  });

  group('4. CSV & PDF Export Engine Tests', () {
    test('RFC-4180 CSV generator escapes commas, quotes, and newlines', () {
      final trips = [
        BusinessTripModel(
          id: 't1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 7, 4, 10, 0),
          startOdometer: 12000.0,
          endOdometer: 12045.5,
          businessMiles: 45.5,
          purpose: BusinessTripPurpose.clientMeeting,
          clientOrBusinessName: 'Smith & "Co", LLC',
          startLocation: 'Dallas, TX',
          destination: 'Plano, TX',
          notes: 'Quarterly review, client was happy',
          createdAt: DateTime(2026, 7, 4),
          updatedAt: DateTime(2026, 7, 4),
        ),
      ];

      final vehicle = VehicleProfile(
        id: 'v1',
        nickname: 'Commuter Sedan',
        category: VehicleCategory.sedan,
        fuelType: VehicleFuelTypeConfig.gasoline,
        currentOdometer: 12045.5,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 7, 4),
      );

      final csv = FuelMileageExportService.generateBusinessMileageCsv(
        trips: trips,
        vehicleMap: {'v1': vehicle},
        taxYear: 2026,
        rateConfig: TaxYearRateConfig(taxYear: 2026, ratePerMile: 0.670),
      );

      expect(csv, contains('Trip ID,Date & Time,Tax Year'));
      expect(csv, contains('"Smith & ""Co"", LLC"'));
      expect(csv, contains('"Dallas, TX"'));
      expect(csv, contains('45.5'));
    });

    test('PDF Document generator executes without exceptions', () async {
      final trips = [
        BusinessTripModel(
          id: 't1',
          vehicleId: 'v1',
          dateTime: DateTime(2026, 7, 10, 11, 0),
          startOdometer: 14000.0,
          endOdometer: 14060.0,
          businessMiles: 60.0,
          purpose: BusinessTripPurpose.businessDelivery,
          clientOrBusinessName: 'Downtown Logistics',
          createdAt: DateTime(2026, 7, 10),
          updatedAt: DateTime(2026, 7, 10),
        ),
      ];

      final vehicle = VehicleProfile(
        id: 'v1',
        nickname: 'Work Van',
        category: VehicleCategory.van,
        fuelType: VehicleFuelTypeConfig.gasoline,
        currentOdometer: 14060.0,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 7, 10),
      );

      final pdfDoc = await FuelMileageExportService.generateBusinessMileagePdf(
        trips: trips,
        vehicleMap: {'v1': vehicle},
        taxYear: 2026,
        rateConfig: TaxYearRateConfig(taxYear: 2026, ratePerMile: 0.670),
      );

      final bytes = await pdfDoc.save();
      expect(bytes.isNotEmpty, isTrue);
      // PDF header standard bytes '%PDF-'
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });

  group('5. GarageController Integration & Persistence Tests', () {
    test('Vehicle CRUD and active vehicle selection', () async {
      final controller = GarageController();
      await controller.loadAllData();

      // Zero initial vehicles
      expect(controller.vehicles, isEmpty);
      expect(controller.activeVehicleId.value, isNull);

      // Add vehicle
      final v1 = await controller.addVehicle(
        nickname: 'Work Truck',
        category: VehicleCategory.pickupTruck,
        fuelType: VehicleFuelTypeConfig.gasoline,
        currentOdometer: 45000.0,
      );

      expect(controller.vehicles.length, 1);
      expect(controller.activeVehicleId.value, v1.id);
      expect(controller.activeVehicle?.nickname, 'Work Truck');

      // Add second vehicle
      final v2 = await controller.addVehicle(
        nickname: 'Electric Commuter',
        category: VehicleCategory.electricVehicle,
        fuelType: VehicleFuelTypeConfig.electric,
        currentOdometer: 12000.0,
      );

      expect(controller.vehicles.length, 2);
      await controller.setActiveVehicle(v2.id);
      expect(controller.activeVehicle?.nickname, 'Electric Commuter');

      // Archive vehicle
      await controller.toggleArchiveVehicle(v2.id);
      expect(controller.vehicles.firstWhere((v) => v.id == v2.id).isArchived, isTrue);
      // Active vehicle should automatically fallback to non-archived v1
      expect(controller.activeVehicleId.value, v1.id);

      // Delete vehicle
      await controller.deleteVehicle(v1.id);
      expect(controller.vehicles.any((v) => v.id == v1.id), isFalse);
    });

    test('Tax rate persistence and recomputation on trips', () async {
      final controller = GarageController();
      await controller.loadAllData();

      final v = await controller.addVehicle(
        nickname: 'Fleet Car',
        category: VehicleCategory.sedan,
        fuelType: VehicleFuelTypeConfig.gasoline,
        currentOdometer: 10000.0,
      );

      // Record a trip before setting tax rate
      final trip = await controller.recordBusinessTrip(
        vehicleId: v.id,
        dateTime: DateTime(2026, 8, 1, 9, 0),
        startOdometer: 10000.0,
        endOdometer: 10100.0,
        purpose: BusinessTripPurpose.clientMeeting,
      );

      expect(trip.businessMiles, 100.0);
      expect(trip.estimatedDeduction, isNull);

      // Set user tax rate for 2026
      await controller.setTaxRateForYear(
        taxYear: 2026,
        ratePerMile: 0.670,
        sourceNote: 'IRS Standard Rate',
      );

      // Controller should have recomputed deduction
      final updatedTrip =
          controller.businessTrips.firstWhere((t) => t.id == trip.id);
      expect(updatedTrip.estimatedDeduction, closeTo(67.0, 0.01));
    });
  });

  group('6. UI Widget & Zero Dummy Data Verification Tests', () {
    testWidgets('GarageHubScreen renders cleanly with 0 dummy data',
        (tester) async {
      // Set empty mock preferences
      SharedPreferences.setMockInitialValues({});
      final controller = Get.put(GarageController());
      await controller.loadAllData();

      await tester.pumpWidget(
        const GetMaterialApp(
          home: GarageHubScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Screen Header
      expect(find.text('Garage & Mileage'), findsOneWidget);
      expect(find.text('No Active Vehicle'), findsOneWidget);

      // Verify All 5 Tabs exist
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('My Garage'), findsOneWidget);
      expect(find.text('Fuel Log'), findsOneWidget);
      expect(find.text('Mileage'), findsOneWidget);
      expect(find.text('Exports'), findsOneWidget);

      // Verify Dashboard Empty State
      expect(find.text('Garage Analytics Empty'), findsOneWidget);
      expect(find.text('Add First Vehicle'), findsOneWidget);

      // Switch to My Garage Tab
      await tester.tap(find.text('My Garage'));
      await tester.pumpAndSettle();

      expect(find.text('My Garage'), findsWidgets);
      expect(find.text('Your Garage is Empty'), findsOneWidget);

      // Switch to Fuel Log Tab
      await tester.tap(find.text('Fuel Log'));
      await tester.pumpAndSettle();

      expect(find.text('No Fill-Ups Recorded Yet'), findsOneWidget);

      // Switch to Mileage Tab
      await tester.tap(find.text('Mileage'));
      await tester.pumpAndSettle();

      expect(find.text('No Mileage Trips Logged'), findsOneWidget);
      expect(find.text('Log First Business Trip'), findsOneWidget);

      // Switch to Exports Tab
      await tester.tap(find.text('Exports'));
      await tester.pumpAndSettle();

      expect(find.text('IRS Business Mileage Tax Report'), findsOneWidget);
      expect(find.text('Fuel Economy & Fill-Up Log'), findsOneWidget);
    });

    testWidgets(
        'AddEditVehicleModal scrolls fully and reveals Custom Description even when keyboard is open',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final controller = Get.put(GarageController());
      await controller.loadAllData();

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetViewInsets();
      });

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(builder: (context) {
              return Center(
                child: ElevatedButton(
                  onPressed: () => AddEditVehicleModal.show(context),
                  child: const Text('Open Modal'),
                ),
              );
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      expect(find.text('Add Vehicle to Garage'), findsWidgets);

      // Simulate soft keyboard opening with 880 physical pixels
      tester.view.viewInsets = const FakeViewPadding(bottom: 880);
      await tester.pumpAndSettle();

      final scrollableFinder = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Custom Description (Optional)'),
        200,
        scrollable: scrollableFinder,
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom Description (Optional)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.widgetWithText(ElevatedButton, 'Add Vehicle to Garage'),
        200,
        scrollable: scrollableFinder,
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ElevatedButton, 'Add Vehicle to Garage'),
          findsOneWidget);
    });
  });
}
