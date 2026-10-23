import 'package:flutter/material.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/services/trip_date_formatter.dart';

enum TripTimeFilter {
  today('Today'),
  yesterday('Yesterday'),
  thisWeek('This Week'),
  lastWeek('Last Week'),
  thisMonth('This Month'),
  lastMonth('Last Month'),
  last3Months('Last 3 Months'),
  last6Months('Last 6 Months'),
  thisYear('This Year'),
  lastYear('Last Year'),
  allTime('All Time'),
  custom('Custom Range');

  final String displayName;
  const TripTimeFilter(this.displayName);
}

enum TripSortOption {
  newestFirst('Newest First'),
  oldestFirst('Oldest First'),
  highestCost('Highest Cost'),
  lowestCost('Lowest Cost'),
  longestDistance('Longest Distance'),
  shortestDistance('Shortest Distance'),
  mostFrequentRoute('Most Frequent Route');

  final String displayName;
  const TripSortOption(this.displayName);
}

enum ExpenseTypeFilter {
  all('All Expenses'),
  estimatedOnly('Estimated Only'),
  withActualExpense('With Actual Logged');

  final String displayName;
  const ExpenseTypeFilter(this.displayName);
}

class MonthlyDataPoint {
  final String key; // YYYY-MM
  final String label; // "Oct 2026"
  final String shortLabel; // "Oct"
  final int year;
  final int month;
  final double totalCost;
  final double estimatedCost;
  final double actualCost;
  final double totalDistance;
  final int tripCount;

  MonthlyDataPoint({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.year,
    required this.month,
    required this.totalCost,
    required this.estimatedCost,
    required this.actualCost,
    required this.totalDistance,
    required this.tripCount,
  });

  double get avgCostPerTrip => tripCount > 0 ? totalCost / tripCount : 0.0;
  double get avgCostPerMile => totalDistance > 0 ? totalCost / totalDistance : 0.0;
}

class FuelTypeAnalytics {
  final VehicleFuelType fuelType;
  final int tripCount;
  final double totalCost;
  final double costPercentage;
  final double totalDistance;
  final double avgCostPerMile;
  final double avgFuelPrice;
  final double totalConsumption;
  final String consumptionUnit;
  final String priceUnit;

  FuelTypeAnalytics({
    required this.fuelType,
    required this.tripCount,
    required this.totalCost,
    required this.costPercentage,
    required this.totalDistance,
    required this.avgCostPerMile,
    required this.avgFuelPrice,
    required this.totalConsumption,
    required this.consumptionUnit,
    required this.priceUnit,
  });
}

class RouteFrequencyAnalytics {
  final String routeKey;
  final CityLocation fromCity;
  final CityLocation toCity;
  final int tripCount;
  final double totalDistance;
  final double totalCost;
  final List<TripModel> trips;

  RouteFrequencyAnalytics({
    required this.routeKey,
    required this.fromCity,
    required this.toCity,
    required this.tripCount,
    required this.totalDistance,
    required this.totalCost,
    required this.trips,
  });

  double get avgCostPerTrip => tripCount > 0 ? totalCost / tripCount : 0.0;
  double get avgCostPerMile => totalDistance > 0 ? totalCost / totalDistance : 0.0;
}

class CityFrequencyAnalytics {
  final String cityName;
  final String state;
  final String stateCode;
  final String displayName;
  final int tripCount;
  final double totalSpend;
  final double totalDistance;

  CityFrequencyAnalytics({
    required this.cityName,
    required this.state,
    required this.stateCode,
    required this.displayName,
    required this.tripCount,
    required this.totalSpend,
    required this.totalDistance,
  });
}

class VehicleAnalytics {
  final String vehicleName;
  final int tripCount;
  final double totalCost;
  final double totalDistance;
  final double avgEfficiency;
  final String efficiencyUnit;

  VehicleAnalytics({
    required this.vehicleName,
    required this.tripCount,
    required this.totalCost,
    required this.totalDistance,
    required this.avgEfficiency,
    required this.efficiencyUnit,
  });

  double get avgCostPerMile => totalDistance > 0 ? totalCost / totalDistance : 0.0;
}

class PeriodComparison {
  final double currentCost;
  final double previousCost;
  final double? costChangePercent;
  final double currentDistance;
  final double previousDistance;
  final double? distanceChangePercent;
  final int currentTrips;
  final int previousTrips;
  final double? tripsChangePercent;
  final bool hasPreviousData;
  final String comparisonPeriodLabel;

  PeriodComparison({
    required this.currentCost,
    required this.previousCost,
    this.costChangePercent,
    required this.currentDistance,
    required this.previousDistance,
    this.distanceChangePercent,
    required this.currentTrips,
    required this.previousTrips,
    this.tripsChangePercent,
    required this.hasPreviousData,
    required this.comparisonPeriodLabel,
  });
}

