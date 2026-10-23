import 'dart:convert';
import 'package:flutter/material.dart';

/// Comparison mode: Annual driving vs. single specific trip
enum ComparisonMode {
  annual('Annual Driving'),
  singleTrip('Single Trip');

  final String displayName;
  const ComparisonMode(this.displayName);
}

/// Charging rate entry mode: Detailed Mix vs. Single Blended Rate
enum ChargingMixMode {
  detailed('Detailed Mix (% Home / Public / DC Fast)'),
  blended('Single Blended Rate (\$/kWh)');

  final String displayName;
  const ChargingMixMode(this.displayName);
}

/// Supported vehicle fuel and energy types for comparison
enum FuelTypeCategory {
  gasoline(
    id: 'gasoline',
    displayName: 'Gasoline',
    fuelUnit: 'gal',
    efficiencyUnit: 'MPG',
    priceUnit: '\$/gal',
    icon: Icons.local_gas_station_rounded,
    color: Color(0xFF16223B), // AppColors.ink
    consumptionFormulaDesc: 'Gallons = Distance / MPG',
  ),
  diesel(
    id: 'diesel',
    displayName: 'Diesel',
    fuelUnit: 'gal',
    efficiencyUnit: 'MPG',
    priceUnit: '\$/gal',
    icon: Icons.local_gas_station_rounded,
    color: Color(0xFFA63A34), // AppColors.brick
    consumptionFormulaDesc: 'Gallons = Distance / MPG',
  ),
  hybrid(
    id: 'hybrid',
    displayName: 'Hybrid',
    fuelUnit: 'gal',
    efficiencyUnit: 'MPG',
    priceUnit: '\$/gal',
    icon: Icons.directions_car_rounded,
    color: Color(0xFFB8912F), // AppColors.gold
    consumptionFormulaDesc: 'Gallons = Distance / MPG',
  ),
  phev(
    id: 'phev',
    displayName: 'Plug-in Hybrid (PHEV)',
    fuelUnit: 'gal + kWh',
    efficiencyUnit: 'MPG & kWh/100mi',
    priceUnit: '\$/gal & \$/kWh',
    icon: Icons.electric_car_rounded,
    color: Color(0xFF2B3B5C), // AppColors.inkSoft
    consumptionFormulaDesc: 'Electric + Gasoline split',
  ),
  electric(
    id: 'electric',
    displayName: 'Battery Electric (EV)',
    fuelUnit: 'kWh',
    efficiencyUnit: 'kWh / 100 mi',
    priceUnit: '\$/kWh',
    icon: Icons.electric_bolt_rounded,
    color: Color(0xFF5B7657), // AppColors.sage
    consumptionFormulaDesc: 'kWh = Distance × (kWh/100mi) / 100',
  ),
  lpg(
    id: 'lpg',
    displayName: 'LPG / Propane',
    fuelUnit: 'gal',
    efficiencyUnit: 'MPG',
    priceUnit: '\$/gal',
    icon: Icons.propane_tank_rounded,
    color: Color(0xFFD97706),
    consumptionFormulaDesc: 'Gallons = Distance / MPG',
  ),
  cng(
    id: 'cng',
    displayName: 'CNG',
    fuelUnit: 'GGE',
    efficiencyUnit: 'MPGGE',
    priceUnit: '\$/GGE',
    icon: Icons.compress_rounded,
    color: Color(0xFF2563EB),
    consumptionFormulaDesc: 'GGE = Distance / MPGGE',
  ),
  other(
    id: 'other',
    displayName: 'Other Fuel',
    fuelUnit: 'unit',
    efficiencyUnit: 'units / 100 mi',
    priceUnit: '\$/unit',
    icon: Icons.tune_rounded,
    color: Color(0xFF6B6455),
    consumptionFormulaDesc: 'User-configured consumption',
  );

  final String id;
  final String displayName;
  final String fuelUnit;
  final String efficiencyUnit;
  final String priceUnit;
  final IconData icon;
  final Color color;
  final String consumptionFormulaDesc;

  const FuelTypeCategory({
    required this.id,
    required this.displayName,
    required this.fuelUnit,
    required this.efficiencyUnit,
    required this.priceUnit,
    required this.icon,
    required this.color,
    required this.consumptionFormulaDesc,
  });

  static FuelTypeCategory fromId(String? id) {
    if (id == null) return FuelTypeCategory.gasoline;
    return FuelTypeCategory.values.firstWhere(
      (f) => f.id == id,
      orElse: () => FuelTypeCategory.gasoline,
    );
  }
}

/// A single vehicle comparison slot in the multi-fuel comparison
class VehicleComparisonEntry {
  final String id; // e.g. "slot_1", "slot_2"
  final String name; // e.g. "My Gas Vehicle", "Commuter EV", "Option 1"
  final FuelTypeCategory? fuelType;

  // Primary required inputs:
  // For Gasoline, Diesel, Hybrid, LPG, CNG, Other: Price per gallon/GGE/unit & MPG
  // For EV: Price per kWh & kWh/100mi
  final double? pricePerUnit;
  final double? efficiency;

  // Plug-in Hybrid (PHEV) dual-fuel inputs:
  final double? secondaryPricePerUnit; // $/kWh for electric mode
  final double? secondaryEfficiency; // kWh/100mi for electric mode
  final double? electricDrivingSharePercent; // 0 - 100%
  final double? gasDrivingSharePercent; // 0 - 100%

