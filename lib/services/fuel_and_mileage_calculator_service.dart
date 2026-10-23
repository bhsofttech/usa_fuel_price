import 'package:usa_gas_price/model/garage_models.dart';

/// Centralized calculation, validation, and analytics engine for
/// Fuel Economy, EV Charging, Business Mileage, and Multi-Vehicle Garage.
/// Deterministic and offline: NO dummy data, NO APIs, NO fabricated rates.
class FuelAndMileageCalculatorService {
  // --- 1. Fill-Up & MPG Recalculation Engine ---

  /// Recalculates consecutive intervals and actual full-tank MPG for a vehicle's fill-ups.
  /// Sorts by odometer ascending, accumulates partial fill-ups, and computes true MPG.
  static List<FuelFillUpModel> computeFillUpsWithMpg(
      List<FuelFillUpModel> rawFillUps) {
    if (rawFillUps.isEmpty) return [];

    // Sort by odometer ascending, breaking ties by date
    final sorted = List<FuelFillUpModel>.from(rawFillUps)
      ..sort((a, b) {
        final odoComp = a.odometer.compareTo(b.odometer);
        if (odoComp != 0) return odoComp;
        return a.dateTime.compareTo(b.dateTime);
      });

    final List<FuelFillUpModel> processed = [];
    double? lastFullTankOdometer;
    double accumulatedGallonsSinceLastFull = 0.0;
    double? previousOdometer;

    for (int i = 0; i < sorted.length; i++) {
      final current = sorted[i];

      // Distance from the immediately preceding record
      double? distanceSincePrev;
      if (previousOdometer != null) {
        final delta = current.odometer - previousOdometer;
        if (delta >= 0) {
          distanceSincePrev = delta;
        }
      }
      previousOdometer = current.odometer;

      double? calculatedMpg;
      double? costPerMile;

      if (current.isFullTank) {
        if (lastFullTankOdometer != null) {
          final totalIntervalMiles = current.odometer - lastFullTankOdometer;
          final totalIntervalGallons =
              accumulatedGallonsSinceLastFull + current.gallons;

          if (totalIntervalMiles > 0 && totalIntervalGallons > 0) {
            calculatedMpg = totalIntervalMiles / totalIntervalGallons;
            costPerMile = current.totalCost / totalIntervalMiles;
          }
        }
        // Reset full tank tracking
        lastFullTankOdometer = current.odometer;
        accumulatedGallonsSinceLastFull = 0.0;
      } else {
        // Partial fill-up: accumulate gallons toward the next full tank
        accumulatedGallonsSinceLastFull += current.gallons;
        calculatedMpg = null; // Partial fill-up cannot calculate standalone MPG
      }

      processed.add(
        current.copyWith(
          distanceSincePrevious: distanceSincePrev,
          calculatedMpg: calculatedMpg,
          costPerMile: costPerMile,
        ),
      );
    }

    return processed;
  }

  // --- 2. EV Charging Log Calculation Engine ---

  /// Recalculates distance and energy efficiency (kWh/100mi, $/mi) between charging sessions.
  static List<EvChargingLogModel> computeChargingLogsWithEfficiency(
      List<EvChargingLogModel> rawLogs) {
    if (rawLogs.isEmpty) return [];

    final sorted = List<EvChargingLogModel>.from(rawLogs)
      ..sort((a, b) {
        final odoComp = a.odometer.compareTo(b.odometer);
        if (odoComp != 0) return odoComp;
        return a.dateTime.compareTo(b.dateTime);
      });

    final List<EvChargingLogModel> processed = [];
    double? previousOdometer;

    for (int i = 0; i < sorted.length; i++) {
      final current = sorted[i];
      double? distSincePrev;
      double? kwhPer100;
      double? costPerMile;

      if (previousOdometer != null) {
        final delta = current.odometer - previousOdometer;
        if (delta > 0) {
          distSincePrev = delta;
          if (current.kwhAdded > 0) {
            kwhPer100 = (current.kwhAdded / delta) * 100.0;
          }
          if (current.totalCost > 0) {
            costPerMile = current.totalCost / delta;
          }
        }
      }
      previousOdometer = current.odometer;

      processed.add(
        current.copyWith(
          distanceSincePrevious: distSincePrev,
          kwhPer100Miles: kwhPer100,
          costPerMile: costPerMile,
        ),
      );
    }

    return processed;
  }