class AnalyticsInsight {
  final String title;
  final String description;
  final String type; // 'spending', 'distance', 'route', 'fuel', 'trend', 'efficiency'
  final IconData icon;
  final String? badge;

  AnalyticsInsight({
    required this.title,
    required this.description,
    required this.type,
    required this.icon,
    this.badge,
  });
}

class TripAnalyticsReport {
  final List<TripModel> filteredTrips;
  final int totalTrips;
  final double totalEstimatedCost;
  final double totalActualExpense;
  final int tripsWithActualExpenseCount;
  final double totalDistanceMiles;
  final double avgCostPerTrip;
  final double avgDistancePerTrip;
  final double avgCostPerMile;
  final double avgFuelCostPerMile;
  final double? avgDurationMinutes;
  final TripModel? longestTrip;
  final TripModel? shortestTrip;
  final TripModel? mostExpensiveTrip;
  final TripModel? leastExpensiveTrip;
  final CityFrequencyAnalytics? mostFrequentDestination;
  final CityFrequencyAnalytics? mostFrequentOrigin;
  final RouteFrequencyAnalytics? mostFrequentRoute;
  final List<MonthlyDataPoint> monthlyTrend;
  final Map<int, int> weeklyDayActivity; // 1 = Mon ... 7 = Sun
  final List<FuelTypeAnalytics> fuelBreakdown;
  final List<CityFrequencyAnalytics> topDestinations;
  final List<CityFrequencyAnalytics> topOrigins;
  final List<RouteFrequencyAnalytics> popularRoutes;
  final List<VehicleAnalytics> vehicleBreakdown;
  final PeriodComparison periodComparison;
  final List<AnalyticsInsight> insights;

  TripAnalyticsReport({
    required this.filteredTrips,
    required this.totalTrips,
    required this.totalEstimatedCost,
    required this.totalActualExpense,
    required this.tripsWithActualExpenseCount,
    required this.totalDistanceMiles,
    required this.avgCostPerTrip,
    required this.avgDistancePerTrip,
    required this.avgCostPerMile,
    required this.avgFuelCostPerMile,
    this.avgDurationMinutes,
    this.longestTrip,
    this.shortestTrip,
    this.mostExpensiveTrip,
    this.leastExpensiveTrip,
    this.mostFrequentDestination,
    this.mostFrequentOrigin,
    this.mostFrequentRoute,
    required this.monthlyTrend,
    required this.weeklyDayActivity,
    required this.fuelBreakdown,
    required this.topDestinations,
    required this.topOrigins,
    required this.popularRoutes,
    required this.vehicleBreakdown,
    required this.periodComparison,
    required this.insights,
  });

  bool get isEmpty => totalTrips == 0;
  bool get hasActualExpenses => tripsWithActualExpenseCount > 0;
}