  // Other / Custom fuel inputs:
  final String? customFuelUnit; // e.g. "kg", "m3", "L"
  final String? customEfficiencyUnit; // e.g. "mi/kg", "L/100km"
  final bool isCustomConsumptionInverted; // true if L/100km (lower is better)

  // Optional Advanced Settings (collapsed by default):
  final double? purchasePrice;
  final double? downPayment;
  final double? loanAprPercent;
  final int? loanTermMonths;
  final double? annualMaintenance;
  final double? annualInsurance;
  final double? annualRegistration;
  final double? otherAnnualCosts;
  final double? chargingEquipmentCost; // One-time home charger / installation
  final double? chargingLossPercent; // EV / PHEV charging loss % (e.g. 10.0)
  final double? estimatedResaleValue;
  final double? verifiedEmissionsFactor; // lbs CO2 per fuel unit (user entered)

  const VehicleComparisonEntry({
    required this.id,
    this.name = '',
    this.fuelType,
    this.pricePerUnit,
    this.efficiency,
    this.secondaryPricePerUnit,
    this.secondaryEfficiency,
    this.electricDrivingSharePercent,
    this.gasDrivingSharePercent,
    this.customFuelUnit,
    this.customEfficiencyUnit,
    this.isCustomConsumptionInverted = false,
    this.purchasePrice,
    this.downPayment,
    this.loanAprPercent,
    this.loanTermMonths,
    this.annualMaintenance,
    this.annualInsurance,
    this.annualRegistration,
    this.otherAnnualCosts,
    this.chargingEquipmentCost,
    this.chargingLossPercent,
    this.estimatedResaleValue,
    this.verifiedEmissionsFactor,
  });

  String get effectiveDisplayName {
    if (name.trim().isNotEmpty) return name.trim();
    if (fuelType != null) return fuelType!.displayName;
    return 'Option';
  }

  /// Checks if minimum required fuel/energy inputs are supplied for this energy type
  bool get hasRequiredFuelInputs {
    if (fuelType == null) return false;

    switch (fuelType!) {
      case FuelTypeCategory.gasoline:
      case FuelTypeCategory.diesel:
      case FuelTypeCategory.hybrid:
      case FuelTypeCategory.lpg:
      case FuelTypeCategory.cng:
        return pricePerUnit != null &&
            pricePerUnit! > 0 &&
            efficiency != null &&
            efficiency! > 0;

      case FuelTypeCategory.electric:
        return pricePerUnit != null &&
            pricePerUnit! > 0 &&
            efficiency != null &&
            efficiency! > 0;

      case FuelTypeCategory.phev:
        final hasGas = pricePerUnit != null &&
            pricePerUnit! > 0 &&
            efficiency != null &&
            efficiency! > 0;
        final hasElectric = secondaryPricePerUnit != null &&
            secondaryPricePerUnit! > 0 &&
            secondaryEfficiency != null &&
            secondaryEfficiency! > 0;
        final elePct = electricDrivingSharePercent ?? 0.0;
        final gasPct = gasDrivingSharePercent ?? 0.0;
        final hasValidSplit = (elePct + gasPct - 100.0).abs() <= 1.0 &&
            (elePct > 0 || gasPct > 0);
        return hasGas && hasElectric && hasValidSplit;

      case FuelTypeCategory.other:
        return pricePerUnit != null &&
            pricePerUnit! > 0 &&
            efficiency != null &&
            efficiency! > 0;
    }
  }

  /// Lists missing required fields for helpful user guidance
  List<String> get missingRequiredFields {
    final list = <String>[];
    if (fuelType == null) {
      list.add('Fuel / Energy Type');
      return list;
    }

    switch (fuelType!) {
      case FuelTypeCategory.gasoline:
      case FuelTypeCategory.diesel:
      case FuelTypeCategory.hybrid:
      case FuelTypeCategory.lpg:
      case FuelTypeCategory.cng:
        if (pricePerUnit == null || pricePerUnit! <= 0) {
          list.add('${fuelType!.displayName} Price (${fuelType!.priceUnit})');
        }
        if (efficiency == null || efficiency! <= 0) {
          list.add('Fuel Economy (${fuelType!.efficiencyUnit})');
        }
        break;

      case FuelTypeCategory.electric:
        if (pricePerUnit == null || pricePerUnit! <= 0) {
          list.add('Electricity Price (\$/kWh)');
        }
        if (efficiency == null || efficiency! <= 0) {
          list.add('Consumption (kWh/100mi)');
        }
        break;

      case FuelTypeCategory.phev:
        if (pricePerUnit == null || pricePerUnit! <= 0) {
          list.add('Gasoline Price (\$/gal)');
        }
        if (efficiency == null || efficiency! <= 0) {
          list.add('Gasoline MPG');
        }
        if (secondaryPricePerUnit == null || secondaryPricePerUnit! <= 0) {
          list.add('Electricity Price (\$/kWh)');
        }
        if (secondaryEfficiency == null || secondaryEfficiency! <= 0) {
          list.add('Electric Efficiency (kWh/100mi)');
        }
        final elePct = electricDrivingSharePercent ?? 0.0;
        final gasPct = gasDrivingSharePercent ?? 0.0;
        if ((elePct + gasPct - 100.0).abs() > 1.0) {
          list.add('Driving Split % (Electric % + Gas % must equal 100%)');
        }
        break;

      case FuelTypeCategory.other:
        if (pricePerUnit == null || pricePerUnit! <= 0) {
          list.add('Price per Unit');
        }
        if (efficiency == null || efficiency! <= 0) {
          list.add('Fuel Economy / Consumption');
        }
        break;
    }

    return list;
  }

