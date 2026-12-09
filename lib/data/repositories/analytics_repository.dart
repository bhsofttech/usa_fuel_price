import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';

class AnalyticsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Computes Fuel Economy (MPG, KM/L, L/100km) using full-to-full tank segments
  /// from existing Phase 1 `fuel_records` without duplicating any fuel logs.
  Future<Map<String, dynamic>> getFuelEconomyAnalytics({
    String? vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('fuel_date >= ?');
      args.add(startDate);
    }
    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('fuel_date <= ?');
      args.add(endDate);
    }

    final fuels = await db.query(
      DatabaseTables.fuelRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'vehicle_id ASC, odometer ASC, fuel_date ASC',
    );

    double totalFuelQty = 0.0;
    double totalFuelCost = 0.0;
    double totalDistance = 0.0;
    final mpgSegments = <double>[];
    final kmlSegments = <double>[];
    final l100KmSegments = <double>[];
    final evMiPerKwhSegments = <double>[];
    final monthlyFuelMap = <String, double>{};
    final priceTrend = <Map<String, dynamic>>[];
    final isKmOdo = AppFormatters.distanceUnit == 'km';

    // Group by vehicle to avoid mixing odometers across vehicles
    final byVehicle = <String, List<Map<String, dynamic>>>{};
    for (final f in fuels) {
      final vId = f['vehicle_id'] as String;
      byVehicle.putIfAbsent(vId, () => []).add(f);

      final qty = (f['fuel_quantity'] as num).toDouble();
      final cost = (f['total_cost'] as num).toDouble();
      final date = f['fuel_date'] as String;
      final unitPrice = (f['price_per_unit'] as num).toDouble();

      totalFuelQty += qty;
      totalFuelCost += cost;
      final monthKey = date.length >= 7 ? date.substring(0, 7) : date;
      monthlyFuelMap[monthKey] = (monthlyFuelMap[monthKey] ?? 0.0) + cost;
      priceTrend.add({'date': date, 'price': unitPrice});
    }

    for (final vRecords in byVehicle.values) {
      if (vRecords.length >= 2) {
        final firstOdo = (vRecords.first['odometer'] as num).toDouble();
        final lastOdo = (vRecords.last['odometer'] as num).toDouble();
        if (lastOdo > firstOdo) {
          totalDistance += (lastOdo - firstOdo);
        }
      }

      // Full-to-full segment calculation (accumulates partial tanks between full tanks)
      double? lastFullOdo;
      double pendingFuelLiters = 0.0;
      double pendingFuelGallons = 0.0;
      double? lastEvFullOdo;
      double pendingKwh = 0.0;

      for (final f in vRecords) {
        final odo = (f['odometer'] as num).toDouble();
        final qty = (f['fuel_quantity'] as num).toDouble();
        final unit = (f['fuel_unit'] as String?) ?? 'US Gallons';
        final isFull = (f['is_full_tank'] as int?) == 1;

        if (unit == 'kWh') {
          if (lastEvFullOdo == null) {
            if (isFull) lastEvFullOdo = odo;
            continue;
          }
          pendingKwh += qty;
          if (isFull && odo > lastEvFullOdo && pendingKwh > 0) {
            final dist = odo - lastEvFullOdo;
            final distMiles = isKmOdo ? (dist / 1.60934) : dist;
            evMiPerKwhSegments.add(distMiles / pendingKwh);
            lastEvFullOdo = odo;
            pendingKwh = 0.0;
          }
          continue;
        }

        double liters;
        double usGallons;
        if (unit == 'US Gallons') {
          usGallons = qty;
          liters = qty * 3.78541;
        } else if (unit == 'Imperial Gallons') {
          liters = qty * 4.54609;
          usGallons = liters / 3.78541;
        } else {
          liters = qty;
          usGallons = qty / 3.78541;
        }

        if (lastFullOdo == null) {
          if (isFull) {
            lastFullOdo = odo;
          }
          continue;
        }

        pendingFuelLiters += liters;
        pendingFuelGallons += usGallons;

        if (isFull && odo > lastFullOdo && pendingFuelGallons > 0 && pendingFuelLiters > 0) {
          final dist = odo - lastFullOdo;
          final distMiles = isKmOdo ? (dist / 1.60934) : dist;
          final distKm = isKmOdo ? dist : (dist * 1.60934);
          mpgSegments.add(distMiles / pendingFuelGallons);
          final kml = distKm / pendingFuelLiters;
          kmlSegments.add(kml);
          if (kml > 0) l100KmSegments.add(100.0 / kml);
          lastFullOdo = odo;
          pendingFuelLiters = 0.0;
          pendingFuelGallons = 0.0;
        }
      }
    }

    final avgMpg = mpgSegments.isNotEmpty
        ? mpgSegments.reduce((a, b) => a + b) / mpgSegments.length
        : 0.0;
    final bestMpg = mpgSegments.isNotEmpty ? mpgSegments.reduce((a, b) => a > b ? a : b) : 0.0;
    final lowestMpg = mpgSegments.isNotEmpty ? mpgSegments.reduce((a, b) => a < b ? a : b) : 0.0;
    final avgKml = kmlSegments.isNotEmpty
        ? kmlSegments.reduce((a, b) => a + b) / kmlSegments.length
        : 0.0;
    final bestKml = kmlSegments.isNotEmpty ? kmlSegments.reduce((a, b) => a > b ? a : b) : 0.0;
    final lowestKml = kmlSegments.isNotEmpty ? kmlSegments.reduce((a, b) => a < b ? a : b) : 0.0;
    final lPer100Km = avgKml > 0 ? 100.0 / avgKml : 0.0;
    final bestL100Km = l100KmSegments.isNotEmpty ? l100KmSegments.reduce((a, b) => a < b ? a : b) : 0.0;
    final lowestL100Km = l100KmSegments.isNotEmpty ? l100KmSegments.reduce((a, b) => a > b ? a : b) : 0.0;
    final avgPrice = totalFuelQty > 0 ? totalFuelCost / totalFuelQty : 0.0;
    final fuelCostPerDistance = totalDistance > 0 ? totalFuelCost / totalDistance : 0.0;

    return {
      'recordCount': fuels.length,
      'fullSegmentCount': mpgSegments.length,
      'totalFuelQty': totalFuelQty,
      'totalFuelCost': totalFuelCost,
      'totalDistance': totalDistance,
      'avgMpg': avgMpg,
      'bestMpg': bestMpg,
      'lowestMpg': lowestMpg,
      'avgKml': avgKml,
      'bestKml': bestKml,
      'lowestKml': lowestKml,
      'lPer100Km': lPer100Km,
      'bestL100Km': bestL100Km,
      'lowestL100Km': lowestL100Km,
      'avgPrice': avgPrice,
      'fuelCostPerDistance': fuelCostPerDistance,
      'monthlyFuelMap': monthlyFuelMap,
      'priceTrend': priceTrend,
      'mpgSegments': mpgSegments,
      'evAvgMiPerKwh': evMiPerKwhSegments.isNotEmpty
          ? evMiPerKwhSegments.reduce((a, b) => a + b) / evMiPerKwhSegments.length
          : 0.0,
      'evSegmentCount': evMiPerKwhSegments.length,
      'kmlSegments': kmlSegments,
      'l100KmSegments': l100KmSegments,
    };
  }

  /// Computes Vehicle Usage & Cost Efficiency across trips, fuel, and expenses.
  Future<Map<String, dynamic>> getVehicleUsageAnalytics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final args = hasV ? [vehicleId] : [];

    final tripRes = await db.rawQuery('''
      SELECT
        COUNT(*) as trip_count,
        COALESCE(SUM(total_distance), 0.0) as trip_distance,
        COALESCE(AVG(total_distance), 0.0) as avg_trip_distance,
        COALESCE(MAX(total_distance), 0.0) as longest_trip,
        COALESCE(MIN(total_distance), 0.0) as shortest_trip
      FROM ${DatabaseTables.vehicleTrips}
      $where
    ''', args);

    final expRes = await db.rawQuery('''
      SELECT
        COALESCE(SUM(amount), 0.0) as total_expenses,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Maintenance%' THEN amount ELSE 0.0 END), 0.0) as maint_cost,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Repairs%' THEN amount ELSE 0.0 END), 0.0) as repair_cost,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Insurance%' THEN amount ELSE 0.0 END), 0.0) as ins_cost
      FROM ${DatabaseTables.expenses}
      $where
    ''', args);

    final fuelStats = await getFuelEconomyAnalytics(vehicleId: vehicleId);
    final fuelCost = fuelStats['totalFuelCost'] as double;
    final odometerDist = fuelStats['totalDistance'] as double;
    final tripDist = (tripRes.first['trip_distance'] as num?)?.toDouble() ?? 0.0;
    final effectiveDist = odometerDist > 0 ? odometerDist : tripDist;

    final otherExpenses = (expRes.first['total_expenses'] as num?)?.toDouble() ?? 0.0;
    final totalOwnershipCost = fuelCost + otherExpenses;
    final costPerUnit = effectiveDist > 0 ? totalOwnershipCost / effectiveDist : 0.0;

    return {
      'tripCount': tripRes.first['trip_count'] as int? ?? 0,
      'tripDistance': tripDist,
      'odometerDistance': odometerDist,
      'effectiveDistance': effectiveDist,
      'avgTripDistance': (tripRes.first['avg_trip_distance'] as num?)?.toDouble() ?? 0.0,
      'longestTrip': (tripRes.first['longest_trip'] as num?)?.toDouble() ?? 0.0,
      'shortestTrip': (tripRes.first['shortest_trip'] as num?)?.toDouble() ?? 0.0,
      'fuelCost': fuelCost,
      'otherExpenses': otherExpenses,
      'maintCost': (expRes.first['maint_cost'] as num?)?.toDouble() ?? 0.0,
      'repairCost': (expRes.first['repair_cost'] as num?)?.toDouble() ?? 0.0,
      'insuranceCost': (expRes.first['ins_cost'] as num?)?.toDouble() ?? 0.0,
      'totalOwnershipCost': totalOwnershipCost,
      'costPerUnit': costPerUnit,
      'avgMpg': fuelStats['avgMpg'],
      'avgKml': fuelStats['avgKml'],
      'lPer100Km': fuelStats['lPer100Km'],
    };
  }

  /// Multi-vehicle comparison data
  Future<List<Map<String, dynamic>>> getVehicleComparison() async {
    final db = await _dbHelper.database;
    final vehicles = await db.query(
      DatabaseTables.vehicles,
      where: "status = 'Active'",
      orderBy: 'is_default DESC, name ASC',
    );
    final result = <Map<String, dynamic>>[];
    for (final v in vehicles) {
      final vId = v['id'] as String;
      final usage = await getVehicleUsageAnalytics(vehicleId: vId);
      result.add({
        'vehicleId': vId,
        'vehicleName': v['name'] as String,
        'odometer': (v['current_odometer'] as num).toDouble(),
        ...usage,
      });
    }
    return result;
  }
}