/// Core analytical calculation engine
class TripAnalyticsService {
  /// Computes a comprehensive analytical report from a list of trips with given filters
  static TripAnalyticsReport generateReport({
    required List<TripModel> allTrips,
    TripTimeFilter timeFilter = TripTimeFilter.allTime,
    DateTime? customStartDate,
    DateTime? customEndDate,
    VehicleFuelType? fuelTypeFilter,
    String? vehicleFilter,
    String? originCityFilter,
    String? destinationCityFilter,
    double? minCostFilter,
    double? maxCostFilter,
    double? minDistanceFilter,
    double? maxDistanceFilter,
    ExpenseTypeFilter expenseTypeFilter = ExpenseTypeFilter.all,
    String? searchQuery,
    TripSortOption sortOption = TripSortOption.newestFirst,
    String? userTimezone,
  }) {
    // 1. Calculate Date Range Bounds
    final dateRange = getDateRangeBounds(
      filter: timeFilter,
      customStart: customStartDate,
      customEnd: customEndDate,
      timeZone: userTimezone,
    );

    // 2. Filter Trips
    final filtered = allTrips.where((trip) {
      // Date filter based on trip creation timestamp
      if (dateRange != null) {
        if (trip.createdAt.isBefore(dateRange.start) ||
            trip.createdAt.isAfter(dateRange.end)) {
          return false;
        }
      }

      // Fuel type filter
      if (fuelTypeFilter != null && trip.fuelType != fuelTypeFilter) {
        return false;
      }

      // Vehicle filter
      if (vehicleFilter != null && vehicleFilter.isNotEmpty) {
        if (trip.vehicleName == null ||
            trip.vehicleName!.toLowerCase() != vehicleFilter.toLowerCase()) {
          return false;
        }
      }

      // Origin City filter
      if (originCityFilter != null && originCityFilter.isNotEmpty) {
        if (!trip.fromCity.name
            .toLowerCase()
            .contains(originCityFilter.toLowerCase())) {
          return false;
        }
      }

      // Destination City filter
      if (destinationCityFilter != null && destinationCityFilter.isNotEmpty) {
        if (!trip.toCity.name
            .toLowerCase()
            .contains(destinationCityFilter.toLowerCase())) {
          return false;
        }
      }

      // Cost range filter (uses estimated total cost)
      if (minCostFilter != null && trip.totalTripCost < minCostFilter) {
        return false;
      }
      if (maxCostFilter != null && trip.totalTripCost > maxCostFilter) {
        return false;
      }

      // Distance range filter
      if (minDistanceFilter != null &&
          trip.effectiveDistanceMiles < minDistanceFilter) {
        return false;
      }
      if (maxDistanceFilter != null &&
          trip.effectiveDistanceMiles > maxDistanceFilter) {
        return false;
      }

      // Expense type filter
      if (expenseTypeFilter == ExpenseTypeFilter.withActualExpense &&
          !trip.hasActualExpense) {
        return false;
      }
      if (expenseTypeFilter == ExpenseTypeFilter.estimatedOnly &&
          trip.hasActualExpense) {
        return false;
      }

      // Search Query filter
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final query = searchQuery.trim().toLowerCase();
        final matchesTitle = trip.title.toLowerCase().contains(query);
        final matchesFrom = trip.fromCity.displayName.toLowerCase().contains(query) ||
            trip.fromCity.name.toLowerCase().contains(query);
        final matchesTo = trip.toCity.displayName.toLowerCase().contains(query) ||
            trip.toCity.name.toLowerCase().contains(query);
        final matchesVehicle = (trip.vehicleName ?? '').toLowerCase().contains(query);

        if (!matchesTitle && !matchesFrom && !matchesTo && !matchesVehicle) {
          return false;
        }
      }

      return true;
    }).toList();

    // 3. Sort Filtered Trips
    _sortTrips(filtered, sortOption);

    // 4. Compute Totals & Averages
    final totalTrips = filtered.length;
    double totalEstimatedCost = 0.0;
    double totalActualExpense = 0.0;
    int tripsWithActualCount = 0;
    double totalDistanceMiles = 0.0;
    double totalFuelCost = 0.0;
    int totalDurationMinutes = 0;
    int durationCount = 0;

    TripModel? longestTrip;
    TripModel? shortestTrip;
    TripModel? mostExpensiveTrip;
    TripModel? leastExpensiveTrip;

    for (final trip in filtered) {
      if (!trip.totalTripCost.isNaN && !trip.totalTripCost.isInfinite) {
        totalEstimatedCost += trip.totalTripCost;
      }
      if (trip.hasActualExpense) {
        tripsWithActualCount++;
        totalActualExpense += trip.actualExpense!;
      }
      if (!trip.effectiveDistanceMiles.isNaN &&
          !trip.effectiveDistanceMiles.isInfinite) {
        totalDistanceMiles += trip.effectiveDistanceMiles;
      }
      if (!trip.fuelCost.isNaN && !trip.fuelCost.isInfinite) {
        totalFuelCost += trip.fuelCost;
      }
      if (trip.tripDurationMinutes != null && trip.tripDurationMinutes! > 0) {
        totalDurationMinutes += trip.tripDurationMinutes!;
        durationCount++;
      }

      // Extremes tracking
      if (longestTrip == null ||
          trip.effectiveDistanceMiles > longestTrip.effectiveDistanceMiles) {
        longestTrip = trip;
      }
      if (shortestTrip == null ||
          trip.effectiveDistanceMiles < shortestTrip.effectiveDistanceMiles) {
        shortestTrip = trip;
      }
      if (mostExpensiveTrip == null ||
          trip.totalTripCost > mostExpensiveTrip.totalTripCost) {
        mostExpensiveTrip = trip;
      }
      if (leastExpensiveTrip == null ||
          trip.totalTripCost < leastExpensiveTrip.totalTripCost) {
        leastExpensiveTrip = trip;
      }
    }

    final avgCostPerTrip = totalTrips > 0 ? totalEstimatedCost / totalTrips : 0.0;
    final avgDistancePerTrip =
        totalTrips > 0 ? totalDistanceMiles / totalTrips : 0.0;
    final avgCostPerMile =
        totalDistanceMiles > 0 ? totalEstimatedCost / totalDistanceMiles : 0.0;
    final avgFuelCostPerMile =
        totalDistanceMiles > 0 ? totalFuelCost / totalDistanceMiles : 0.0;
    final avgDurationMinutes =
        durationCount > 0 ? totalDurationMinutes / durationCount : null;