  bool get hasAdvancedExpenses =>
      (annualMaintenance != null && annualMaintenance! > 0) ||
      (annualInsurance != null && annualInsurance! > 0) ||
      (annualRegistration != null && annualRegistration! > 0) ||
      (otherAnnualCosts != null && otherAnnualCosts! > 0) ||
      (chargingEquipmentCost != null && chargingEquipmentCost! > 0);

  bool get hasTcoData => purchasePrice != null && purchasePrice! > 0;

  VehicleComparisonEntry copyWith({
    String? id,
    String? name,
    FuelTypeCategory? fuelType,
    double? pricePerUnit,
    double? efficiency,
    double? secondaryPricePerUnit,
    double? secondaryEfficiency,
    double? electricDrivingSharePercent,
    double? gasDrivingSharePercent,
    String? customFuelUnit,
    String? customEfficiencyUnit,
    bool? isCustomConsumptionInverted,
    double? purchasePrice,
    double? downPayment,
    double? loanAprPercent,
    int? loanTermMonths,
    double? annualMaintenance,
    double? annualInsurance,
    double? annualRegistration,
    double? otherAnnualCosts,
    double? chargingEquipmentCost,
    double? chargingLossPercent,
    double? estimatedResaleValue,
    double? verifiedEmissionsFactor,
  }) {
    return VehicleComparisonEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      fuelType: fuelType ?? this.fuelType,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      efficiency: efficiency ?? this.efficiency,
      secondaryPricePerUnit:
          secondaryPricePerUnit ?? this.secondaryPricePerUnit,
      secondaryEfficiency: secondaryEfficiency ?? this.secondaryEfficiency,
      electricDrivingSharePercent:
          electricDrivingSharePercent ?? this.electricDrivingSharePercent,
      gasDrivingSharePercent:
          gasDrivingSharePercent ?? this.gasDrivingSharePercent,
      customFuelUnit: customFuelUnit ?? this.customFuelUnit,
      customEfficiencyUnit: customEfficiencyUnit ?? this.customEfficiencyUnit,
      isCustomConsumptionInverted:
          isCustomConsumptionInverted ?? this.isCustomConsumptionInverted,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      downPayment: downPayment ?? this.downPayment,
      loanAprPercent: loanAprPercent ?? this.loanAprPercent,
      loanTermMonths: loanTermMonths ?? this.loanTermMonths,
      annualMaintenance: annualMaintenance ?? this.annualMaintenance,
      annualInsurance: annualInsurance ?? this.annualInsurance,
      annualRegistration: annualRegistration ?? this.annualRegistration,
      otherAnnualCosts: otherAnnualCosts ?? this.otherAnnualCosts,
      chargingEquipmentCost:
          chargingEquipmentCost ?? this.chargingEquipmentCost,
      chargingLossPercent: chargingLossPercent ?? this.chargingLossPercent,
      estimatedResaleValue: estimatedResaleValue ?? this.estimatedResaleValue,
      verifiedEmissionsFactor:
          verifiedEmissionsFactor ?? this.verifiedEmissionsFactor,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fuelType': fuelType?.id,
        'pricePerUnit': pricePerUnit,
        'efficiency': efficiency,
        'secondaryPricePerUnit': secondaryPricePerUnit,
        'secondaryEfficiency': secondaryEfficiency,
        'electricDrivingSharePercent': electricDrivingSharePercent,
        'gasDrivingSharePercent': gasDrivingSharePercent,
        'customFuelUnit': customFuelUnit,
        'customEfficiencyUnit': customEfficiencyUnit,
        'isCustomConsumptionInverted': isCustomConsumptionInverted,
        'purchasePrice': purchasePrice,
        'downPayment': downPayment,
        'loanAprPercent': loanAprPercent,
        'loanTermMonths': loanTermMonths,
        'annualMaintenance': annualMaintenance,
        'annualInsurance': annualInsurance,
        'annualRegistration': annualRegistration,
        'otherAnnualCosts': otherAnnualCosts,
        'chargingEquipmentCost': chargingEquipmentCost,
        'chargingLossPercent': chargingLossPercent,
        'estimatedResaleValue': estimatedResaleValue,
        'verifiedEmissionsFactor': verifiedEmissionsFactor,
      };