  // --- 3. Business Mileage & Tax Deduction Engine ---

  /// Validates and computes business trip deduction based on user's tax rate
  static BusinessTripModel calculateBusinessTrip({
    required BusinessTripModel trip,
    double? taxRatePerMile,
  }) {
    final miles = trip.endOdometer >= trip.startOdometer
        ? (trip.endOdometer - trip.startOdometer)
        : 0.0;

    double? deduction;
    if (trip.isDeductible && taxRatePerMile != null && taxRatePerMile > 0) {
      final effectiveMiles = miles * (trip.businessUsePercentage / 100.0);
      deduction = effectiveMiles * taxRatePerMile;
    }

    return trip.copyWith(
      businessMiles: miles,
      userRatePerMile: taxRatePerMile,
      estimatedDeduction: deduction,
    );
  }

  /// Checks if a new trip's odometer interval overlaps with existing trips for the same vehicle
  static bool hasOdometerConflict({
    required String vehicleId,
    required double startOdo,
    required double endOdo,
    required List<BusinessTripModel> existingTrips,
    String? excludeTripId,
  }) {
    for (final trip in existingTrips) {
      if (trip.vehicleId != vehicleId) continue;
      if (excludeTripId != null && trip.id == excludeTripId) continue;

      // Check interval overlap: [startA, endA] overlaps [startB, endB]
      if (startOdo < trip.endOdometer && endOdo > trip.startOdometer) {
        return true;
      }
    }
    return false;
  }

  // --- 4. Analytics & Summary Aggregators ---

  /// Computes comprehensive fuel economy analytics for a vehicle's processed fill-ups
  static FuelEconomyStats calculateFuelStats(
      List<FuelFillUpModel> processedFillUps) {
    if (processedFillUps.isEmpty) {
      return const FuelEconomyStats.empty();
    }

    double totalGallons = 0.0;
    double totalCost = 0.0;
    double totalTrackedMiles = 0.0;
    final validMpgList = <double>[];
    FuelFillUpModel? latestFillUpWithMpg;

    for (final fill in processedFillUps) {
      totalGallons += fill.gallons;
      totalCost += fill.totalCost;
      if (fill.distanceSincePrevious != null &&
          fill.distanceSincePrevious! > 0) {
        totalTrackedMiles += fill.distanceSincePrevious!;
      }
      if (fill.calculatedMpg != null && fill.calculatedMpg! > 0) {
        validMpgList.add(fill.calculatedMpg!);
        latestFillUpWithMpg = fill;
      }
    }

    final double? latestMpg = latestFillUpWithMpg?.calculatedMpg;
    final double? avgMpg = validMpgList.isNotEmpty
        ? (validMpgList.reduce((a, b) => a + b) / validMpgList.length)
        : null;
    final double? maxMpg = validMpgList.isNotEmpty
        ? validMpgList.reduce((a, b) => a > b ? a : b)
        : null;
    final double? minMpg = validMpgList.isNotEmpty
        ? validMpgList.reduce((a, b) => a < b ? a : b)
        : null;

    final double? avgCostPerMile =
        totalTrackedMiles > 0 ? (totalCost / totalTrackedMiles) : null;
    final double? avgPricePerGal =
        totalGallons > 0 ? (totalCost / totalGallons) : null;

    return FuelEconomyStats(
      totalFillUps: processedFillUps.length,
      totalGallons: totalGallons,
      totalFuelCost: totalCost,
      totalTrackedMiles: totalTrackedMiles,
      latestMpg: latestMpg,
      averageMpg: avgMpg,
      maxMpg: maxMpg,
      minMpg: minMpg,
      averageCostPerMile: avgCostPerMile,
      averagePricePerGallon: avgPricePerGal,
      hasValidMpgData: validMpgList.isNotEmpty,
    );
  }