    // 5. Monthly Trend
    final monthlyTrend = _computeMonthlyTrend(filtered);

    // 6. Weekly Activity (Day of Week 1=Mon, 7=Sun)
    final weeklyActivity = _computeWeeklyActivity(filtered);

    // 7. Fuel Breakdown
    final fuelBreakdown = _computeFuelBreakdown(filtered, totalEstimatedCost);

    // 8. Origins & Destinations Analytics
    final topOrigins = _computeCityAnalytics(filtered, isOrigin: true);
    final topDestinations = _computeCityAnalytics(filtered, isOrigin: false);
    final popularRoutes = _computePopularRoutes(filtered);

    final mostFrequentOrigin = topOrigins.isNotEmpty ? topOrigins.first : null;
    final mostFrequentDestination =
        topDestinations.isNotEmpty ? topDestinations.first : null;
    final mostFrequentRoute = popularRoutes.isNotEmpty ? popularRoutes.first : null;

    // 9. Vehicle Breakdown
    final vehicleBreakdown = _computeVehicleBreakdown(filtered);

    // 10. Period Comparisons
    final periodComparison = _computePeriodComparison(
      allTrips: allTrips,
      currentFilter: timeFilter,
      currentCost: totalEstimatedCost,
      currentDistance: totalDistanceMiles,
      currentTrips: totalTrips,
      userTimezone: userTimezone,
    );

    // 11. Rule-Based Insights
    final insights = _generateRuleBasedInsights(
      filtered: filtered,
      monthlyTrend: monthlyTrend,
      popularRoutes: popularRoutes,
      fuelBreakdown: fuelBreakdown,
      periodComparison: periodComparison,
      avgCostPerMile: avgCostPerMile,
      totalDistanceMiles: totalDistanceMiles,
    );