  factory VehicleComparisonEntry.fromJson(Map<String, dynamic> json) =>
      VehicleComparisonEntry(
        id: json['id']?.toString() ?? 'slot_1',
        name: json['name']?.toString() ?? '',
        fuelType: json['fuelType'] != null
            ? FuelTypeCategory.fromId(json['fuelType'].toString())
            : null,
        pricePerUnit: (json['pricePerUnit'] as num?)?.toDouble(),
        efficiency: (json['efficiency'] as num?)?.toDouble(),
        secondaryPricePerUnit:
            (json['secondaryPricePerUnit'] as num?)?.toDouble(),
        secondaryEfficiency: (json['secondaryEfficiency'] as num?)?.toDouble(),
        electricDrivingSharePercent:
            (json['electricDrivingSharePercent'] as num?)?.toDouble(),
        gasDrivingSharePercent:
            (json['gasDrivingSharePercent'] as num?)?.toDouble(),
        customFuelUnit: json['customFuelUnit']?.toString(),
        customEfficiencyUnit: json['customEfficiencyUnit']?.toString(),
        isCustomConsumptionInverted:
            json['isCustomConsumptionInverted'] as bool? ?? false,
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
        downPayment: (json['downPayment'] as num?)?.toDouble(),
        loanAprPercent: (json['loanAprPercent'] as num?)?.toDouble(),
        loanTermMonths: (json['loanTermMonths'] as num?)?.toInt(),
        annualMaintenance: (json['annualMaintenance'] as num?)?.toDouble(),
        annualInsurance: (json['annualInsurance'] as num?)?.toDouble(),
        annualRegistration: (json['annualRegistration'] as num?)?.toDouble(),
        otherAnnualCosts: (json['otherAnnualCosts'] as num?)?.toDouble(),
        chargingEquipmentCost:
            (json['chargingEquipmentCost'] as num?)?.toDouble(),
        chargingLossPercent: (json['chargingLossPercent'] as num?)?.toDouble(),
        estimatedResaleValue:
            (json['estimatedResaleValue'] as num?)?.toDouble(),
        verifiedEmissionsFactor:
            (json['verifiedEmissionsFactor'] as num?)?.toDouble(),
      );
}

/// Calculation results for a single vehicle slot
class SingleFuelCalculationResult {
  final String slotId;
  final String name;
  final FuelTypeCategory fuelType;
  final double distanceMiles;

  // Basic fuel cost metrics:
  final double fuelCost; // Cost for evaluated distance
  final double costPerMile;
  final double? annualFuelCost;
  final double primaryUnitsConsumed; // gallons, kWh, GGE, etc.
  final String primaryUnitsLabel;
  final double? secondaryUnitsConsumed; // e.g. kWh for PHEV
  final String? secondaryUnitsLabel;

  // Optional Advanced Ownership metrics (null if user didn't enter them):
  final bool hasOperatingExpenses;
  final double? annualOperatingCost; // fuel + maintenance + insurance + taxes
  final double? totalOperatingCost; // annualOperatingCost * years
  final bool hasTcoData;
  final double? totalPurchaseLoanCost;
  final double? netTco;
  final double? emissionsLbs; // Only if user provided verified factor

  // Comparison metrics vs. lowest cost option:
  final double differenceVsLowest; // 0.0 for the lowest
  final double costPerMileDiffVsLowest;
  final bool isLowestCost;

  const SingleFuelCalculationResult({
    required this.slotId,
    required this.name,
    required this.fuelType,
    required this.distanceMiles,
    required this.fuelCost,
    required this.costPerMile,
    this.annualFuelCost,
    required this.primaryUnitsConsumed,
    required this.primaryUnitsLabel,
    this.secondaryUnitsConsumed,
    this.secondaryUnitsLabel,
    this.hasOperatingExpenses = false,
    this.annualOperatingCost,
    this.totalOperatingCost,
    this.hasTcoData = false,
    this.totalPurchaseLoanCost,
    this.netTco,
    this.emissionsLbs,
    this.differenceVsLowest = 0.0,
    this.costPerMileDiffVsLowest = 0.0,
    this.isLowestCost = false,
  });

  SingleFuelCalculationResult copyWithComparison({
    required double differenceVsLowest,
    required double costPerMileDiffVsLowest,
    required bool isLowestCost,
  }) {
    return SingleFuelCalculationResult(
      slotId: slotId,
      name: name,
      fuelType: fuelType,
      distanceMiles: distanceMiles,
      fuelCost: fuelCost,
      costPerMile: costPerMile,
      annualFuelCost: annualFuelCost,
      primaryUnitsConsumed: primaryUnitsConsumed,
      primaryUnitsLabel: primaryUnitsLabel,
      secondaryUnitsConsumed: secondaryUnitsConsumed,
      secondaryUnitsLabel: secondaryUnitsLabel,
      hasOperatingExpenses: hasOperatingExpenses,
      annualOperatingCost: annualOperatingCost,
      totalOperatingCost: totalOperatingCost,
      hasTcoData: hasTcoData,
      totalPurchaseLoanCost: totalPurchaseLoanCost,
      netTco: netTco,
      emissionsLbs: emissionsLbs,
      differenceVsLowest: differenceVsLowest,
      costPerMileDiffVsLowest: costPerMileDiffVsLowest,
      isLowestCost: isLowestCost,
    );
  }
}

/// Comprehensive summary of the multi-fuel comparison
class MultiFuelComparisonSummary {
  final double distanceMiles;
  final ComparisonMode mode;
  final int ownershipYears;
  final List<SingleFuelCalculationResult> rankedResults; // Sorted lowest cost first
  final bool isComparisonReady;
  final SingleFuelCalculationResult? lowestCostResult;
  final SingleFuelCalculationResult? highestCostResult;
  final double maxCostDifference;
  final double? maxAnnualSavings;
  final List<String> incompleteSlotNames;
  final Map<String, List<String>> missingFieldsBySlotId;

  const MultiFuelComparisonSummary({
    required this.distanceMiles,
    required this.mode,
    required this.ownershipYears,
    required this.rankedResults,
    required this.isComparisonReady,
    this.lowestCostResult,
    this.highestCostResult,
    this.maxCostDifference = 0.0,
    this.maxAnnualSavings,
    this.incompleteSlotNames = const [],
    this.missingFieldsBySlotId = const {},
  });