  /// Computes EV charging statistics
  static EvChargingStats calculateEvStats(List<EvChargingLogModel> logs) {
    if (logs.isEmpty) {
      return const EvChargingStats.empty();
    }

    double totalKwh = 0.0;
    double totalCost = 0.0;
    double totalTrackedMiles = 0.0;
    final validKwh100List = <double>[];

    for (final log in logs) {
      totalKwh += log.kwhAdded;
      totalCost += log.totalCost;
      if (log.distanceSincePrevious != null && log.distanceSincePrevious! > 0) {
        totalTrackedMiles += log.distanceSincePrevious!;
      }
      if (log.kwhPer100Miles != null && log.kwhPer100Miles! > 0) {
        validKwh100List.add(log.kwhPer100Miles!);
      }
    }

    final double? avgKwhPer100 = validKwh100List.isNotEmpty
        ? (validKwh100List.reduce((a, b) => a + b) / validKwh100List.length)
        : null;
    final double? avgCostPerKwh =
        totalKwh > 0 ? (totalCost / totalKwh) : null;
    final double? avgCostPerMile =
        totalTrackedMiles > 0 ? (totalCost / totalTrackedMiles) : null;

    return EvChargingStats(
      totalSessions: logs.length,
      totalKwhAdded: totalKwh,
      totalChargingCost: totalCost,
      totalTrackedMiles: totalTrackedMiles,
      averageKwhPer100Miles: avgKwhPer100,
      averageCostPerKwh: avgCostPerKwh,
      averageCostPerMile: avgCostPerMile,
    );
  }

  /// Aggregates business trips for a tax year and vehicle
  static TaxYearMileageSummary calculateTaxYearSummary({
    required int taxYear,
    required List<BusinessTripModel> trips,
    TaxYearRateConfig? rateConfig,
    String? vehicleId,
  }) {
    final filtered = trips.where((t) {
      final matchesYear = t.dateTime.year == taxYear;
      final matchesVehicle = vehicleId == null || t.vehicleId == vehicleId;
      return matchesYear && matchesVehicle;
    }).toList();

    double totalBusinessMiles = 0.0;
    double totalPersonalMiles = 0.0;
    double totalDeduction = 0.0;
    int businessTripCount = 0;
    int personalTripCount = 0;

    final Map<BusinessTripPurpose, double> milesByPurpose = {};
    final Map<int, double> businessMilesByMonth = {}; // 1-12
    final Map<String, double> businessMilesByVehicle = {};

    for (int m = 1; m <= 12; m++) {
      businessMilesByMonth[m] = 0.0;
    }

    for (final trip in filtered) {
      if (trip.category == MileageCategory.business) {
        totalBusinessMiles += trip.businessMiles;
        businessTripCount++;

        // Deduction if rate exists
        if (rateConfig != null && rateConfig.ratePerMile > 0) {
          final effMiles =
              trip.businessMiles * (trip.businessUsePercentage / 100.0);
          totalDeduction += effMiles * rateConfig.ratePerMile;
        }

        // Breakdown by purpose
        milesByPurpose[trip.purpose] =
            (milesByPurpose[trip.purpose] ?? 0.0) + trip.businessMiles;

        // Breakdown by month
        final month = trip.dateTime.month;
        businessMilesByMonth[month] =
            (businessMilesByMonth[month] ?? 0.0) + trip.businessMiles;

        // Breakdown by vehicle
        businessMilesByVehicle[trip.vehicleId] =
            (businessMilesByVehicle[trip.vehicleId] ?? 0.0) + trip.businessMiles;
      } else if (trip.category == MileageCategory.personal) {
        totalPersonalMiles += trip.businessMiles;
        personalTripCount++;
      }
    }

    final double avgMilesPerBusinessTrip = businessTripCount > 0
        ? (totalBusinessMiles / businessTripCount)
        : 0.0;

    return TaxYearMileageSummary(
      taxYear: taxYear,
      totalBusinessMiles: totalBusinessMiles,
      totalPersonalMiles: totalPersonalMiles,
      businessTripCount: businessTripCount,
      personalTripCount: personalTripCount,
      ratePerMile: rateConfig?.ratePerMile,
      totalEstimatedDeduction:
          rateConfig != null && rateConfig.ratePerMile > 0 ? totalDeduction : null,
      averageMilesPerBusinessTrip: avgMilesPerBusinessTrip,
      milesByPurpose: milesByPurpose,
      businessMilesByMonth: businessMilesByMonth,
      businessMilesByVehicle: businessMilesByVehicle,
    );
  }
}