    return TripAnalyticsReport(
      filteredTrips: filtered,
      totalTrips: totalTrips,
      totalEstimatedCost: totalEstimatedCost,
      totalActualExpense: totalActualExpense,
      tripsWithActualExpenseCount: tripsWithActualCount,
      totalDistanceMiles: totalDistanceMiles,
      avgCostPerTrip: avgCostPerTrip,
      avgDistancePerTrip: avgDistancePerTrip,
      avgCostPerMile: avgCostPerMile,
      avgFuelCostPerMile: avgFuelCostPerMile,
      avgDurationMinutes: avgDurationMinutes,
      longestTrip: longestTrip,
      shortestTrip: shortestTrip,
      mostExpensiveTrip: mostExpensiveTrip,
      leastExpensiveTrip: leastExpensiveTrip,
      mostFrequentDestination: mostFrequentDestination,
      mostFrequentOrigin: mostFrequentOrigin,
      mostFrequentRoute: mostFrequentRoute,
      monthlyTrend: monthlyTrend,
      weeklyDayActivity: weeklyActivity,
      fuelBreakdown: fuelBreakdown,
      topDestinations: topDestinations,
      topOrigins: topOrigins,
      popularRoutes: popularRoutes,
      vehicleBreakdown: vehicleBreakdown,
      periodComparison: periodComparison,
      insights: insights,
    );
  }

  /// Calculates DateTime bounds for a selected [TripTimeFilter]
  static DateTimeRange? getDateRangeBounds({
    required TripTimeFilter filter,
    DateTime? customStart,
    DateTime? customEnd,
    String? timeZone,
  }) {
    final now = DateTime.now();

    switch (filter) {
      case TripTimeFilter.allTime:
        return null;

      case TripTimeFilter.today:
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(now, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(yesterday, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(yesterday, timeZoneName: timeZone),
        );

      case TripTimeFilter.thisWeek:
        // Week starting Monday (1)
        final diffToMonday = now.weekday - 1;
        final monday = now.subtract(Duration(days: diffToMonday));
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(monday, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.lastWeek:
        final diffToMonday = now.weekday - 1;
        final lastMonday = now.subtract(Duration(days: diffToMonday + 7));
        final lastSunday = lastMonday.add(const Duration(days: 6));
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(lastMonday, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(lastSunday, timeZoneName: timeZone),
        );

      case TripTimeFilter.thisMonth:
        final startOfMonth = DateTime(now.year, now.month, 1);
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(startOfMonth, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.lastMonth:
        final prevMonthYear = now.month == 1 ? now.year - 1 : now.year;
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final startOfPrevMonth = DateTime(prevMonthYear, prevMonth, 1);
        final endOfPrevMonth = DateTime(now.year, now.month, 0); // 0th day = last day of prev month
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(startOfPrevMonth, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(endOfPrevMonth, timeZoneName: timeZone),
        );

      case TripTimeFilter.last3Months:
        final threeMonthsAgo = DateTime(now.year, now.month - 3, 1);
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(threeMonthsAgo, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.last6Months:
        final sixMonthsAgo = DateTime(now.year, now.month - 6, 1);
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(sixMonthsAgo, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.thisYear:
        final startOfYear = DateTime(now.year, 1, 1);
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(startOfYear, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(now, timeZoneName: timeZone),
        );

      case TripTimeFilter.lastYear:
        final startOfLastYear = DateTime(now.year - 1, 1, 1);
        final endOfLastYear = DateTime(now.year - 1, 12, 31);
        return DateTimeRange(
          start: TripDateFormatter.startOfDay(startOfLastYear, timeZoneName: timeZone),
          end: TripDateFormatter.endOfDay(endOfLastYear, timeZoneName: timeZone),
        );

      case TripTimeFilter.custom:
        if (customStart == null && customEnd == null) return null;
        final start = customStart != null
            ? TripDateFormatter.startOfDay(customStart, timeZoneName: timeZone)
            : DateTime(2000, 1, 1);
        final end = customEnd != null
            ? TripDateFormatter.endOfDay(customEnd, timeZoneName: timeZone)
            : TripDateFormatter.endOfDay(DateTime.now(), timeZoneName: timeZone);
        return DateTimeRange(start: start, end: end);
    }
  }

  static void _sortTrips(List<TripModel> trips, TripSortOption option) {
    switch (option) {
      case TripSortOption.newestFirst:
        trips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case TripSortOption.oldestFirst:
        trips.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case TripSortOption.highestCost:
        trips.sort((a, b) => b.totalTripCost.compareTo(a.totalTripCost));
        break;
      case TripSortOption.lowestCost:
        trips.sort((a, b) => a.totalTripCost.compareTo(b.totalTripCost));
        break;
      case TripSortOption.longestDistance:
        trips.sort((a, b) =>
            b.effectiveDistanceMiles.compareTo(a.effectiveDistanceMiles));
        break;
      case TripSortOption.shortestDistance:
        trips.sort((a, b) =>
            a.effectiveDistanceMiles.compareTo(b.effectiveDistanceMiles));
        break;
      case TripSortOption.mostFrequentRoute:
        // Group by routeKey count
        final routeCounts = <String, int>{};
        for (final t in trips) {
          routeCounts[t.routeKey] = (routeCounts[t.routeKey] ?? 0) + 1;
        }
        trips.sort((a, b) {
          final countA = routeCounts[a.routeKey] ?? 0;
          final countB = routeCounts[b.routeKey] ?? 0;
          if (countB != countA) return countB.compareTo(countA);
          return b.createdAt.compareTo(a.createdAt);
        });
        break;
    }
  }

  static List<MonthlyDataPoint> _computeMonthlyTrend(List<TripModel> trips) {
    if (trips.isEmpty) return [];

    final Map<String, List<TripModel>> monthMap = {};

    for (final trip in trips) {
      final key =
          '${trip.createdAt.year}-${trip.createdAt.month.toString().padLeft(2, '0')}';
      monthMap.putIfAbsent(key, () => []).add(trip);
    }

    // Sort keys chronologically
    final sortedKeys = monthMap.keys.toList()..sort();

    final List<MonthlyDataPoint> result = [];
    for (final key in sortedKeys) {
      final parts = key.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final monthTrips = monthMap[key]!;

      double totalCost = 0.0;
      double estimatedCost = 0.0;
      double actualCost = 0.0;
      double totalDistance = 0.0;

      for (final t in monthTrips) {
        totalCost += t.totalTripCost;
        estimatedCost += t.totalTripCost;
        if (t.hasActualExpense) actualCost += t.actualExpense!;
        totalDistance += t.effectiveDistanceMiles;
      }

      final dateSample = DateTime(year, month, 1);
      final label = TripDateFormatter.formatMonthYear(dateSample);
      final shortLabel = TripDateFormatter.formatMonthShort(dateSample);

      result.add(MonthlyDataPoint(
        key: key,
        label: label,
        shortLabel: shortLabel,
        year: year,
        month: month,
        totalCost: totalCost,
        estimatedCost: estimatedCost,
        actualCost: actualCost,
        totalDistance: totalDistance,
        tripCount: monthTrips.length,
      ));
    }

    return result;
  }

  static Map<int, int> _computeWeeklyActivity(List<TripModel> trips) {
    final Map<int, int> activity = {
      1: 0, // Mon
      2: 0, // Tue
      3: 0, // Wed
      4: 0, // Thu
      5: 0, // Fri
      6: 0, // Sat
      7: 0, // Sun
    };

    for (final trip in trips) {
      final day = trip.createdAt.weekday;
      activity[day] = (activity[day] ?? 0) + 1;
    }

    return activity;
  }

  static List<FuelTypeAnalytics> _computeFuelBreakdown(
    List<TripModel> trips,
    double totalAllCost,
  ) {
    final Map<VehicleFuelType, List<TripModel>> grouped = {};
    for (final fuel in VehicleFuelType.values) {
      grouped[fuel] = [];
    }

    for (final trip in trips) {
      grouped[trip.fuelType]?.add(trip);
    }

    final List<FuelTypeAnalytics> result = [];

    for (final fuel in VehicleFuelType.values) {
      final list = grouped[fuel]!;
      if (list.isEmpty) continue;

      double cost = 0.0;
      double distance = 0.0;
      double priceSum = 0.0;
      double consumption = 0.0;

      for (final t in list) {
        cost += t.totalTripCost;
        distance += t.effectiveDistanceMiles;
        priceSum += t.fuelPrice;
        consumption += t.energyNeeded;
      }

      final percentage = totalAllCost > 0 ? (cost / totalAllCost) * 100 : 0.0;
      final avgPrice = list.isNotEmpty ? priceSum / list.length : 0.0;
      final avgCostPerMile = distance > 0 ? cost / distance : 0.0;

      result.add(FuelTypeAnalytics(
        fuelType: fuel,
        tripCount: list.length,
        totalCost: cost,
        costPercentage: percentage,
        totalDistance: distance,
        avgCostPerMile: avgCostPerMile,
        avgFuelPrice: avgPrice,
        totalConsumption: consumption,
        consumptionUnit: fuel.consumptionUnitName,
        priceUnit: fuel.priceUnit,
      ));
    }

    // Sort by highest total cost first
    result.sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return result;
  }

  static List<CityFrequencyAnalytics> _computeCityAnalytics(
    List<TripModel> trips, {
    required bool isOrigin,
  }) {
    final Map<String, List<TripModel>> cityMap = {};

    for (final trip in trips) {
      final city = isOrigin ? trip.fromCity : trip.toCity;
      final key = city.displayName;
      cityMap.putIfAbsent(key, () => []).add(trip);
    }

    final List<CityFrequencyAnalytics> list = [];

    cityMap.forEach((displayName, tripList) {
      final city = isOrigin ? tripList.first.fromCity : tripList.first.toCity;
      double totalSpend = 0.0;
      double totalDistance = 0.0;

      for (final t in tripList) {
        totalSpend += t.totalTripCost;
        totalDistance += t.effectiveDistanceMiles;
      }

      list.add(CityFrequencyAnalytics(
        cityName: city.name,
        state: city.state,
        stateCode: city.stateCode,
        displayName: displayName,
        tripCount: tripList.length,
        totalSpend: totalSpend,
        totalDistance: totalDistance,
      ));
    });

    list.sort((a, b) => b.tripCount.compareTo(a.tripCount));
    return list;
  }

  static List<RouteFrequencyAnalytics> _computePopularRoutes(
    List<TripModel> trips,
  ) {
    final Map<String, List<TripModel>> routeMap = {};

    for (final trip in trips) {
      final key = trip.routeKey;
      routeMap.putIfAbsent(key, () => []).add(trip);
    }

    final List<RouteFrequencyAnalytics> list = [];

    routeMap.forEach((routeKey, tripList) {
      double totalDistance = 0.0;
      double totalCost = 0.0;

      for (final t in tripList) {
        totalDistance += t.effectiveDistanceMiles;
        totalCost += t.totalTripCost;
      }

      list.add(RouteFrequencyAnalytics(
        routeKey: routeKey,
        fromCity: tripList.first.fromCity,
        toCity: tripList.first.toCity,
        tripCount: tripList.length,
        totalDistance: totalDistance,
        totalCost: totalCost,
        trips: tripList,
      ));
    });

    list.sort((a, b) => b.tripCount.compareTo(a.tripCount));
    return list;
  }

  static List<VehicleAnalytics> _computeVehicleBreakdown(List<TripModel> trips) {
    final Map<String, List<TripModel>> vehicleMap = {};

    for (final trip in trips) {
      final name = (trip.vehicleName != null && trip.vehicleName!.trim().isNotEmpty)
          ? trip.vehicleName!.trim()
          : 'Default Vehicle';
      vehicleMap.putIfAbsent(name, () => []).add(trip);
    }

    final List<VehicleAnalytics> result = [];

    vehicleMap.forEach((name, tripList) {
      double totalCost = 0.0;
      double totalDist = 0.0;
      double totalEfficiency = 0.0;
      String unit = tripList.first.fuelType.efficiencyUnit;

      for (final t in tripList) {
        totalCost += t.totalTripCost;
        totalDist += t.effectiveDistanceMiles;
        totalEfficiency += t.fuelEfficiency;
      }

      final avgEfficiency = tripList.isNotEmpty ? totalEfficiency / tripList.length : 0.0;

      result.add(VehicleAnalytics(
        vehicleName: name,
        tripCount: tripList.length,
        totalCost: totalCost,
        totalDistance: totalDist,
        avgEfficiency: avgEfficiency,
        efficiencyUnit: unit,
      ));
    });

    result.sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return result;
  }

  static PeriodComparison _computePeriodComparison({
    required List<TripModel> allTrips,
    required TripTimeFilter currentFilter,
    required double currentCost,
    required double currentDistance,
    required int currentTrips,
    String? userTimezone,
  }) {
    TripTimeFilter? previousFilter;
    String label = 'Previous Period';

    if (currentFilter == TripTimeFilter.thisMonth) {
      previousFilter = TripTimeFilter.lastMonth;
      label = 'vs Last Month';
    } else if (currentFilter == TripTimeFilter.thisYear) {
      previousFilter = TripTimeFilter.lastYear;
      label = 'vs Last Year';
    } else if (currentFilter == TripTimeFilter.thisWeek) {
      previousFilter = TripTimeFilter.lastWeek;
      label = 'vs Last Week';
    } else if (currentFilter == TripTimeFilter.today) {
      previousFilter = TripTimeFilter.yesterday;
      label = 'vs Yesterday';
    } else {
      // For All Time or custom, compare against previous month
      previousFilter = TripTimeFilter.lastMonth;
      label = 'vs Prior Month';
    }

    final prevRange = getDateRangeBounds(
      filter: previousFilter,
      timeZone: userTimezone,
    );

    if (prevRange == null) {
      return PeriodComparison(
        currentCost: currentCost,
        previousCost: 0.0,
        currentDistance: currentDistance,
        previousDistance: 0.0,
        currentTrips: currentTrips,
        previousTrips: 0,
        hasPreviousData: false,
        comparisonPeriodLabel: label,
      );
    }

    double prevCost = 0.0;
    double prevDistance = 0.0;
    int prevTripsCount = 0;

    for (final trip in allTrips) {
      if (!trip.createdAt.isBefore(prevRange.start) &&
          !trip.createdAt.isAfter(prevRange.end)) {
        prevCost += trip.totalTripCost;
        prevDistance += trip.effectiveDistanceMiles;
        prevTripsCount++;
      }
    }

    final hasData = prevTripsCount > 0;
    final costDiff = hasData && prevCost > 0
        ? ((currentCost - prevCost) / prevCost) * 100
        : null;
    final distDiff = hasData && prevDistance > 0
        ? ((currentDistance - prevDistance) / prevDistance) * 100
        : null;
    final tripsDiff = hasData && prevTripsCount > 0
        ? ((currentTrips - prevTripsCount) / prevTripsCount) * 100
        : null;

    return PeriodComparison(
      currentCost: currentCost,
      previousCost: prevCost,
      costChangePercent: costDiff,
      currentDistance: currentDistance,
      previousDistance: prevDistance,
      distanceChangePercent: distDiff,
      currentTrips: currentTrips,
      previousTrips: prevTripsCount,
      tripsChangePercent: tripsDiff,
      hasPreviousData: hasData,
      comparisonPeriodLabel: label,
    );
  }

  static List<AnalyticsInsight> _generateRuleBasedInsights({
    required List<TripModel> filtered,
    required List<MonthlyDataPoint> monthlyTrend,
    required List<RouteFrequencyAnalytics> popularRoutes,
    required List<FuelTypeAnalytics> fuelBreakdown,
    required PeriodComparison periodComparison,
    required double avgCostPerMile,
    required double totalDistanceMiles,
  }) {
    if (filtered.isEmpty) {
      return [
        AnalyticsInsight(
          title: 'No Trip Data',
          description: 'No trips were recorded for the selected filter criteria.',
          type: 'general',
          icon: Icons.info_outline_rounded,
        ),
      ];
    }

    final List<AnalyticsInsight> insights = [];

    // 1. Peak Expense Month
    if (monthlyTrend.length >= 2) {
      MonthlyDataPoint? maxMonth;
      for (final m in monthlyTrend) {
        if (maxMonth == null || m.totalCost > maxMonth.totalCost) {
          maxMonth = m;
        }
      }
      if (maxMonth != null && maxMonth.totalCost > 0) {
        insights.add(AnalyticsInsight(
          title: 'Highest Spending Month',
          description:
              '${maxMonth.label} had your peak travel expense of ${TripDateFormatter.formatCurrency(maxMonth.totalCost)} across ${maxMonth.tripCount} ${maxMonth.tripCount == 1 ? "trip" : "trips"}.',
          type: 'spending',
          icon: Icons.monetization_on_outlined,
          badge: 'Peak Cost',
        ));
      }
    }

    // 2. Greatest Travel Distance Month
    if (monthlyTrend.length >= 2) {
      MonthlyDataPoint? maxDistMonth;
      for (final m in monthlyTrend) {
        if (maxDistMonth == null || m.totalDistance > maxDistMonth.totalDistance) {
          maxDistMonth = m;
        }
      }
      if (maxDistMonth != null && maxDistMonth.totalDistance > 0) {
        insights.add(AnalyticsInsight(
          title: 'Greatest Travel Distance',
          description:
              'You recorded your highest travel mileage in ${maxDistMonth.label}, logging ${TripDateFormatter.formatDistance(maxDistMonth.totalDistance)}.',
          type: 'distance',
          icon: Icons.straighten_rounded,
          badge: 'Peak Mileage',
        ));
      }
    }

    // 3. Most Frequently Traveled Route
    if (popularRoutes.isNotEmpty && popularRoutes.first.tripCount > 1) {
      final topRoute = popularRoutes.first;
      insights.add(AnalyticsInsight(
        title: 'Most Traveled Corridor',
        description:
            '${topRoute.routeKey} was traveled ${topRoute.tripCount} times, with an average estimated cost of ${TripDateFormatter.formatCurrency(topRoute.avgCostPerTrip)} per trip.',
        type: 'route',
        icon: Icons.alt_route_rounded,
        badge: '${topRoute.tripCount}x Traveled',
      ));
    }

    // 4. Dominant Fuel Expense
    if (fuelBreakdown.isNotEmpty && fuelBreakdown.first.totalCost > 0) {
      final topFuel = fuelBreakdown.first;
      insights.add(AnalyticsInsight(
        title: 'Primary Energy Expense',
        description:
            '${topFuel.fuelType.displayName} accounts for ${topFuel.costPercentage.toStringAsFixed(1)}% (${TripDateFormatter.formatCurrency(topFuel.totalCost)}) of your filtered travel expenses.',
        type: 'fuel',
        icon: topFuel.fuelType == VehicleFuelType.ev
            ? Icons.electric_bolt_rounded
            : Icons.local_gas_station_rounded,
        badge: '${topFuel.costPercentage.toStringAsFixed(0)}% Share',
      ));
    }

    // 5. Cost Per Mile Efficiency
    if (avgCostPerMile > 0 && totalDistanceMiles > 0) {
      insights.add(AnalyticsInsight(
        title: 'Travel Cost Efficiency',
        description:
            'Your fleet average travel expense is ${TripDateFormatter.formatCurrency(avgCostPerMile)} per mile across ${TripDateFormatter.formatDistance(totalDistanceMiles)} traveled.',
        type: 'efficiency',
        icon: Icons.speed_rounded,
        badge: '${TripDateFormatter.formatCurrency(avgCostPerMile)}/mi',
      ));
    }

    // 6. Period Trend Comparison
    if (periodComparison.hasPreviousData &&
        periodComparison.costChangePercent != null) {
      final pct = periodComparison.costChangePercent!;
      final isUp = pct > 0;
      final sign = isUp ? '+' : '';
      insights.add(AnalyticsInsight(
        title: 'Spending Trend',
        description:
            'Total expenses are $sign${pct.toStringAsFixed(1)}% compared to ${periodComparison.comparisonPeriodLabel} (${TripDateFormatter.formatCurrency(periodComparison.currentCost)} vs ${TripDateFormatter.formatCurrency(periodComparison.previousCost)}).',
        type: 'trend',
        icon: isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
        badge: '$sign${pct.toStringAsFixed(1)}%',
      ));
    }

    // Fallback if few trips
    if (insights.length < 2 && filtered.isNotEmpty) {
      final first = filtered.first;
      insights.add(AnalyticsInsight(
        title: 'Recent Activity',
        description:
            'Last recorded trip was "${first.title}" on ${TripDateFormatter.formatTripDate(first.createdAt)} (${TripDateFormatter.formatDistance(first.effectiveDistanceMiles)}).',
        type: 'general',
        icon: Icons.history_rounded,
      ));
    }

    return insights;
  }
}