  const MultiFuelComparisonSummary.empty()
      : distanceMiles = 0.0,
        mode = ComparisonMode.annual,
        ownershipYears = 5,
        rankedResults = const [],
        isComparisonReady = false,
        lowestCostResult = null,
        highestCostResult = null,
        maxCostDifference = 0.0,
        maxAnnualSavings = null,
        incompleteSlotNames = const [],
        missingFieldsBySlotId = const {};
}

/// Distance and evaluation scope
class DistanceInput {
  final ComparisonMode mode;
  final double? annualMiles;
  final int? ownershipYears;
  final double? tripMiles;
  final bool isRoundTrip;
  final int tripCount;
  final double? additionalMiles;

  const DistanceInput({
    this.mode = ComparisonMode.annual,
    this.annualMiles,
    this.ownershipYears = 5,
    this.tripMiles,
    this.isRoundTrip = false,
    this.tripCount = 1,
    this.additionalMiles,
  });

  bool get hasValidDistance {
    if (mode == ComparisonMode.annual) {
      return annualMiles != null &&
          annualMiles! > 0 &&
          ownershipYears != null &&
          ownershipYears! > 0;
    } else {
      return tripMiles != null && tripMiles! > 0;
    }
  }

  double get effectiveTargetMiles {
    if (mode == ComparisonMode.annual) {
      return (annualMiles ?? 0.0) * (ownershipYears ?? 1);
    } else {
      final base = (tripMiles ?? 0.0) *
          (isRoundTrip ? 2 : 1) *
          (tripCount > 0 ? tripCount : 1);
      final add = additionalMiles ?? 0.0;
      return base + (add > 0 ? add : 0.0);
    }
  }

  double get singleUnitMiles {
    if (mode == ComparisonMode.annual) {
      return annualMiles ?? 0.0;
    } else {
      return (tripMiles ?? 0.0) * (isRoundTrip ? 2 : 1);
    }
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'annualMiles': annualMiles,
        'ownershipYears': ownershipYears,
        'tripMiles': tripMiles,
        'isRoundTrip': isRoundTrip,
        'tripCount': tripCount,
        'additionalMiles': additionalMiles,
      };

  factory DistanceInput.fromJson(Map<String, dynamic> json) => DistanceInput(
        mode: json['mode'] == 'singleTrip'
            ? ComparisonMode.singleTrip
            : ComparisonMode.annual,
        annualMiles: (json['annualMiles'] as num?)?.toDouble(),
        ownershipYears: (json['ownershipYears'] as num?)?.toInt() ?? 5,
        tripMiles: (json['tripMiles'] as num?)?.toDouble(),
        isRoundTrip: json['isRoundTrip'] as bool? ?? false,
        tripCount: (json['tripCount'] as num?)?.toInt() ?? 1,
        additionalMiles: (json['additionalMiles'] as num?)?.toDouble(),
      );
}

/// User saved multi-fuel comparison record
class SavedMultiFuelComparisonModel {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DistanceInput distance;
  final List<VehicleComparisonEntry> entries;

  SavedMultiFuelComparisonModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.distance,
    required this.entries,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'distance': distance.toJson(),
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory SavedMultiFuelComparisonModel.fromJson(Map<String, dynamic> json) =>
      SavedMultiFuelComparisonModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Comparison',
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt']) ?? DateTime.now())
            : DateTime.now(),
        distance: DistanceInput.fromJson(json['distance'] ?? {}),
        entries: (json['entries'] as List<dynamic>?)
                ?.map((e) =>
                    VehicleComparisonEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

List<SavedMultiFuelComparisonModel> savedMultiFuelComparisonsFromJson(
        String str) =>
    List<SavedMultiFuelComparisonModel>.from(
        json.decode(str).map((x) => SavedMultiFuelComparisonModel.fromJson(x)));

String savedMultiFuelComparisonsToJson(
        List<SavedMultiFuelComparisonModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

// ==========================================
// BACKWARD COMPATIBILITY ADAPTERS FOR TESTS
// ==========================================

class GasVehicleInput {
  final String name;
  final String modelYear;
  final double? mpg;
  final double? gasPricePerGal;
  final double? annualMaintenance;
  final double? annualInsurance;
  final double? annualRegistration;
  final double? annualInspection;
  final double? otherAnnualCosts;
  final double? purchasePrice;
  final double? downPayment;
  final double? loanAprPercent;
  final int? loanTermMonths;
  final double? estimatedResaleValue;

  const GasVehicleInput({
    this.name = '',
    this.modelYear = '',
    this.mpg,
    this.gasPricePerGal,
    this.annualMaintenance,
    this.annualInsurance,
    this.annualRegistration,
    this.annualInspection,
    this.otherAnnualCosts,
    this.purchasePrice,
    this.downPayment,
    this.loanAprPercent,
    this.loanTermMonths,
    this.estimatedResaleValue,
  });

  bool get hasRequiredFuelInputs =>
      mpg != null && mpg! > 0 && gasPricePerGal != null && gasPricePerGal! > 0;
  bool get hasPurchasePrice => purchasePrice != null && purchasePrice! > 0;

  Map<String, dynamic> toJson() => {
        'name': name,
        'modelYear': modelYear,
        'mpg': mpg,
        'gasPricePerGal': gasPricePerGal,
        'annualMaintenance': annualMaintenance,
        'annualInsurance': annualInsurance,
        'annualRegistration': annualRegistration,
        'annualInspection': annualInspection,
        'otherAnnualCosts': otherAnnualCosts,
        'purchasePrice': purchasePrice,
        'downPayment': downPayment,
        'loanAprPercent': loanAprPercent,
        'loanTermMonths': loanTermMonths,
        'estimatedResaleValue': estimatedResaleValue,
      };

  factory GasVehicleInput.fromJson(Map<String, dynamic> json) => GasVehicleInput(
        name: json['name']?.toString() ?? '',
        modelYear: json['modelYear']?.toString() ?? '',
        mpg: (json['mpg'] as num?)?.toDouble(),
        gasPricePerGal: (json['gasPricePerGal'] as num?)?.toDouble(),
        annualMaintenance: (json['annualMaintenance'] as num?)?.toDouble(),
        annualInsurance: (json['annualInsurance'] as num?)?.toDouble(),
        annualRegistration: (json['annualRegistration'] as num?)?.toDouble(),
        annualInspection: (json['annualInspection'] as num?)?.toDouble(),
        otherAnnualCosts: (json['otherAnnualCosts'] as num?)?.toDouble(),
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
        downPayment: (json['downPayment'] as num?)?.toDouble(),
        loanAprPercent: (json['loanAprPercent'] as num?)?.toDouble(),
        loanTermMonths: (json['loanTermMonths'] as num?)?.toInt(),
        estimatedResaleValue:
            (json['estimatedResaleValue'] as num?)?.toDouble(),
      );
}

class EvVehicleInput {
  final String name;
  final String modelYear;
  final double? kwhPer100Miles;
  final double? chargingLossPercent;
  final ChargingMixMode chargingMixMode;
  final double? blendedKwhRate;
  final double? homeChargingPercent;
  final double? homeKwhRate;
  final double? publicAcChargingPercent;
  final double? publicAcKwhRate;
  final double? dcFastChargingPercent;
  final double? dcFastKwhRate;
  final double? homeChargerEquipmentCost;
  final double? homeChargerInstallationCost;
  final bool amortizeCharger;
  final double? annualMaintenance;
  final double? annualInsurance;
  final double? annualRegistration;
  final double? annualInspection;
  final double? otherAnnualCosts;
  final double? purchasePrice;
  final double? downPayment;
  final double? loanAprPercent;
  final int? loanTermMonths;
  final double? incentivesRebates;
  final double? estimatedResaleValue;

  const EvVehicleInput({
    this.name = '',
    this.modelYear = '',
    this.kwhPer100Miles,
    this.chargingLossPercent,
    this.chargingMixMode = ChargingMixMode.blended,
    this.blendedKwhRate,
    this.homeChargingPercent,
    this.homeKwhRate,
    this.publicAcChargingPercent,
    this.publicAcKwhRate,
    this.dcFastChargingPercent,
    this.dcFastKwhRate,
    this.homeChargerEquipmentCost,
    this.homeChargerInstallationCost,
    this.amortizeCharger = true,
    this.annualMaintenance,
    this.annualInsurance,
    this.annualRegistration,
    this.annualInspection,
    this.otherAnnualCosts,
    this.purchasePrice,
    this.downPayment,
    this.loanAprPercent,
    this.loanTermMonths,
    this.incentivesRebates,
    this.estimatedResaleValue,
  });

  bool get hasRequiredEnergyInputs {
    if (kwhPer100Miles == null || kwhPer100Miles! <= 0) return false;
    if (chargingMixMode == ChargingMixMode.blended) {
      return blendedKwhRate != null && blendedKwhRate! > 0;
    } else {
      final hPct = homeChargingPercent ?? 0.0;
      final acPct = publicAcChargingPercent ?? 0.0;
      final dcPct = dcFastChargingPercent ?? 0.0;
      final sum = hPct + acPct + dcPct;
      if ((sum - 100.0).abs() > 0.5) return false;
      if (hPct > 0 && (homeKwhRate == null || homeKwhRate! <= 0)) return false;
      if (acPct > 0 && (publicAcKwhRate == null || publicAcKwhRate! <= 0)) {
        return false;
      }
      if (dcPct > 0 && (dcFastKwhRate == null || dcFastKwhRate! <= 0)) {
        return false;
      }
      return true;
    }
  }

  bool get hasPurchasePrice => purchasePrice != null && purchasePrice! > 0;

  Map<String, dynamic> toJson() => {
        'name': name,
        'modelYear': modelYear,
        'kwhPer100Miles': kwhPer100Miles,
        'chargingLossPercent': chargingLossPercent,
        'chargingMixMode': chargingMixMode.name,
        'blendedKwhRate': blendedKwhRate,
        'homeChargingPercent': homeChargingPercent,
        'homeKwhRate': homeKwhRate,
        'publicAcChargingPercent': publicAcChargingPercent,
        'publicAcKwhRate': publicAcKwhRate,
        'dcFastChargingPercent': dcFastChargingPercent,
        'dcFastKwhRate': dcFastKwhRate,
        'homeChargerEquipmentCost': homeChargerEquipmentCost,
        'homeChargerInstallationCost': homeChargerInstallationCost,
        'amortizeCharger': amortizeCharger,
        'annualMaintenance': annualMaintenance,
        'annualInsurance': annualInsurance,
        'annualRegistration': annualRegistration,
        'annualInspection': annualInspection,
        'otherAnnualCosts': otherAnnualCosts,
        'purchasePrice': purchasePrice,
        'downPayment': downPayment,
        'loanAprPercent': loanAprPercent,
        'loanTermMonths': loanTermMonths,
        'incentivesRebates': incentivesRebates,
        'estimatedResaleValue': estimatedResaleValue,
      };

  factory EvVehicleInput.fromJson(Map<String, dynamic> json) => EvVehicleInput(
        name: json['name']?.toString() ?? '',
        modelYear: json['modelYear']?.toString() ?? '',
        kwhPer100Miles: (json['kwhPer100Miles'] as num?)?.toDouble(),
        chargingLossPercent: (json['chargingLossPercent'] as num?)?.toDouble(),
        chargingMixMode: json['chargingMixMode'] == 'detailed'
            ? ChargingMixMode.detailed
            : ChargingMixMode.blended,
        blendedKwhRate: (json['blendedKwhRate'] as num?)?.toDouble(),
        homeChargingPercent:
            (json['homeChargingPercent'] as num?)?.toDouble(),
        homeKwhRate: (json['homeKwhRate'] as num?)?.toDouble(),
        publicAcChargingPercent:
            (json['publicAcChargingPercent'] as num?)?.toDouble(),
        publicAcKwhRate: (json['publicAcKwhRate'] as num?)?.toDouble(),
        dcFastChargingPercent:
            (json['dcFastChargingPercent'] as num?)?.toDouble(),
        dcFastKwhRate: (json['dcFastKwhRate'] as num?)?.toDouble(),
        homeChargerEquipmentCost:
            (json['homeChargerEquipmentCost'] as num?)?.toDouble(),
        homeChargerInstallationCost:
            (json['homeChargerInstallationCost'] as num?)?.toDouble(),
        amortizeCharger: json['amortizeCharger'] as bool? ?? true,
        annualMaintenance: (json['annualMaintenance'] as num?)?.toDouble(),
        annualInsurance: (json['annualInsurance'] as num?)?.toDouble(),
        annualRegistration: (json['annualRegistration'] as num?)?.toDouble(),
        annualInspection: (json['annualInspection'] as num?)?.toDouble(),
        otherAnnualCosts: (json['otherAnnualCosts'] as num?)?.toDouble(),
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
        downPayment: (json['downPayment'] as num?)?.toDouble(),
        loanAprPercent: (json['loanAprPercent'] as num?)?.toDouble(),
        loanTermMonths: (json['loanTermMonths'] as num?)?.toInt(),
        incentivesRebates: (json['incentivesRebates'] as num?)?.toDouble(),
        estimatedResaleValue:
            (json['estimatedResaleValue'] as num?)?.toDouble(),
      );
}

class EnvironmentalInput {
  final double? gridEmissionsFactorLbsPerKwh;
  const EnvironmentalInput({this.gridEmissionsFactorLbsPerKwh});

  Map<String, dynamic> toJson() => {
        'gridEmissionsFactorLbsPerKwh': gridEmissionsFactorLbsPerKwh,
      };

  factory EnvironmentalInput.fromJson(Map<String, dynamic> json) =>
      EnvironmentalInput(
        gridEmissionsFactorLbsPerKwh:
            (json['gridEmissionsFactorLbsPerKwh'] as num?)?.toDouble(),
      );
}

class ComparisonCalculationResult {
  final bool isValid;
  final List<String> missingFields;
  final ComparisonMode mode;
  final double evaluationMiles;
  final int ownershipYears;
  final double gasGallonsConsumed;
  final double gasFuelCost;
  final double gasFuelCostPerMile;
  final double gasFuelCostPer100Miles;
  final double gasAnnualFuelCost;
  final double evEffectiveKwhRate;
  final double evEnergyConsumedAtVehicleKwh;
  final double evEnergyPurchasedKwh;
  final double evChargingCost;
  final double evElectricityCostPerMile;
  final double evElectricityCostPer100Miles;
  final double evAnnualChargingCost;
  final double netFuelSavings;
  final double netFuelSavingsPerMile;
  final double? fuelCostPercentDifference;
  final bool hasOperatingExpenses;
  final double gasAnnualOperatingCost;
  final double gasTotalOperatingCost;
  final double evAnnualOperatingCost;
  final double evOneTimeChargerCost;
  final double evTotalOperatingCost;
  final double netOperatingSavings;
  final bool hasTcoData;
  final double gasTotalPurchaseLoanCost;
  final double gasResaleValue;
  final double gasNetTco;
  final double evTotalPurchaseLoanCost;
  final double evIncentives;
  final double evResaleValue;
  final double evNetTco;
  final double netTcoSavings;
  final bool isBreakEvenApplicable;
  final double upfrontCostDifference;
  final double annualOperatingSavings;
  final double? breakEvenYears;
  final double? breakEvenMiles;
  final String? breakEvenStatusMessage;
  final List<double> gasCumulativeCostsByYear;
  final List<double> evCumulativeCostsByYear;
  final bool hasEnvironmentalData;
  final double gasCo2Lbs;
  final double? evCo2Lbs;
  final double? netCo2SavedLbs;
  final double? treesEquivalent;

  const ComparisonCalculationResult({
    required this.isValid,
    required this.missingFields,
    required this.mode,
    required this.evaluationMiles,
    required this.ownershipYears,
    required this.gasGallonsConsumed,
    required this.gasFuelCost,
    required this.gasFuelCostPerMile,
    required this.gasFuelCostPer100Miles,
    required this.gasAnnualFuelCost,
    required this.evEffectiveKwhRate,
    required this.evEnergyConsumedAtVehicleKwh,
    required this.evEnergyPurchasedKwh,
    required this.evChargingCost,
    required this.evElectricityCostPerMile,
    required this.evElectricityCostPer100Miles,
    required this.evAnnualChargingCost,
    required this.netFuelSavings,
    required this.netFuelSavingsPerMile,
    this.fuelCostPercentDifference,
    required this.hasOperatingExpenses,
    required this.gasAnnualOperatingCost,
    required this.gasTotalOperatingCost,
    required this.evAnnualOperatingCost,
    required this.evOneTimeChargerCost,
    required this.evTotalOperatingCost,
    required this.netOperatingSavings,
    required this.hasTcoData,
    required this.gasTotalPurchaseLoanCost,
    required this.gasResaleValue,
    required this.gasNetTco,
    required this.evTotalPurchaseLoanCost,
    required this.evIncentives,
    required this.evResaleValue,
    required this.evNetTco,
    required this.netTcoSavings,
    required this.isBreakEvenApplicable,
    required this.upfrontCostDifference,
    required this.annualOperatingSavings,
    this.breakEvenYears,
    this.breakEvenMiles,
    this.breakEvenStatusMessage,
    required this.gasCumulativeCostsByYear,
    required this.evCumulativeCostsByYear,
    required this.hasEnvironmentalData,
    required this.gasCo2Lbs,
    this.evCo2Lbs,
    this.netCo2SavedLbs,
    this.treesEquivalent,
  });

  factory ComparisonCalculationResult.incomplete({
    required List<String> missingFields,
    ComparisonMode mode = ComparisonMode.annual,
  }) {
    return ComparisonCalculationResult(
      isValid: false,
      missingFields: missingFields,
      mode: mode,
      evaluationMiles: 0.0,
      ownershipYears: 1,
      gasGallonsConsumed: 0.0,
      gasFuelCost: 0.0,
      gasFuelCostPerMile: 0.0,
      gasFuelCostPer100Miles: 0.0,
      gasAnnualFuelCost: 0.0,
      evEffectiveKwhRate: 0.0,
      evEnergyConsumedAtVehicleKwh: 0.0,
      evEnergyPurchasedKwh: 0.0,
      evChargingCost: 0.0,
      evElectricityCostPerMile: 0.0,
      evElectricityCostPer100Miles: 0.0,
      evAnnualChargingCost: 0.0,
      netFuelSavings: 0.0,
      netFuelSavingsPerMile: 0.0,
      hasOperatingExpenses: false,
      gasAnnualOperatingCost: 0.0,
      gasTotalOperatingCost: 0.0,
      evAnnualOperatingCost: 0.0,
      evOneTimeChargerCost: 0.0,
      evTotalOperatingCost: 0.0,
      netOperatingSavings: 0.0,
      hasTcoData: false,
      gasTotalPurchaseLoanCost: 0.0,
      gasResaleValue: 0.0,
      gasNetTco: 0.0,
      evTotalPurchaseLoanCost: 0.0,
      evIncentives: 0.0,
      evResaleValue: 0.0,
      evNetTco: 0.0,
      netTcoSavings: 0.0,
      isBreakEvenApplicable: false,
      upfrontCostDifference: 0.0,
      annualOperatingSavings: 0.0,
      gasCumulativeCostsByYear: const [],
      evCumulativeCostsByYear: const [],
      hasEnvironmentalData: false,
      gasCo2Lbs: 0.0,
    );
  }
}

class SavedComparisonModel {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DistanceInput distance;
  final GasVehicleInput gasVehicle;
  final EvVehicleInput evVehicle;
  final EnvironmentalInput environmental;

  SavedComparisonModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.distance,
    required this.gasVehicle,
    required this.evVehicle,
    required this.environmental,
  });

  SavedComparisonModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    DistanceInput? distance,
    GasVehicleInput? gasVehicle,
    EvVehicleInput? evVehicle,
    EnvironmentalInput? environmental,
  }) {
    return SavedComparisonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distance: distance ?? this.distance,
      gasVehicle: gasVehicle ?? this.gasVehicle,
      evVehicle: evVehicle ?? this.evVehicle,
      environmental: environmental ?? this.environmental,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'distance': distance.toJson(),
        'gasVehicle': gasVehicle.toJson(),
        'evVehicle': evVehicle.toJson(),
        'environmental': environmental.toJson(),
      };

  factory SavedComparisonModel.fromJson(Map<String, dynamic> json) =>
      SavedComparisonModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Comparison',
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt']) ?? DateTime.now())
            : DateTime.now(),
        distance: DistanceInput.fromJson(json['distance'] ?? {}),
        gasVehicle: GasVehicleInput.fromJson(json['gasVehicle'] ?? {}),
        evVehicle: EvVehicleInput.fromJson(json['evVehicle'] ?? {}),
        environmental:
            EnvironmentalInput.fromJson(json['environmental'] ?? {}),
      );
}

List<SavedComparisonModel> savedComparisonsFromJson(String str) =>
    List<SavedComparisonModel>.from(
        json.decode(str).map((x) => SavedComparisonModel.fromJson(x)));

String savedComparisonsToJson(List<SavedComparisonModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