/// Fuel economy stats data container
class FuelEconomyStats {
  final int totalFillUps;
  final double totalGallons;
  final double totalFuelCost;
  final double totalTrackedMiles;
  final double? latestMpg;
  final double? averageMpg;
  final double? maxMpg;
  final double? minMpg;
  final double? averageCostPerMile;
  final double? averagePricePerGallon;
  final bool hasValidMpgData;

  const FuelEconomyStats({
    required this.totalFillUps,
    required this.totalGallons,
    required this.totalFuelCost,
    required this.totalTrackedMiles,
    this.latestMpg,
    this.averageMpg,
    this.maxMpg,
    this.minMpg,
    this.averageCostPerMile,
    this.averagePricePerGallon,
    required this.hasValidMpgData,
  });

  const FuelEconomyStats.empty()
      : totalFillUps = 0,
        totalGallons = 0.0,
        totalFuelCost = 0.0,
        totalTrackedMiles = 0.0,
        latestMpg = null,
        averageMpg = null,
        maxMpg = null,
        minMpg = null,
        averageCostPerMile = null,
        averagePricePerGallon = null,
        hasValidMpgData = false;
}

/// EV Charging stats data container
class EvChargingStats {
  final int totalSessions;
  final double totalKwhAdded;
  final double totalChargingCost;
  final double totalTrackedMiles;
  final double? averageKwhPer100Miles;
  final double? averageCostPerKwh;
  final double? averageCostPerMile;

  const EvChargingStats({
    required this.totalSessions,
    required this.totalKwhAdded,
    required this.totalChargingCost,
    required this.totalTrackedMiles,
    this.averageKwhPer100Miles,
    this.averageCostPerKwh,
    this.averageCostPerMile,
  });

  const EvChargingStats.empty()
      : totalSessions = 0,
        totalKwhAdded = 0.0,
        totalChargingCost = 0.0,
        totalTrackedMiles = 0.0,
        averageKwhPer100Miles = null,
        averageCostPerKwh = null,
        averageCostPerMile = null;
}

/// Tax year summary data container
class TaxYearMileageSummary {
  final int taxYear;
  final double totalBusinessMiles;
  final double totalPersonalMiles;
  final int businessTripCount;
  final int personalTripCount;
  final double? ratePerMile;
  final double? totalEstimatedDeduction;
  final double averageMilesPerBusinessTrip;
  final Map<BusinessTripPurpose, double> milesByPurpose;
  final Map<int, double> businessMilesByMonth;
  final Map<String, double> businessMilesByVehicle;

  const TaxYearMileageSummary({
    required this.taxYear,
    required this.totalBusinessMiles,
    required this.totalPersonalMiles,
    required this.businessTripCount,
    required this.personalTripCount,
    this.ratePerMile,
    this.totalEstimatedDeduction,
    required this.averageMilesPerBusinessTrip,
    required this.milesByPurpose,
    required this.businessMilesByMonth,
    required this.businessMilesByVehicle,
  });
}
