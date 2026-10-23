import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/controller/gas_vs_ev_controller.dart';
import 'package:usa_gas_price/model/gas_vs_ev_models.dart';
import 'package:usa_gas_price/pages/tools/gas_vs_ev_screen.dart';
import 'package:usa_gas_price/services/gas_vs_ev_calculator_service.dart';

void main() {
  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  group('GasVsEvCalculatorService - Fuel & Energy Calculations', () {
    test('Calculates annual gasoline fuel cost accurately', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 15000,
        ownershipYears: 5,
      );
      const gas = GasVehicleInput(
        mpg: 30.0,
        gasPricePerGal: 3.50,
      );
      const ev = EvVehicleInput(
        kwhPer100Miles: 28.0,
        blendedKwhRate: 0.15,
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.isValid, isTrue);
      expect(result.evaluationMiles, 75000.0);
      // 75,000 mi / 30 mpg = 2,500 gallons
      expect(result.gasGallonsConsumed, 2500.0);
      // 2,500 gal * $3.50/gal = $8,750.00
      expect(result.gasFuelCost, 8750.0);
      // Annual fuel cost: 15,000 / 30 * 3.50 = $1,750.00
      expect(result.gasAnnualFuelCost, 1750.0);
      // Cost per mile: $3.50 / 30 = $0.116666...
      expect(result.gasFuelCostPerMile, closeTo(0.1167, 0.0001));
    });

    test('Calculates EV electricity consumption and blended cost accurately', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 15000,
        ownershipYears: 5,
      );
      const gas = GasVehicleInput(
        mpg: 30.0,
        gasPricePerGal: 3.50,
      );
      const ev = EvVehicleInput(
        kwhPer100Miles: 28.0,
        blendedKwhRate: 0.15,
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.isValid, isTrue);
      // 75,000 mi / 100 * 28 kWh = 21,000 kWh
      expect(result.evEnergyConsumedAtVehicleKwh, 21000.0);
      expect(result.evEnergyPurchasedKwh, 21000.0);
      // 21,000 kWh * $0.15 = $3,150.00
      expect(result.evChargingCost, 3150.0);
      // Annual charging: 15,000 / 100 * 28 * 0.15 = $630.00
      expect(result.evAnnualChargingCost, 630.0);
      // Cost per mile: 28 / 100 * 0.15 = $0.042/mi
      expect(result.evElectricityCostPerMile, closeTo(0.042, 0.0001));
      // Net Fuel Savings over 5 years: $8,750 - $3,150 = $5,600
      expect(result.netFuelSavings, 5600.0);
    });

    test('Applies charging losses correctly when specified', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 10000,
        ownershipYears: 1,
      );
      const gas = GasVehicleInput(mpg: 25.0, gasPricePerGal: 3.00);
      const ev = EvVehicleInput(
        kwhPer100Miles: 30.0,
        chargingLossPercent: 12.0, // 12% loss
        blendedKwhRate: 0.20,
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      // Consumed at vehicle: 10,000 / 100 * 30 = 3,000 kWh
      expect(result.evEnergyConsumedAtVehicleKwh, 3000.0);
      // Purchased from grid with 12% loss: 3,000 * 1.12 = 3,360 kWh
      expect(result.evEnergyPurchasedKwh, closeTo(3360.0, 0.001));
      // Cost: 3,360 * 0.20 = $672.00
      expect(result.evChargingCost, closeTo(672.0, 0.01));
    });

    test('Computes detailed charging mix rate accurately', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 10000,
        ownershipYears: 1,
      );
      const gas = GasVehicleInput(mpg: 25.0, gasPricePerGal: 3.50);
      const ev = EvVehicleInput(
        kwhPer100Miles: 30.0,
        chargingMixMode: ChargingMixMode.detailed,
        homeChargingPercent: 80.0,
        homeKwhRate: 0.14,
        publicAcChargingPercent: 10.0,
        publicAcKwhRate: 0.22,
        dcFastChargingPercent: 10.0,
        dcFastKwhRate: 0.45,
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      // Blended rate = (0.80 * 0.14) + (0.10 * 0.22) + (0.10 * 0.45) = 0.112 + 0.022 + 0.045 = 0.179 $/kWh
      expect(result.evEffectiveKwhRate, closeTo(0.179, 0.0001));
      // Purchased kWh: 10,000 / 100 * 30 = 3,000 kWh
      // Charging cost: 3,000 * 0.179 = $537.00
      expect(result.evChargingCost, closeTo(537.0, 0.01));
    });

    test('Calculates Single Trip mode with round-trip and extra miles', () {
      const distance = DistanceInput(
        mode: ComparisonMode.singleTrip,
        tripMiles: 250.0,
        isRoundTrip: true,
        tripCount: 2, // 2 round trips = 4 one-ways = 1,000 miles
        additionalMiles: 50.0, // + 50 = 1,050 miles total
      );
      const gas = GasVehicleInput(mpg: 35.0, gasPricePerGal: 3.85);
      const ev = EvVehicleInput(kwhPer100Miles: 25.0, blendedKwhRate: 0.35);

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.evaluationMiles, 1050.0);
      // Gas: 1,050 / 35 = 30 gallons. 30 * 3.85 = $115.50
      expect(result.gasGallonsConsumed, 30.0);
      expect(result.gasFuelCost, 115.50);
      // EV: 1,050 / 100 * 25 = 262.5 kWh. 262.5 * 0.35 = $91.875
      expect(result.evEnergyPurchasedKwh, 262.5);
      expect(result.evChargingCost, closeTo(91.875, 0.001));
      expect(result.netFuelSavings, closeTo(23.625, 0.001));
    });
  });

  group('GasVsEvCalculatorService - Validation & Missing Fields', () {
    test('Identifies missing fields when inputs are empty without crashing', () {
      const distance = DistanceInput(mode: ComparisonMode.annual);
      const gas = GasVehicleInput();
      const ev = EvVehicleInput();

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('Annual driving distance (miles/year)'));
      expect(result.missingFields, contains('Gasoline vehicle fuel economy (MPG)'));
      expect(result.missingFields, contains('Gasoline price per gallon (\$/gal)'));
      expect(result.missingFields, contains('EV energy consumption (kWh per 100 miles)'));
      expect(result.missingFields, contains('Blended electricity charging rate (\$/kWh)'));
      expect(result.gasFuelCost, 0.0);
      expect(result.evChargingCost, 0.0);
      expect(result.netFuelSavings, 0.0);
    });

    test('Fails validation if detailed charging mix does not sum to 100%', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 12000,
        ownershipYears: 3,
      );
      const gas = GasVehicleInput(mpg: 28.0, gasPricePerGal: 3.20);
      const ev = EvVehicleInput(
        kwhPer100Miles: 30.0,
        chargingMixMode: ChargingMixMode.detailed,
        homeChargingPercent: 70.0,
        homeKwhRate: 0.15,
        publicAcChargingPercent: 10.0,
        publicAcKwhRate: 0.25,
        // Only 80% total!
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.isValid, isFalse);
      expect(
        result.missingFields.any((f) => f.contains('Charging mix percentages must total 100%')),
        isTrue,
      );
    });
  });

  group('GasVsEvCalculatorService - TCO & Break-Even Analysis', () {
    test('Calculates TCO, loan financing amortization, and break-even recovery', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 15000,
        ownershipYears: 5,
      );
      const gas = GasVehicleInput(
        mpg: 28.0,
        gasPricePerGal: 3.50,
        annualMaintenance: 800.0,
        annualInsurance: 1400.0,
        annualRegistration: 200.0,
        purchasePrice: 30000.0,
        estimatedResaleValue: 12000.0,
      );
      const ev = EvVehicleInput(
        kwhPer100Miles: 28.0,
        blendedKwhRate: 0.15,
        homeChargerEquipmentCost: 500.0,
        homeChargerInstallationCost: 700.0,
        annualMaintenance: 300.0,
        annualInsurance: 1500.0,
        annualRegistration: 350.0,
        purchasePrice: 38000.0,
        incentivesRebates: 5000.0,
        estimatedResaleValue: 14000.0,
      );

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.isValid, isTrue);
      expect(result.hasOperatingExpenses, isTrue);
      expect(result.hasTcoData, isTrue);
      expect(result.isBreakEvenApplicable, isTrue);

      // Gas annual fuel = 15,000 / 28 * 3.50 = $1,875.00
      // Gas annual non-fuel = 800 + 1400 + 200 = $2,400.00
      // Total gas annual op cost = $4,275.00
      expect(result.gasAnnualOperatingCost, closeTo(4275.0, 0.01));

      // EV annual energy = 15,000 / 100 * 28 * 0.15 = $630.00
      // EV annual non-fuel = 300 + 1500 + 350 = $2,150.00
      // Plus amortized charger ($1,200 / 5 yrs = $240/yr) = $3,020.00
      expect(result.evAnnualOperatingCost, closeTo(3020.0, 0.01));

      // Annual operating savings (recurring): 4,275 - 2,780 = $1,495.00/yr
      expect(result.annualOperatingSavings, closeTo(1495.0, 0.01));

      // Upfront net premium:
      // EV upfront = (38,000 + 1,200 charger - 5,000 rebate) = $34,200
      // Gas upfront = $30,000
      // Upfront difference = $4,200
      expect(result.upfrontCostDifference, closeTo(4200.0, 0.01));

      // Break-even years = 4,200 / 1,495 = ~2.81 years
      expect(result.breakEvenYears, isNotNull);
      expect(result.breakEvenYears!, closeTo(2.81, 0.05));

      // Break-even miles = 2.81 * 15,000 = ~42,140 miles
      expect(result.breakEvenMiles, isNotNull);
      expect(result.breakEvenMiles!, closeTo(42140.0, 500.0));
      expect(result.breakEvenStatusMessage, contains('recovers its \$4,200 upfront premium in ~2.8 years'));
    });

    test('Generates 10-year cumulative projections for charting', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 12000,
        ownershipYears: 5,
      );
      const gas = GasVehicleInput(mpg: 25.0, gasPricePerGal: 3.50, purchasePrice: 25000);
      const ev = EvVehicleInput(kwhPer100Miles: 30.0, blendedKwhRate: 0.15, purchasePrice: 30000);

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
      );

      expect(result.gasCumulativeCostsByYear.length, 10);
      expect(result.evCumulativeCostsByYear.length, 10);
      // Cumulative costs must be strictly monotonically increasing
      for (int i = 1; i < 10; i++) {
        expect(result.gasCumulativeCostsByYear[i], greaterThan(result.gasCumulativeCostsByYear[i - 1]));
        expect(result.evCumulativeCostsByYear[i], greaterThan(result.evCumulativeCostsByYear[i - 1]));
      }
    });
  });

  group('GasVsEvCalculatorService - EPA Environmental Standards', () {
    test('Calculates tailpipe gasoline emissions with EPA 19.64 lbs/gal and net trees', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 10000,
        ownershipYears: 1,
      );
      const gas = GasVehicleInput(mpg: 20.0, gasPricePerGal: 3.00);
      const ev = EvVehicleInput(kwhPer100Miles: 30.0, blendedKwhRate: 0.15);
      const env = EnvironmentalInput(gridEmissionsFactorLbsPerKwh: 0.50);

      final result = GasVsEvCalculatorService.calculate(
        distance: distance,
        gas: gas,
        ev: ev,
        environmental: env,
      );

      // Gas gallons: 10,000 / 20 = 500 gallons
      // EPA combustion CO2: 500 * 19.64 = 9,820 lbs CO2
      expect(result.gasCo2Lbs, closeTo(9820.0, 0.01));

      // EV purchased kWh: 10,000 / 100 * 30 = 3,000 kWh
      // EV grid CO2: 3,000 * 0.50 = 1,500 lbs CO2
      expect(result.evCo2Lbs, closeTo(1500.0, 0.01));

      // Net CO2 saved: 9,820 - 1,500 = 8,320 lbs CO2
      expect(result.netCo2SavedLbs, closeTo(8320.0, 0.01));

      // Equivalent mature trees (48 lbs/tree/yr): 8,320 / 48 = ~173 trees
      expect(result.treesEquivalent, closeTo(173.33, 0.1));
    });
  });

  group('GasVsEvController - State, Sensitivity & Persistence', () {
    test('Starts completely empty with zero dummy data and empty controllers', () {
      final controller = Get.put(GasVsEvController());

      expect(controller.annualMilesController.text, isEmpty);
      expect(controller.ownershipYearsController.text, isEmpty);
      expect(controller.gasMpgController.text, isEmpty);
      expect(controller.gasPriceController.text, isEmpty);
      expect(controller.evKwhPer100Controller.text, isEmpty);
      expect(controller.evBlendedRateController.text, isEmpty);
      expect(controller.calculationResult.value.isValid, isFalse);
    });

    test('Live sensitivity analysis adjusts results without modifying base inputs', () {
      final controller = Get.put(GasVsEvController());

      // Enter valid base values
      controller.annualMilesController.text = '10000';
      controller.ownershipYearsController.text = '1';
      controller.gasMpgController.text = '25';
      controller.gasPriceController.text = '3.00';
      controller.evKwhPer100Controller.text = '30';
      controller.evBlendedRateController.text = '0.15';

      expect(controller.calculationResult.value.isValid, isTrue);
      final initialGasCost = controller.calculationResult.value.gasFuelCost;
      expect(initialGasCost, 1200.0); // 10,000 / 25 * 3.00 = $1,200

      // Apply gas price slider delta: +$1.00/gal
      controller.updateGasPriceDelta(1.00);
      expect(controller.gasPriceDelta.value, 1.00);
      // Base text controller remains '3.00' (not mutated)
      expect(controller.gasPriceController.text, '3.00');
      // Effective gas cost: 10,000 / 25 * 4.00 = $1,600
      expect(controller.calculationResult.value.gasFuelCost, 1600.0);

      // Reset sensitivity restores original calculation
      controller.resetSensitivity();
      expect(controller.gasPriceDelta.value, 0.0);
      expect(controller.calculationResult.value.gasFuelCost, 1200.0);
    });

    test('Saves, loads, duplicates, and deletes comparisons in SharedPreferences', () async {
      final controller = Get.put(GasVsEvController());

      controller.annualMilesController.text = '12000';
      controller.ownershipYearsController.text = '3';
      controller.gasNameController.text = 'Gas Sedan';
      controller.gasMpgController.text = '32';
      controller.gasPriceController.text = '3.60';
      controller.evNameController.text = 'Electric Car';
      controller.evKwhPer100Controller.text = '29';
      controller.evBlendedRateController.text = '0.14';

      final saved = await controller.saveCurrentComparison(name: 'Commuter Comparison');
      expect(saved, isTrue);
      expect(controller.savedComparisons.length, 1);
      expect(controller.savedComparisons.first.name, 'Commuter Comparison');

      // Clear all inputs
      controller.clearAllInputs();
      expect(controller.gasMpgController.text, isEmpty);
      expect(controller.evKwhPer100Controller.text, isEmpty);

      // Load saved comparison
      final savedItem = controller.savedComparisons.first;
      controller.loadComparison(savedItem);
      expect(controller.gasNameController.text, 'Gas Sedan');
      expect(controller.gasMpgController.text, '32.0');
      expect(controller.evNameController.text, 'Electric Car');
      expect(controller.evKwhPer100Controller.text, '29.0');
      expect(controller.calculationResult.value.isValid, isTrue);

      // Duplicate comparison
      await controller.duplicateComparison(savedItem);
      expect(controller.savedComparisons.length, 2);
      expect(controller.savedComparisons.first.name, 'Commuter Comparison (Copy)');

      // Delete original
      await controller.deleteComparison(savedItem.id);
      expect(controller.savedComparisons.length, 1);
      expect(controller.savedComparisons.first.name, 'Commuter Comparison (Copy)');
    });

    test('Exports structured report string for clipboard', () async {
      final controller = Get.put(GasVsEvController());
      controller.annualMilesController.text = '12000';
      controller.ownershipYearsController.text = '5';
      controller.gasMpgController.text = '30';
      controller.gasPriceController.text = '3.50';
      controller.evKwhPer100Controller.text = '28';
      controller.evBlendedRateController.text = '0.15';

      final report = await controller.exportReportToClipboard();
      expect(report, contains('USA GASOLINE VS. EV VEHICLE OWNERSHIP COST REPORT'));
      expect(report, contains('Efficiency: 30.0 MPG'));
      expect(report, contains('FINANCIAL SUMMARY'));
    });
  });

  group('GasVsEvComparisonScreen Widget Tests', () {
    testWidgets('Renders empty inputs and shows Ready to Calculate guidance initially', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: GasVsEvComparisonScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gas vs. EV Calculator'), findsOneWidget);
      expect(find.text('Annual Ownership'), findsOneWidget);
      expect(find.text('Single Trip'), findsOneWidget);

      // Guidance card must be present because inputs are empty
      expect(find.text('Ready to Calculate'), findsOneWidget);
      expect(find.text('Annual driving distance (miles/year)'), findsOneWidget);
    });

    testWidgets('Switches between Annual and Single Trip modes', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: GasVsEvComparisonScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Single Trip mode
      await tester.tap(find.text('Single Trip'));
      await tester.pumpAndSettle();

      expect(find.text('Trip Distance & Multiplier'), findsOneWidget);
      expect(find.text('Round Trip (2x distance)'), findsOneWidget);

      // Tap Annual Ownership mode
      await tester.tap(find.text('Annual Ownership'));
      await tester.pumpAndSettle();

      expect(find.text('Annual Driving & Ownership Scope'), findsOneWidget);
    });

    testWidgets('Entering required values dynamically calculates and reveals Results Hero', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: GasVsEvComparisonScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<GasVsEvController>();

      // Populate text inputs
      controller.annualMilesController.text = '15000';
      controller.ownershipYearsController.text = '5';
      controller.gasMpgController.text = '30';
      controller.gasPriceController.text = '3.50';
      controller.evKwhPer100Controller.text = '28';
      controller.evBlendedRateController.text = '0.15';

      await tester.pumpAndSettle();

      // Guidance card is gone; Hero and savings are displayed
      expect(find.text('Ready to Calculate'), findsNothing);
      expect(find.text('EV ENERGY SAVINGS'), findsOneWidget);
      expect(find.text('Energy Cost per Mile'), findsOneWidget);
      expect(find.text('Visual Comparison & 10-Year Trajectory'), findsOneWidget);
      expect(find.text('What-If Sensitivity Analysis'), findsOneWidget);
      expect(find.text('Environmental & Carbon Impact'), findsOneWidget);
    });

    testWidgets('Renders Multi-Fuel Comparison Slots and allows adding slots', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: GasVsEvComparisonScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<GasVsEvController>();
      expect(controller.comparisonSlots.length, 2);
      expect(find.text('Vehicle Comparison Slots'), findsOneWidget);
      expect(find.text('+ Add Vehicle to Compare'), findsOneWidget);

      // Drag main scroll view to reveal + Add Vehicle button
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -550));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Add Vehicle to Compare'));
      await tester.pumpAndSettle();

      expect(controller.comparisonSlots.length, 3);
      expect(find.text('3 Vehicles'), findsOneWidget);
    });
  });

  group('GasVsEvCalculatorService - Multi-Fuel Calculations', () {
    test('Compares two gasoline vehicles with different MPGs', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 12000,
        ownershipYears: 3,
      );

      final entries = [
        const VehicleComparisonEntry(
          id: 'v1',
          name: 'Older SUV',
          fuelType: FuelTypeCategory.gasoline,
          pricePerUnit: 3.60,
          efficiency: 20.0, // 20 MPG
        ),
        const VehicleComparisonEntry(
          id: 'v2',
          name: 'Efficient Sedan',
          fuelType: FuelTypeCategory.gasoline,
          pricePerUnit: 3.60,
          efficiency: 36.0, // 36 MPG
        ),
      ];

      final summary = GasVsEvCalculatorService.calculateMultiFuel(
        distance: distance,
        entries: entries,
      );

      expect(summary.isComparisonReady, isTrue);
      expect(summary.rankedResults.length, 2);
      // Evaluation miles: 12,000 * 3 = 36,000 miles
      expect(summary.distanceMiles, 36000.0);

      final winner = summary.lowestCostResult!;
      expect(winner.slotId, 'v2');
      expect(winner.name, 'Efficient Sedan');
      // 36,000 / 36 = 1,000 gal * $3.60 = $3,600.00
      expect(winner.fuelCost, 3600.0);
      expect(winner.costPerMile, 0.10);
      expect(winner.isLowestCost, isTrue);

      final runnerUp = summary.highestCostResult!;
      expect(runnerUp.slotId, 'v1');
      // 36,000 / 20 = 1,800 gal * $3.60 = $6,480.00
      expect(runnerUp.fuelCost, 6480.0);
      expect(runnerUp.differenceVsLowest, 2880.0);
      expect(summary.maxCostDifference, 2880.0);
    });

    test('Compares 4 fuel types (Gasoline, Diesel, Hybrid, Electric)', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 15000,
        ownershipYears: 1,
      );

      final entries = [
        const VehicleComparisonEntry(
          id: 'gas',
          name: 'Gas Car',
          fuelType: FuelTypeCategory.gasoline,
          pricePerUnit: 3.50,
          efficiency: 30.0,
        ),
        const VehicleComparisonEntry(
          id: 'diesel',
          name: 'Diesel Car',
          fuelType: FuelTypeCategory.diesel,
          pricePerUnit: 4.10,
          efficiency: 40.0,
        ),
        const VehicleComparisonEntry(
          id: 'hybrid',
          name: 'Hybrid Car',
          fuelType: FuelTypeCategory.hybrid,
          pricePerUnit: 3.50,
          efficiency: 52.0,
        ),
        const VehicleComparisonEntry(
          id: 'ev',
          name: 'Electric Car',
          fuelType: FuelTypeCategory.electric,
          pricePerUnit: 0.16,
          efficiency: 28.0,
        ),
      ];

      final summary = GasVsEvCalculatorService.calculateMultiFuel(
        distance: distance,
        entries: entries,
      );

      expect(summary.isComparisonReady, isTrue);
      expect(summary.rankedResults.length, 4);

      // Gas: 15,000 / 30 * 3.50 = $1,750.00
      // Diesel: 15,000 / 40 * 4.10 = $1,537.50
      // Hybrid: 15,000 / 52 * 3.50 = $1,009.615...
      // EV: 15,000 * 28 / 100 * 0.16 = $672.00
      expect(summary.rankedResults[0].slotId, 'ev');
      expect(summary.rankedResults[0].fuelCost, 672.0);
      expect(summary.rankedResults[1].slotId, 'hybrid');
      expect(summary.rankedResults[1].fuelCost, closeTo(1009.62, 0.01));
      expect(summary.rankedResults[2].slotId, 'diesel');
      expect(summary.rankedResults[2].fuelCost, closeTo(1537.50, 0.01));
      expect(summary.rankedResults[3].slotId, 'gas');
      expect(summary.rankedResults[3].fuelCost, 1750.0);
    });

    test('Calculates PHEV dual-fuel electric and gasoline operation', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: 10000,
        ownershipYears: 1,
      );

      final entries = [
        const VehicleComparisonEntry(
          id: 'phev_1',
          name: 'Plug-in Hybrid',
          fuelType: FuelTypeCategory.phev,
          pricePerUnit: 3.50, // gas $/gal
          efficiency: 40.0, // gas MPG
          secondaryPricePerUnit: 0.15, // elec $/kWh
          secondaryEfficiency: 30.0, // elec kWh/100mi
          electricDrivingSharePercent: 60.0, // 6,000 miles electric
          gasDrivingSharePercent: 40.0, // 4,000 miles gas
        ),
        const VehicleComparisonEntry(
          id: 'gas_1',
          name: 'Base Gas',
          fuelType: FuelTypeCategory.gasoline,
          pricePerUnit: 3.50,
          efficiency: 30.0,
        ),
      ];

      final summary = GasVsEvCalculatorService.calculateMultiFuel(
        distance: distance,
        entries: entries,
      );

      expect(summary.isComparisonReady, isTrue);
      final phevRes = summary.rankedResults.firstWhere((r) => r.slotId == 'phev_1');

      // Electric part: 6,000 miles * (30 / 100) = 1,800 kWh * $0.15 = $270.00
      // Gas part: 4,000 miles / 40 MPG = 100 gallons * $3.50 = $350.00
      // Total PHEV fuel cost = $270 + $350 = $620.00
      expect(phevRes.fuelCost, closeTo(620.0, 0.01));
      expect(phevRes.primaryUnitsConsumed, 100.0); // 100 gallons
      expect(phevRes.secondaryUnitsConsumed, 1800.0); // 1800 kWh
    });

    test('Computes LPG and CNG fuel costs accurately', () {
      const distance = DistanceInput(
        mode: ComparisonMode.singleTrip,
        tripMiles: 500,
      );

      final entries = [
        const VehicleComparisonEntry(
          id: 'cng_1',
          name: 'CNG Vehicle',
          fuelType: FuelTypeCategory.cng,
          pricePerUnit: 2.80, // $/GGE
          efficiency: 25.0, // MPGGE
        ),
        const VehicleComparisonEntry(
          id: 'lpg_1',
          name: 'LPG Vehicle',
          fuelType: FuelTypeCategory.lpg,
          pricePerUnit: 3.00, // $/gal
          efficiency: 20.0, // MPG
        ),
      ];

      final summary = GasVsEvCalculatorService.calculateMultiFuel(
        distance: distance,
        entries: entries,
      );

      expect(summary.isComparisonReady, isTrue);
      // CNG: 500 / 25 = 20 GGE * $2.80 = $56.00
      final cng = summary.rankedResults.firstWhere((r) => r.slotId == 'cng_1');
      expect(cng.fuelCost, 56.0);
      expect(cng.primaryUnitsLabel, 'GGE');

      // LPG: 500 / 20 = 25 gal * $3.00 = $75.00
      final lpg = summary.rankedResults.firstWhere((r) => r.slotId == 'lpg_1');
      expect(lpg.fuelCost, 75.0);
      expect(lpg.primaryUnitsLabel, 'gal');
    });

    test('Handles incomplete slots gracefully with validation details', () {
      const distance = DistanceInput(
        mode: ComparisonMode.annual,
        annualMiles: null, // missing distance!
      );

      final entries = [
        const VehicleComparisonEntry(
          id: 'v1',
          fuelType: FuelTypeCategory.gasoline,
          pricePerUnit: null, // missing price!
          efficiency: 25.0,
        ),
        const VehicleComparisonEntry(
          id: 'v2',
          fuelType: null, // missing fuel type!
        ),
      ];

      final summary = GasVsEvCalculatorService.calculateMultiFuel(
        distance: distance,
        entries: entries,
      );

      expect(summary.isComparisonReady, isFalse);
      expect(summary.rankedResults, isEmpty);
      expect(summary.missingFieldsBySlotId.containsKey('distance'), isTrue);
      expect(summary.missingFieldsBySlotId.containsKey('v1'), isTrue);
      expect(summary.missingFieldsBySlotId.containsKey('v2'), isTrue);
    });
  });

  group('GasVsEvController - Multi-Fuel Persistence & Management', () {
    test('Saves, loads, duplicates, and deletes Multi-Fuel Comparisons in SharedPreferences', () async {
      final controller = Get.put(GasVsEvController());
      await controller.loadSavedMultiFuelComparisons();

      controller.annualMilesController.text = '15000';
      controller.ownershipYearsController.text = '5';

      controller.comparisonSlots[0].fuelType.value = FuelTypeCategory.gasoline;
      controller.comparisonSlots[0].priceController.text = '3.50';
      controller.comparisonSlots[0].efficiencyController.text = '30';

      controller.comparisonSlots[1].fuelType.value = FuelTypeCategory.hybrid;
      controller.comparisonSlots[1].priceController.text = '3.50';
      controller.comparisonSlots[1].efficiencyController.text = '50';

      // Save
      final success = await controller.saveCurrentMultiFuelComparison(name: 'Gas vs Hybrid');
      expect(success, isTrue);
      expect(controller.savedMultiFuelComparisons.length, 1);
      expect(controller.savedMultiFuelComparisons.first.name, 'Gas vs Hybrid');

      final saved = controller.savedMultiFuelComparisons.first;

      // Duplicate
      await controller.duplicateMultiFuelComparison(saved);
      expect(controller.savedMultiFuelComparisons.length, 2);
      expect(controller.savedMultiFuelComparisons.first.name, 'Gas vs Hybrid (Copy)');

      // Delete
      await controller.deleteMultiFuelComparison(saved.id);
      expect(controller.savedMultiFuelComparisons.length, 1);

      // Load duplicated
      controller.clearAllInputs();
      expect(controller.annualMilesController.text, isEmpty);

      controller.loadMultiFuelComparison(controller.savedMultiFuelComparisons.first);
      expect(controller.annualMilesController.text, '15000.0');
      expect(controller.comparisonSlots[0].efficiencyController.text, '30.0');
      expect(controller.comparisonSlots[1].efficiencyController.text, '50.0');
    });

    test('Generates structured Multi-Fuel clipboard report', () async {
      final controller = Get.put(GasVsEvController());

      controller.annualMilesController.text = '10000';
      controller.ownershipYearsController.text = '3';

      controller.comparisonSlots[0].fuelType.value = FuelTypeCategory.gasoline;
      controller.comparisonSlots[0].priceController.text = '3.50';
      controller.comparisonSlots[0].efficiencyController.text = '25';

      controller.comparisonSlots[1].fuelType.value = FuelTypeCategory.electric;
      controller.comparisonSlots[1].priceController.text = '0.15';
      controller.comparisonSlots[1].efficiencyController.text = '28';

      controller.recalculate();
      expect(controller.multiFuelSummary.value.isComparisonReady, isTrue);

      final report = await controller.exportMultiFuelReportToClipboard();
      expect(report, contains('USA MULTI-FUEL VEHICLE COST COMPARISON REPORT'));
      expect(report, contains('COST RANKING (LOWEST TO HIGHEST)'));
      expect(report, contains('Electric'));
      expect(report, contains('Gasoline'));
    });
  });
}
