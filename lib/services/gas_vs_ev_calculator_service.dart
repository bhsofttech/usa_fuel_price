import 'dart:math';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/model/gas_vs_ev_models.dart';

/// Centralized calculation, validation, and analytics engine for Gas vs. EV Comparison.
/// Fully deterministic: NO dummy values, NO APIs, NO assumed averages.
class GasVsEvCalculatorService {
  /// EPA standard: combustion of 1 US gallon of E10 gasoline emits ~19.64 lbs CO2 (EPA 40 CFR Part 98)
  static const double epaGasolineLbsCo2PerGallon = 19.64;

  /// EPA standard: 1 mature tree absorbs ~48 lbs of CO2 per year
  static const double epaLbsCo2PerTreePerYear = 48.0;

  /// Multi-Fuel Calculation Method for 2 or more arbitrary fuel/vehicle configurations.
  /// Fully deterministic: NO dummy values, NO APIs, NO assumed averages.
  static MultiFuelComparisonSummary calculateMultiFuel({
    required DistanceInput distance,
    required List<VehicleComparisonEntry> entries,
    int ownershipYears = 5,
  }) {
    final Map<String, List<String>> missingFieldsBySlotId = {};
    final List<String> incompleteSlotNames = [];

    // 1. Distance validation
    final List<String> distanceMissing = [];
    if (distance.mode == ComparisonMode.annual) {
      if (distance.annualMiles == null || distance.annualMiles! <= 0) {
        distanceMissing.add('Annual driving distance (miles/year)');
      }
      if (distance.ownershipYears == null || distance.ownershipYears! <= 0) {
        distanceMissing.add('Ownership period (years)');
      }
    } else {
      if (distance.tripMiles == null || distance.tripMiles! <= 0) {
        distanceMissing.add('Trip distance (miles)');
      }
    }

    if (distanceMissing.isNotEmpty) {
      missingFieldsBySlotId['distance'] = distanceMissing;
    }

    // 2. Validate each vehicle slot
    final List<VehicleComparisonEntry> validEntries = [];
    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final slotLabel = entry.name.trim().isNotEmpty
          ? entry.name.trim()
          : (entry.fuelType?.displayName ?? 'Vehicle ${i + 1}');

      if (!entry.hasRequiredFuelInputs) {
        final missing = entry.missingRequiredFields;
        missingFieldsBySlotId[entry.id] = missing;
        incompleteSlotNames.add(slotLabel);
      } else {
        validEntries.add(entry);
      }
    }

    final double evaluationMiles = distance.effectiveTargetMiles;
    final int effectiveYears = distance.mode == ComparisonMode.annual
        ? (distance.ownershipYears ?? ownershipYears)
        : 1;
    final double annualMiles = distance.mode == ComparisonMode.annual
        ? (distance.annualMiles ?? evaluationMiles)
        : evaluationMiles;

    // Must have valid distance and at least 2 valid entries to form a comparison
    if (distanceMissing.isNotEmpty || validEntries.length < 2 || evaluationMiles <= 0) {
      return MultiFuelComparisonSummary(
        distanceMiles: evaluationMiles,
        mode: distance.mode,
        ownershipYears: effectiveYears,
        rankedResults: const [],
        isComparisonReady: false,
        incompleteSlotNames: incompleteSlotNames,
        missingFieldsBySlotId: missingFieldsBySlotId,
      );
    }

    // 3. Compute metrics for each valid entry
    final List<SingleFuelCalculationResult> rawResults = [];

    for (final entry in validEntries) {
      final type = entry.fuelType ?? FuelTypeCategory.gasoline;
      final slotName = entry.effectiveDisplayName;

      double fuelCost = 0.0;
      double costPerMile = 0.0;
      double? annualFuelCost;
      double primaryUnitsConsumed = 0.0;
      String primaryUnitsLabel = type.fuelUnit;
      double? secondaryUnitsConsumed;
      String? secondaryUnitsLabel;

      switch (type) {
        case FuelTypeCategory.gasoline:
        case FuelTypeCategory.diesel:
        case FuelTypeCategory.hybrid:
        case FuelTypeCategory.lpg:
        case FuelTypeCategory.cng:
          final eff = entry.efficiency!;
          final price = entry.pricePerUnit!;
          primaryUnitsConsumed = evaluationMiles / eff;
          fuelCost = primaryUnitsConsumed * price;
          costPerMile = evaluationMiles > 0 ? fuelCost / evaluationMiles : 0.0;
          annualFuelCost = (annualMiles / eff) * price;
          primaryUnitsLabel = type.fuelUnit;
          break;

        case FuelTypeCategory.electric:
          final effKwhPer100 = entry.efficiency!;
          final pricePerKwh = entry.pricePerUnit!;
          final lossFactor = (entry.chargingLossPercent != null && entry.chargingLossPercent! > 0)
              ? (1.0 + (entry.chargingLossPercent! / 100.0))
              : 1.0;
          final rawKwh = (evaluationMiles * effKwhPer100) / 100.0;
          primaryUnitsConsumed = rawKwh * lossFactor;
          fuelCost = primaryUnitsConsumed * pricePerKwh;
          costPerMile = evaluationMiles > 0 ? fuelCost / evaluationMiles : 0.0;
          final annualKwh = ((annualMiles * effKwhPer100) / 100.0) * lossFactor;
          annualFuelCost = annualKwh * pricePerKwh;
          primaryUnitsLabel = 'kWh';
          break;

        case FuelTypeCategory.phev:
          final elePct = (entry.electricDrivingSharePercent ?? 0.0) / 100.0;
          final gasPct = (entry.gasDrivingSharePercent ?? 0.0) / 100.0;
          final eleMiles = evaluationMiles * elePct;
          final gasMiles = evaluationMiles * gasPct;

          final lossFactor = (entry.chargingLossPercent != null && entry.chargingLossPercent! > 0)
              ? (1.0 + (entry.chargingLossPercent! / 100.0))
              : 1.0;

          final eleKwh = ((eleMiles * (entry.secondaryEfficiency ?? 0.0)) / 100.0) * lossFactor;
          final eleCost = eleKwh * (entry.secondaryPricePerUnit ?? 0.0);

          final gasGal = (entry.efficiency != null && entry.efficiency! > 0)
              ? gasMiles / entry.efficiency!
              : 0.0;
          final gasCost = gasGal * (entry.pricePerUnit ?? 0.0);

          fuelCost = eleCost + gasCost;
          costPerMile = evaluationMiles > 0 ? fuelCost / evaluationMiles : 0.0;

          final annualEleMiles = annualMiles * elePct;
          final annualGasMiles = annualMiles * gasPct;
          final annualEleKwh = ((annualEleMiles * (entry.secondaryEfficiency ?? 0.0)) / 100.0) * lossFactor;
          final annualGasGal = (entry.efficiency != null && entry.efficiency! > 0)
              ? annualGasMiles / entry.efficiency!
              : 0.0;
          annualFuelCost = (annualEleKwh * (entry.secondaryPricePerUnit ?? 0.0)) +
              (annualGasGal * (entry.pricePerUnit ?? 0.0));

          primaryUnitsConsumed = gasGal;
          primaryUnitsLabel = 'gal';
          secondaryUnitsConsumed = eleKwh;
          secondaryUnitsLabel = 'kWh';
          break;

        case FuelTypeCategory.other:
          final eff = entry.efficiency!;
          final price = entry.pricePerUnit!;
          if (entry.isCustomConsumptionInverted) {
            primaryUnitsConsumed = (evaluationMiles * eff) / 100.0;
            annualFuelCost = ((annualMiles * eff) / 100.0) * price;
          } else {
            primaryUnitsConsumed = evaluationMiles / eff;
            annualFuelCost = (annualMiles / eff) * price;
          }
          fuelCost = primaryUnitsConsumed * price;
          costPerMile = evaluationMiles > 0 ? fuelCost / evaluationMiles : 0.0;
          primaryUnitsLabel = entry.customFuelUnit?.trim().isNotEmpty == true
              ? entry.customFuelUnit!.trim()
              : 'units';
          break;
      }

      // Advanced Operating expenses
      final annualNonFuel = (entry.annualMaintenance ?? 0.0) +
          (entry.annualInsurance ?? 0.0) +
          (entry.annualRegistration ?? 0.0) +
          (entry.otherAnnualCosts ?? 0.0);
      final oneTimeCharger = entry.chargingEquipmentCost ?? 0.0;
      final hasOperating = entry.hasAdvancedExpenses;

      double? annualOperatingCost;
      double? totalOperatingCost;
      if (hasOperating) {
        annualOperatingCost = annualFuelCost +
            annualNonFuel +
            (effectiveYears > 0 ? oneTimeCharger / effectiveYears : 0.0);
        totalOperatingCost = fuelCost + (annualNonFuel * effectiveYears) + oneTimeCharger;
      }

      // Advanced TCO
      final hasTco = entry.hasTcoData;
      double? totalAcquisition;
      double? netTco;
      if (hasTco) {
        totalAcquisition = _calculateTotalVehicleAcquisitionCost(
          purchasePrice: entry.purchasePrice!,
          downPayment: entry.downPayment,
          aprPercent: entry.loanAprPercent,
          termMonths: entry.loanTermMonths,
          ownershipYears: effectiveYears,
        );
        final resale = entry.estimatedResaleValue ?? 0.0;
        final opForTco = totalOperatingCost ??
            (fuelCost + (annualNonFuel * effectiveYears) + oneTimeCharger);
        netTco = totalAcquisition + opForTco - resale;
      }

      // Emissions
      double? emissionsLbs;
      if (entry.verifiedEmissionsFactor != null && entry.verifiedEmissionsFactor! > 0) {
        emissionsLbs = primaryUnitsConsumed * entry.verifiedEmissionsFactor!;
      } else if (type == FuelTypeCategory.gasoline || type == FuelTypeCategory.hybrid) {
        emissionsLbs = primaryUnitsConsumed * epaGasolineLbsCo2PerGallon;
      } else if (type == FuelTypeCategory.diesel) {
        emissionsLbs = primaryUnitsConsumed * 22.44; // EPA standard diesel factor
      }

      rawResults.add(
        SingleFuelCalculationResult(
          slotId: entry.id,
          name: slotName,
          fuelType: type,
          distanceMiles: evaluationMiles,
          fuelCost: fuelCost,
          costPerMile: costPerMile,
          annualFuelCost: annualFuelCost,
          primaryUnitsConsumed: primaryUnitsConsumed,
          primaryUnitsLabel: primaryUnitsLabel,
          secondaryUnitsConsumed: secondaryUnitsConsumed,
          secondaryUnitsLabel: secondaryUnitsLabel,
          hasOperatingExpenses: hasOperating,
          annualOperatingCost: annualOperatingCost,
          totalOperatingCost: totalOperatingCost,
          hasTcoData: hasTco,
          totalPurchaseLoanCost: totalAcquisition,
          netTco: netTco,
          emissionsLbs: emissionsLbs,
        ),
      );
    }

    // 4. Rank results lowest fuelCost first
    rawResults.sort((a, b) => a.fuelCost.compareTo(b.fuelCost));
    final lowest = rawResults.first;
    final highest = rawResults.last;
    final maxCostDifference = highest.fuelCost - lowest.fuelCost;
    final maxAnnualSavings = (highest.annualFuelCost != null && lowest.annualFuelCost != null)
        ? (highest.annualFuelCost! - lowest.annualFuelCost!)
        : null;

    final List<SingleFuelCalculationResult> rankedResults = rawResults.map((r) {
      return r.copyWithComparison(
        differenceVsLowest: r.fuelCost - lowest.fuelCost,
        costPerMileDiffVsLowest: r.costPerMile - lowest.costPerMile,
        isLowestCost: r.slotId == lowest.slotId,
      );
    }).toList();

    return MultiFuelComparisonSummary(
      distanceMiles: evaluationMiles,
      mode: distance.mode,
      ownershipYears: effectiveYears,
      rankedResults: rankedResults,
      isComparisonReady: true,
      lowestCostResult: rankedResults.first,
      highestCostResult: rankedResults.last,
      maxCostDifference: maxCostDifference,
      maxAnnualSavings: maxAnnualSavings,
      incompleteSlotNames: incompleteSlotNames,
      missingFieldsBySlotId: missingFieldsBySlotId,
    );
  }

  /// Generates a comprehensive, transparent text summary of multi-fuel comparison for clipboard
  static String generateMultiFuelClipboardSummary({
    required DistanceInput distance,
    required MultiFuelComparisonSummary summary,
    required List<VehicleComparisonEntry> entries,
  }) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
    final distFormat = NumberFormat('#,##0', 'en_US');

    if (!summary.isComparisonReady) {
      return '''
=====================================================
USA MULTI-FUEL VEHICLE COST COMPARISON (INCOMPLETE)
=====================================================
The calculation requires valid distance and at least 2 vehicles with required fuel details:
${summary.missingFieldsBySlotId.entries.map((e) => '• ${e.key}: ${e.value.join(", ")}').join('\n')}
=====================================================
''';
    }

    final buffer = StringBuffer();
    buffer.writeln('=====================================================');
    buffer.writeln('USA MULTI-FUEL VEHICLE COST COMPARISON REPORT');
    buffer.writeln('=====================================================');
    buffer.writeln('📅 Comparison Mode: ${summary.mode.displayName}');
    if (summary.mode == ComparisonMode.annual) {
      buffer.writeln('🛣️ Annual Driving: ${distFormat.format(distance.annualMiles)} miles/year');
      buffer.writeln('⏳ Ownership Period: ${summary.ownershipYears} years (${distFormat.format(summary.distanceMiles)} total miles)');
    } else {
      buffer.writeln('🛣️ Trip Distance: ${distFormat.format(distance.tripMiles)} miles (${distance.isRoundTrip ? "Round Trip" : "One-Way"})');
      if (distance.additionalMiles != null && distance.additionalMiles! > 0) {
        buffer.writeln('➕ Additional Driving: ${distFormat.format(distance.additionalMiles)} miles');
      }
      buffer.writeln('📍 Total Evaluated Distance: ${distFormat.format(summary.distanceMiles)} miles');
    }
    buffer.writeln('-----------------------------------------------------');

    buffer.writeln('🏆 COST RANKING (LOWEST TO HIGHEST):');
    for (int i = 0; i < summary.rankedResults.length; i++) {
      final res = summary.rankedResults[i];
      final prefix = i == 0 ? '🥇 #1 (Lowest Cost)' : '#${i + 1}';
      buffer.writeln('$prefix ${res.name} (${res.fuelType.displayName}):');
      buffer.writeln('   • Total Fuel Cost: ${currency.format(res.fuelCost)}');
      buffer.writeln('   • Cost per Mile: ${currency.format(res.costPerMile)}/mi');
      if (res.annualFuelCost != null) {
        buffer.writeln('   • Annual Fuel Cost: ${currency.format(res.annualFuelCost)}/yr');
      }
      buffer.writeln('   • Energy Consumed: ${res.primaryUnitsConsumed.toStringAsFixed(1)} ${res.primaryUnitsLabel}');
      if (res.secondaryUnitsConsumed != null && res.secondaryUnitsConsumed! > 0) {
        buffer.writeln('     + ${res.secondaryUnitsConsumed!.toStringAsFixed(1)} ${res.secondaryUnitsLabel!}');
      }
      if (i > 0) {
        buffer.writeln('   • Cost Difference vs #1: +${currency.format(res.differenceVsLowest)}');
      }
      if (res.hasOperatingExpenses) {
        buffer.writeln('   • Total Operating Cost: ${currency.format(res.totalOperatingCost)}');
      }
      if (res.hasTcoData) {
        buffer.writeln('   • Net TCO: ${currency.format(res.netTco)}');
      }
      if (res.emissionsLbs != null) {
        buffer.writeln('   • Tailpipe/Combustion Emissions: ${res.emissionsLbs!.toStringAsFixed(1)} lbs CO₂');
      }
      buffer.writeln('');
    }

    if (summary.lowestCostResult != null && summary.highestCostResult != null) {
      buffer.writeln('-----------------------------------------------------');
      buffer.writeln('💡 SUMMARY SAVINGS:');
      buffer.writeln('Choosing ${summary.lowestCostResult!.name} over ${summary.highestCostResult!.name} saves ${currency.format(summary.maxCostDifference)} over ${distFormat.format(summary.distanceMiles)} miles.');
      if (summary.maxAnnualSavings != null) {
        buffer.writeln('Annual fuel savings: up to ${currency.format(summary.maxAnnualSavings)}/year.');
      }
    }

    buffer.writeln('=====================================================');
    buffer.writeln('Transparent calculations derived strictly from user-entered inputs.');

    return buffer.toString();
  }

  /// Main calculation method for legacy 2-vehicle comparisons (Gas vs EV).
  static ComparisonCalculationResult calculate({
    required DistanceInput distance,
    required GasVehicleInput gas,
    required EvVehicleInput ev,
    EnvironmentalInput environmental = const EnvironmentalInput(),
  }) {
    // 1. Validation and Missing Fields Identification
    final List<String> missingFields = [];

    // Check Distance Inputs
    if (distance.mode == ComparisonMode.annual) {
      if (distance.annualMiles == null || distance.annualMiles! <= 0) {
        missingFields.add('Annual driving distance (miles/year)');
      }
      if (distance.ownershipYears == null || distance.ownershipYears! <= 0) {
        missingFields.add('Ownership period (years)');
      }
    } else {
      if (distance.tripMiles == null || distance.tripMiles! <= 0) {
        missingFields.add('Trip distance (miles)');
      }
    }

    // Check Gasoline Vehicle Inputs
    if (gas.mpg == null || gas.mpg! <= 0) {
      missingFields.add('Gasoline vehicle fuel economy (MPG)');
    }
    if (gas.gasPricePerGal == null || gas.gasPricePerGal! <= 0) {
      missingFields.add('Gasoline price per gallon (\$/gal)');
    }

    // Check Electric Vehicle Inputs
    if (ev.kwhPer100Miles == null || ev.kwhPer100Miles! <= 0) {
      missingFields.add('EV energy consumption (kWh per 100 miles)');
    }

    // Check Charging Rates based on mode
    if (ev.chargingMixMode == ChargingMixMode.blended) {
      if (ev.blendedKwhRate == null || ev.blendedKwhRate! <= 0) {
        missingFields.add('Blended electricity charging rate (\$/kWh)');
      }
    } else {
      // Detailed Charging Mix Mode
      final hPct = ev.homeChargingPercent ?? 0.0;
      final acPct = ev.publicAcChargingPercent ?? 0.0;
      final dcPct = ev.dcFastChargingPercent ?? 0.0;
      final totalPct = hPct + acPct + dcPct;

      if ((totalPct - 100.0).abs() > 0.5) {
        missingFields.add('Charging mix percentages must total 100% (currently ${totalPct.toStringAsFixed(1)}%)');
      }

      if (hPct > 0 && (ev.homeKwhRate == null || ev.homeKwhRate! <= 0)) {
        missingFields.add('Home charging electricity rate (\$/kWh)');
      }
      if (acPct > 0 && (ev.publicAcKwhRate == null || ev.publicAcKwhRate! <= 0)) {
        missingFields.add('Public AC charging rate (\$/kWh)');
      }
      if (dcPct > 0 && (ev.dcFastKwhRate == null || ev.dcFastKwhRate! <= 0)) {
        missingFields.add('DC Fast charging rate (\$/kWh)');
      }
      if (totalPct == 0) {
        missingFields.add('Configure charging percentages (Home, Public AC, DC Fast)');
      }
    }

    // If required core calculation fields are missing, return incomplete result
    if (missingFields.isNotEmpty) {
      return ComparisonCalculationResult.incomplete(
        missingFields: missingFields,
        mode: distance.mode,
      );
    }

    // 2. Core Distance & Horizon
    final evaluationMiles = distance.effectiveTargetMiles;
    final ownershipYears = distance.mode == ComparisonMode.annual
        ? (distance.ownershipYears ?? 5)
        : 1;
    final annualMiles = distance.mode == ComparisonMode.annual
        ? (distance.annualMiles ?? evaluationMiles)
        : evaluationMiles;

    // 3. Gasoline Calculations
    final gasGallonsConsumed = evaluationMiles / gas.mpg!;
    final gasFuelCost = gasGallonsConsumed * gas.gasPricePerGal!;
    final gasFuelCostPerMile = gas.gasPricePerGal! / gas.mpg!;
    final gasFuelCostPer100Miles = gasFuelCostPerMile * 100.0;
    final gasAnnualGallons = annualMiles / gas.mpg!;
    final gasAnnualFuelCost = gasAnnualGallons * gas.gasPricePerGal!;

    // 4. Electric Vehicle Calculations
    double evEffectiveKwhRate;
    if (ev.chargingMixMode == ChargingMixMode.blended) {
      evEffectiveKwhRate = ev.blendedKwhRate!;
    } else {
      final hPct = (ev.homeChargingPercent ?? 0.0) / 100.0;
      final acPct = (ev.publicAcChargingPercent ?? 0.0) / 100.0;
      final dcPct = (ev.dcFastChargingPercent ?? 0.0) / 100.0;

      evEffectiveKwhRate = (hPct * (ev.homeKwhRate ?? 0.0)) +
          (acPct * (ev.publicAcKwhRate ?? 0.0)) +
          (dcPct * (ev.dcFastKwhRate ?? 0.0));
    }

    final evEnergyConsumedAtVehicleKwh = (evaluationMiles * ev.kwhPer100Miles!) / 100.0;
    final chargingLossFactor = (ev.chargingLossPercent != null && ev.chargingLossPercent! > 0)
        ? 1.0 + (ev.chargingLossPercent! / 100.0)
        : 1.0;
    final evEnergyPurchasedKwh = evEnergyConsumedAtVehicleKwh * chargingLossFactor;
    final evChargingCost = evEnergyPurchasedKwh * evEffectiveKwhRate;
    final evElectricityCostPerMile = evaluationMiles > 0 ? evChargingCost / evaluationMiles : 0.0;
    final evElectricityCostPer100Miles = evElectricityCostPerMile * 100.0;

    final evAnnualEnergyPurchasedKwh =
        ((annualMiles * ev.kwhPer100Miles!) / 100.0) * chargingLossFactor;
    final evAnnualChargingCost = evAnnualEnergyPurchasedKwh * evEffectiveKwhRate;

    // Net Fuel Savings
    final netFuelSavings = gasFuelCost - evChargingCost;
    final netFuelSavingsPerMile = gasFuelCostPerMile - evElectricityCostPerMile;
    final fuelCostPercentDifference = gasFuelCost > 0
        ? ((gasFuelCost - evChargingCost) / gasFuelCost) * 100.0
        : null;

    // 5. Operating Costs (Recurring maintenance, insurance, registration, inspection)
    final gasAnnualMaintenance = gas.annualMaintenance ?? 0.0;
    final gasAnnualInsurance = gas.annualInsurance ?? 0.0;
    final gasAnnualRegistration = gas.annualRegistration ?? 0.0;
    final gasAnnualInspection = gas.annualInspection ?? 0.0;
    final gasOtherAnnualCosts = gas.otherAnnualCosts ?? 0.0;

    final gasNonFuelAnnualExpenses = gasAnnualMaintenance +
        gasAnnualInsurance +
        gasAnnualRegistration +
        gasAnnualInspection +
        gasOtherAnnualCosts;

    final gasAnnualOperatingCost = gasAnnualFuelCost + gasNonFuelAnnualExpenses;
    final gasTotalOperatingCost = distance.mode == ComparisonMode.annual
        ? (gasFuelCost + (gasNonFuelAnnualExpenses * ownershipYears))
        : gasFuelCost;

    final evAnnualMaintenance = ev.annualMaintenance ?? 0.0;
    final evAnnualInsurance = ev.annualInsurance ?? 0.0;
    final evAnnualRegistration = ev.annualRegistration ?? 0.0;
    final evAnnualInspection = ev.annualInspection ?? 0.0;
    final evOtherAnnualCosts = ev.otherAnnualCosts ?? 0.0;

    final evOneTimeChargerCost = (ev.homeChargerEquipmentCost ?? 0.0) +
        (ev.homeChargerInstallationCost ?? 0.0);

    final evNonFuelAnnualExpenses = evAnnualMaintenance +
        evAnnualInsurance +
        evAnnualRegistration +
        evAnnualInspection +
        evOtherAnnualCosts;

    final evAnnualAmortizedCharger = (ev.amortizeCharger && ownershipYears > 0)
        ? (evOneTimeChargerCost / ownershipYears)
        : 0.0;

    final evAnnualOperatingCost =
        evAnnualChargingCost + evNonFuelAnnualExpenses + evAnnualAmortizedCharger;

    final evTotalOperatingCost = distance.mode == ComparisonMode.annual
        ? (evChargingCost + (evNonFuelAnnualExpenses * ownershipYears) + evOneTimeChargerCost)
        : evChargingCost;

    final netOperatingSavings = gasTotalOperatingCost - evTotalOperatingCost;

    final hasOperatingExpenses = gasNonFuelAnnualExpenses > 0 ||
        evNonFuelAnnualExpenses > 0 ||
        evOneTimeChargerCost > 0;

    // 6. Total Cost of Ownership (TCO) & Purchase / Financing
    final hasTcoData = gas.hasPurchasePrice && ev.hasPurchasePrice;

    double gasTotalPurchaseLoanCost = 0.0;
    double gasResaleValue = 0.0;
    double gasNetTco = 0.0;

    double evTotalPurchaseLoanCost = 0.0;
    double evIncentives = 0.0;
    double evResaleValue = 0.0;
    double evNetTco = 0.0;
    double netTcoSavings = 0.0;

    if (hasTcoData) {
      gasTotalPurchaseLoanCost = _calculateTotalVehicleAcquisitionCost(
        purchasePrice: gas.purchasePrice!,
        downPayment: gas.downPayment,
        aprPercent: gas.loanAprPercent,
        termMonths: gas.loanTermMonths,
        ownershipYears: ownershipYears,
      );
      gasResaleValue = gas.estimatedResaleValue ?? 0.0;
      gasNetTco = gasTotalPurchaseLoanCost + gasTotalOperatingCost - gasResaleValue;

      evIncentives = ev.incentivesRebates ?? 0.0;
      final evEffectivePurchasePrice = max(0.0, ev.purchasePrice! - evIncentives);

      evTotalPurchaseLoanCost = _calculateTotalVehicleAcquisitionCost(
        purchasePrice: evEffectivePurchasePrice,
        downPayment: ev.downPayment,
        aprPercent: ev.loanAprPercent,
        termMonths: ev.loanTermMonths,
        ownershipYears: ownershipYears,
      );
      evResaleValue = ev.estimatedResaleValue ?? 0.0;
      evNetTco = evTotalPurchaseLoanCost + evTotalOperatingCost - evResaleValue;

      netTcoSavings = gasNetTco - evNetTco;
    }

    // 7. Break-Even Analysis
    bool isBreakEvenApplicable = false;
    double upfrontCostDifference = 0.0;
    double annualOperatingSavings = 0.0;
    double? breakEvenYears;
    double? breakEvenMiles;
    String? breakEvenStatusMessage;

    if (hasTcoData && distance.mode == ComparisonMode.annual) {
      isBreakEvenApplicable = true;
      final evInitialCost = (ev.purchasePrice! - (ev.incentivesRebates ?? 0.0)) + evOneTimeChargerCost;
      final gasInitialCost = gas.purchasePrice!;
      upfrontCostDifference = evInitialCost - gasInitialCost;

      // Recurring annual operating savings (excluding one-time charger already counted in upfront cost)
      final evRecurringAnnualOperatingCost = evAnnualChargingCost + evNonFuelAnnualExpenses;
      annualOperatingSavings = gasAnnualOperatingCost - evRecurringAnnualOperatingCost;

      if (upfrontCostDifference <= 0) {
        breakEvenStatusMessage =
            'The EV has equal or lower initial purchase costs than the gasoline vehicle. Any operating savings provide immediate financial benefit.';
        breakEvenYears = 0.0;
        breakEvenMiles = 0.0;
      } else if (annualOperatingSavings > 0) {
        breakEvenYears = upfrontCostDifference / annualOperatingSavings;
        final operatingSavingsPerMile = (gasFuelCostPerMile - evElectricityCostPerMile) +
            (annualMiles > 0
                ? ((gasNonFuelAnnualExpenses - evNonFuelAnnualExpenses) / annualMiles)
                : 0.0);

        if (operatingSavingsPerMile > 0) {
          breakEvenMiles = upfrontCostDifference / operatingSavingsPerMile;
        }

        final yrsStr = breakEvenYears.toStringAsFixed(1);
        final upfrontStr = NumberFormat.simpleCurrency(decimalDigits: 0).format(upfrontCostDifference);
        final milesStr = breakEvenMiles != null
            ? '${NumberFormat('#,##0').format(breakEvenMiles.round())} miles'
            : '';
        breakEvenStatusMessage = milesStr.isNotEmpty
            ? 'The EV recovers its $upfrontStr upfront premium in ~$yrsStr years ($milesStr).'
            : 'The EV recovers its $upfrontStr upfront premium in ~$yrsStr years.';
      } else {
        breakEvenStatusMessage =
            'Under your entered rates, the EV does not yield lower annual operating costs than the gasoline vehicle. The initial price premium cannot be recovered.';
      }
    }

    // 8. 10-Year Cumulative Projections for charts
    final List<double> gasCumulative = [];
    final List<double> evCumulative = [];

    for (int y = 1; y <= 10; y++) {
      final gasCumulativeVal = (hasTcoData ? gasTotalPurchaseLoanCost : 0.0) +
          (gasAnnualOperatingCost * y) -
          (hasTcoData && y >= ownershipYears ? gasResaleValue : 0.0);

      final evCumulativeVal = (hasTcoData ? evTotalPurchaseLoanCost : 0.0) +
          (evAnnualOperatingCost * y) -
          (hasTcoData && y >= ownershipYears ? evResaleValue : 0.0);

      gasCumulative.add(max(0.0, gasCumulativeVal));
      evCumulative.add(max(0.0, evCumulativeVal));
    }

    // 9. Environmental Impact Analysis
    final gasCo2Lbs = gasGallonsConsumed * epaGasolineLbsCo2PerGallon;
    double? evCo2Lbs;
    double? netCo2SavedLbs;
    double? treesEquivalent;
    bool hasEnvironmentalData = false;

    if (environmental.gridEmissionsFactorLbsPerKwh != null &&
        environmental.gridEmissionsFactorLbsPerKwh! >= 0) {
      hasEnvironmentalData = true;
      evCo2Lbs = evEnergyPurchasedKwh * environmental.gridEmissionsFactorLbsPerKwh!;
      netCo2SavedLbs = max(0.0, gasCo2Lbs - evCo2Lbs);
      treesEquivalent = netCo2SavedLbs / epaLbsCo2PerTreePerYear;
    }

    return ComparisonCalculationResult(
      isValid: true,
      missingFields: const [],
      mode: distance.mode,
      evaluationMiles: evaluationMiles,
      ownershipYears: ownershipYears,
      gasGallonsConsumed: gasGallonsConsumed,
      gasFuelCost: gasFuelCost,
      gasFuelCostPerMile: gasFuelCostPerMile,
      gasFuelCostPer100Miles: gasFuelCostPer100Miles,
      gasAnnualFuelCost: gasAnnualFuelCost,
      evEffectiveKwhRate: evEffectiveKwhRate,
      evEnergyConsumedAtVehicleKwh: evEnergyConsumedAtVehicleKwh,
      evEnergyPurchasedKwh: evEnergyPurchasedKwh,
      evChargingCost: evChargingCost,
      evElectricityCostPerMile: evElectricityCostPerMile,
      evElectricityCostPer100Miles: evElectricityCostPer100Miles,
      evAnnualChargingCost: evAnnualChargingCost,
      netFuelSavings: netFuelSavings,
      netFuelSavingsPerMile: netFuelSavingsPerMile,
      fuelCostPercentDifference: fuelCostPercentDifference,
      hasOperatingExpenses: hasOperatingExpenses,
      gasAnnualOperatingCost: gasAnnualOperatingCost,
      gasTotalOperatingCost: gasTotalOperatingCost,
      evAnnualOperatingCost: evAnnualOperatingCost,
      evOneTimeChargerCost: evOneTimeChargerCost,
      evTotalOperatingCost: evTotalOperatingCost,
      netOperatingSavings: netOperatingSavings,
      hasTcoData: hasTcoData,
      gasTotalPurchaseLoanCost: gasTotalPurchaseLoanCost,
      gasResaleValue: gasResaleValue,
      gasNetTco: gasNetTco,
      evTotalPurchaseLoanCost: evTotalPurchaseLoanCost,
      evIncentives: evIncentives,
      evResaleValue: evResaleValue,
      evNetTco: evNetTco,
      netTcoSavings: netTcoSavings,
      isBreakEvenApplicable: isBreakEvenApplicable,
      upfrontCostDifference: upfrontCostDifference,
      annualOperatingSavings: annualOperatingSavings,
      breakEvenYears: breakEvenYears,
      breakEvenMiles: breakEvenMiles,
      breakEvenStatusMessage: breakEvenStatusMessage,
      gasCumulativeCostsByYear: gasCumulative,
      evCumulativeCostsByYear: evCumulative,
      hasEnvironmentalData: hasEnvironmentalData,
      gasCo2Lbs: gasCo2Lbs,
      evCo2Lbs: evCo2Lbs,
      netCo2SavedLbs: netCo2SavedLbs,
      treesEquivalent: treesEquivalent,
    );
  }

  /// Calculates total acquisition cost considering loan interest if financing is modeled
  static double _calculateTotalVehicleAcquisitionCost({
    required double purchasePrice,
    double? downPayment,
    double? aprPercent,
    int? termMonths,
    required int ownershipYears,
  }) {
    if (aprPercent == null || aprPercent <= 0 || termMonths == null || termMonths <= 0) {
      // Cash purchase
      return purchasePrice;
    }

    final dp = min(purchasePrice, max(0.0, downPayment ?? 0.0));
    final principal = purchasePrice - dp;

    if (principal <= 0) return purchasePrice;

    final monthlyRate = (aprPercent / 100.0) / 12.0;
    // Standard loan payment formula: M = P * [r(1+r)^n] / [(1+r)^n - 1]
    final double monthlyPayment;
    if (monthlyRate > 0) {
      final factor = pow(1.0 + monthlyRate, termMonths).toDouble();
      monthlyPayment = principal * (monthlyRate * factor) / (factor - 1.0);
    } else {
      monthlyPayment = principal / termMonths;
    }

    // Payments made during ownership period
    final paymentsDuringOwnership = min(termMonths, ownershipYears * 12);
    final totalPayments = dp + (monthlyPayment * paymentsDuringOwnership);

    return totalPayments;
  }

  /// Generates a comprehensive, transparent text summary for clipboard export
  static String generateClipboardSummary({
    required DistanceInput distance,
    required GasVehicleInput gas,
    required EvVehicleInput ev,
    required ComparisonCalculationResult result,
    EnvironmentalInput environmental = const EnvironmentalInput(),
  }) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
    final distFormat = NumberFormat('#,##0', 'en_US');

    if (!result.isValid) {
      return '''
=====================================================
USA GASOLINE VS. EV COMPARISON (INCOMPLETE)
=====================================================
The calculation cannot be completed until the following required inputs are entered:
${result.missingFields.map((f) => '  • $f').join('\n')}
=====================================================
''';
    }

    final buffer = StringBuffer();
    buffer.writeln('=====================================================');
    buffer.writeln('USA GASOLINE VS. EV VEHICLE OWNERSHIP COST REPORT');
    buffer.writeln('=====================================================');
    buffer.writeln('📅 Comparison Mode: ${distance.mode.displayName}');
    if (distance.mode == ComparisonMode.annual) {
      buffer.writeln('🛣️ Annual Driving: ${distFormat.format(distance.annualMiles)} miles/year');
      buffer.writeln('⏳ Ownership Horizon: ${distance.ownershipYears} years (${distFormat.format(result.evaluationMiles)} total miles)');
    } else {
      buffer.writeln('🛣️ Trip Distance: ${distFormat.format(distance.tripMiles)} miles (${distance.isRoundTrip ? "Round Trip" : "One-Way"})');
      if (distance.additionalMiles != null && distance.additionalMiles! > 0) {
        buffer.writeln('➕ Additional Driving: ${distFormat.format(distance.additionalMiles)} miles');
      }
      buffer.writeln('📍 Total Evaluated Distance: ${distFormat.format(result.evaluationMiles)} miles');
    }
    buffer.writeln('-----------------------------------------------------');

    // Gas Vehicle Section
    final gasName = gas.name.isNotEmpty ? gas.name : 'Gasoline Vehicle';
    buffer.writeln('🚗 $gasName:');
    buffer.writeln('   • Efficiency: ${gas.mpg!.toStringAsFixed(1)} MPG');
    buffer.writeln('   • Fuel Price: ${currency.format(gas.gasPricePerGal)}/gal');
    buffer.writeln('   • Fuel Consumed: ${result.gasGallonsConsumed.toStringAsFixed(1)} gallons');
    buffer.writeln('   • Fuel Cost: ${currency.format(result.gasFuelCost)}');
    buffer.writeln('   • Fuel Cost per Mile: ${currency.format(result.gasFuelCostPerMile)}/mi (${currency.format(result.gasFuelCostPer100Miles)}/100mi)');
    if (result.hasOperatingExpenses) {
      buffer.writeln('   • Annual Operating Expenses: ${currency.format(result.gasAnnualOperatingCost)}/yr');
      buffer.writeln('   • Total Operating Cost: ${currency.format(result.gasTotalOperatingCost)}');
    }
    if (result.hasTcoData) {
      buffer.writeln('   • Purchase / Financing Cost: ${currency.format(result.gasTotalPurchaseLoanCost)}');
      if (gas.estimatedResaleValue != null && gas.estimatedResaleValue! > 0) {
        buffer.writeln('   • Estimated Resale Value: -${currency.format(gas.estimatedResaleValue)}');
      }
      buffer.writeln('   • Net Total Cost of Ownership (TCO): ${currency.format(result.gasNetTco)}');
    }
    buffer.writeln('-----------------------------------------------------');

    // EV Vehicle Section
    final evName = ev.name.isNotEmpty ? ev.name : 'Electric Vehicle';
    buffer.writeln('⚡ $evName:');
    buffer.writeln('   • Efficiency: ${ev.kwhPer100Miles!.toStringAsFixed(1)} kWh/100 miles');
    if (ev.chargingLossPercent != null && ev.chargingLossPercent! > 0) {
      buffer.writeln('   • Charging Loss Included: ${ev.chargingLossPercent!.toStringAsFixed(1)}%');
    }
    buffer.writeln('   • Effective Electricity Rate: ${currency.format(result.evEffectiveKwhRate)}/kWh');
    if (ev.chargingMixMode == ChargingMixMode.detailed) {
      buffer.writeln('     - Home: ${ev.homeChargingPercent?.toStringAsFixed(0)}% @ ${currency.format(ev.homeKwhRate ?? 0)}/kWh');
      buffer.writeln('     - Public AC: ${ev.publicAcChargingPercent?.toStringAsFixed(0)}% @ ${currency.format(ev.publicAcKwhRate ?? 0)}/kWh');
      buffer.writeln('     - DC Fast: ${ev.dcFastChargingPercent?.toStringAsFixed(0)}% @ ${currency.format(ev.dcFastKwhRate ?? 0)}/kWh');
    }
    buffer.writeln('   • Energy Purchased: ${result.evEnergyPurchasedKwh.toStringAsFixed(1)} kWh');
    buffer.writeln('   • Charging Cost: ${currency.format(result.evChargingCost)}');
    buffer.writeln('   • Electricity Cost per Mile: ${currency.format(result.evElectricityCostPerMile)}/mi (${currency.format(result.evElectricityCostPer100Miles)}/100mi)');
    if (result.evOneTimeChargerCost > 0) {
      buffer.writeln('   • Home Charging Equipment & Install: ${currency.format(result.evOneTimeChargerCost)}');
    }
    if (result.hasOperatingExpenses) {
      buffer.writeln('   • Annual Operating Expenses: ${currency.format(result.evAnnualOperatingCost)}/yr');
      buffer.writeln('   • Total Operating Cost: ${currency.format(result.evTotalOperatingCost)}');
    }
    if (result.hasTcoData) {
      buffer.writeln('   • Purchase / Financing Cost: ${currency.format(result.evTotalPurchaseLoanCost)}');
      if (ev.incentivesRebates != null && ev.incentivesRebates! > 0) {
        buffer.writeln('   • Incentives / Tax Credits: -${currency.format(ev.incentivesRebates)}');
      }
      if (ev.estimatedResaleValue != null && ev.estimatedResaleValue! > 0) {
        buffer.writeln('   • Estimated Resale Value: -${currency.format(ev.estimatedResaleValue)}');
      }
      buffer.writeln('   • Net Total Cost of Ownership (TCO): ${currency.format(result.evNetTco)}');
    }
    buffer.writeln('=====================================================');

    // Financial Results & Savings
    final isEvCheaper = result.netFuelSavings >= 0;
    buffer.writeln('💰 FINANCIAL SUMMARY:');
    buffer.writeln('   • Net Energy Cost Difference: ${currency.format(result.netFuelSavings.abs())} (${isEvCheaper ? "EV saves" : "Gas saves"})');
    if (result.fuelCostPercentDifference != null) {
      buffer.writeln('   • Fuel Cost Difference: ${result.fuelCostPercentDifference!.abs().toStringAsFixed(1)}%');
    }
    if (result.hasOperatingExpenses) {
      final isOpCheaper = result.netOperatingSavings >= 0;
      buffer.writeln('   • Net Operating Cost Difference: ${currency.format(result.netOperatingSavings.abs())} (${isOpCheaper ? "EV saves" : "Gas saves"})');
    }
    if (result.hasTcoData) {
      final isTcoCheaper = result.netTcoSavings >= 0;
      buffer.writeln('   • Net Total Ownership Difference (TCO): ${currency.format(result.netTcoSavings.abs())} (${isTcoCheaper ? "EV saves" : "Gas saves"})');
    }

    // Break-Even Result if applicable
    if (result.isBreakEvenApplicable && result.breakEvenStatusMessage != null) {
      buffer.writeln('-----------------------------------------------------');
      buffer.writeln('📈 Break-Even Analysis:');
      buffer.writeln('   ${result.breakEvenStatusMessage!}');
    }

    // Environmental Impact if available
    buffer.writeln('-----------------------------------------------------');
    buffer.writeln('🌱 Environmental Analysis:');
    buffer.writeln('   • Gasoline Displaced: ${result.gasGallonsConsumed.toStringAsFixed(1)} gallons');
    buffer.writeln('   • Gasoline Combustion Emissions: ${result.gasCo2Lbs.toStringAsFixed(1)} lbs CO₂ (EPA: 19.64 lbs/gal)');
    if (result.hasEnvironmentalData && result.evCo2Lbs != null && result.netCo2SavedLbs != null) {
      buffer.writeln('   • EV Electric Grid Emissions: ${result.evCo2Lbs!.toStringAsFixed(1)} lbs CO₂ (based on user grid factor ${environmental.gridEmissionsFactorLbsPerKwh} lbs/kWh)');
      buffer.writeln('   • Net CO₂ Avoided: ${result.netCo2SavedLbs!.toStringAsFixed(1)} lbs CO₂');
      if (result.treesEquivalent != null && result.treesEquivalent! > 0) {
        buffer.writeln('   • Tree Absorption Equivalent: ~${result.treesEquivalent!.toStringAsFixed(0)} mature trees/year');
      }
    } else {
      buffer.writeln('   • Lifecycle EV emissions: enter your utility grid emissions factor to view net lifecycle emissions avoided.');
    }
    buffer.writeln('=====================================================');
    buffer.writeln('Formulas & calculations strictly derived from user inputs.');

    return buffer.toString();
  }
}
