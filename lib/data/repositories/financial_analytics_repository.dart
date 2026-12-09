import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../models/forecast_model.dart';
import 'analytics_repository.dart';

class FinancialAnalyticsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AnalyticsRepository _analyticsRepo = AnalyticsRepository();

  /// Comprehensive Ownership Cost breakdown for a vehicle or all vehicles without double-counting.
  Future<Map<String, dynamic>> getComprehensiveOwnershipCost({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final vWhere = hasV ? 'WHERE id = ?' : '';
    final args = hasV ? [vehicleId] : [];

    final vehRes = await db.rawQuery(
      'SELECT COALESCE(SUM(purchase_price), 0.0) as purchase_total, COALESCE(SUM(current_odometer), 0.0) as odo_total FROM ${DatabaseTables.vehicles} $vWhere',
      args,
    );
    final purchasePrice = (vehRes.first['purchase_total'] as num?)?.toDouble() ?? 0.0;

    final fuelRes = await db.rawQuery(
      'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.fuelRecords} $where',
      args,
    );
    final fuelTotal = (fuelRes.first['total'] as num?)?.toDouble() ?? 0.0;

    final expRes = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN category_name LIKE 'Maintenance%' THEN amount ELSE 0.0 END), 0.0) as maint,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Repairs%' THEN amount ELSE 0.0 END), 0.0) as repairs,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Insurance%' THEN amount ELSE 0.0 END), 0.0) as insurance,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Registration%' THEN amount ELSE 0.0 END), 0.0) as registration,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Inspection%' THEN amount ELSE 0.0 END), 0.0) as inspection,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Parking%' THEN amount ELSE 0.0 END), 0.0) as parking,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Tolls%' THEN amount ELSE 0.0 END), 0.0) as tolls,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Accessories%' OR category_name LIKE 'Tires%' THEN amount ELSE 0.0 END), 0.0) as parts_acc,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Loan%' THEN amount ELSE 0.0 END), 0.0) as loan_payments,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Lease%' THEN amount ELSE 0.0 END), 0.0) as lease_payments,
        COALESCE(SUM(amount), 0.0) as total_expenses
      FROM ${DatabaseTables.expenses}
      $where
    ''', args);

    final row = expRes.first;
    final allExp = (row['total_expenses'] as num?)?.toDouble() ?? 0.0;
    final loanPayments = (row['loan_payments'] as num?)?.toDouble() ?? 0.0;
    final leasePayments = (row['lease_payments'] as num?)?.toDouble() ?? 0.0;

    // Loan interest & fees separated from principal
    final loanIntRes = await db.rawQuery(
      'SELECT COALESCE(SUM(interest_amount), 0.0) as interest, COALESCE(SUM(additional_fees), 0.0) as fees FROM ${DatabaseTables.loanPayments} $where',
      args,
    );
    final loanInterest = (loanIntRes.first['interest'] as num?)?.toDouble() ?? 0.0;
    final loanFees = (loanIntRes.first['fees'] as num?)?.toDouble() ?? 0.0;

    // Operating cost = fuel + non-loan expenses
    final operatingCost = fuelTotal + (allExp - loanPayments);
    // Total recorded ownership = purchasePrice (or lease) + operating + loan interest/fees (avoids double-counting loan principal)
    final totalOwnershipCost = purchasePrice + operatingCost + loanInterest + loanFees;

    final usage = await _analyticsRepo.getVehicleUsageAnalytics(vehicleId: vehicleId);
    final dist = usage['effectiveDistance'] as double;
    final costPerMile = dist > 0 ? totalOwnershipCost / dist : 0.0;

    return {
      'purchasePrice': purchasePrice,
      'fuelTotal': fuelTotal,
      'maintTotal': (row['maint'] as num?)?.toDouble() ?? 0.0,
      'repairTotal': (row['repairs'] as num?)?.toDouble() ?? 0.0,
      'insuranceTotal': (row['insurance'] as num?)?.toDouble() ?? 0.0,
      'registrationTotal': (row['registration'] as num?)?.toDouble() ?? 0.0,
      'inspectionTotal': (row['inspection'] as num?)?.toDouble() ?? 0.0,
      'parkingTotal': (row['parking'] as num?)?.toDouble() ?? 0.0,
      'tollTotal': (row['tolls'] as num?)?.toDouble() ?? 0.0,
      'partsAccTotal': (row['parts_acc'] as num?)?.toDouble() ?? 0.0,
      'loanPaymentsTotal': loanPayments,
      'leasePaymentsTotal': leasePayments,
      'loanInterest': loanInterest,
      'loanFees': loanFees,
      'operatingCost': operatingCost,
      'totalOwnershipCost': totalOwnershipCost,
      'effectiveDistance': dist,
      'costPerDistance': costPerMile,
      'avgMpg': usage['avgMpg'],
    };
  }

  // ==================== FORECASTING (MODULE 30) ====================

  Future<VehicleForecastSettingsModel> getForecastSettings({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final id = (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') ? 'forecast_$vehicleId' : 'default';
    final maps = await db.query(DatabaseTables.vehicleForecastSettings, where: 'id = ?', whereArgs: [id], limit: 1);
    if (maps.isEmpty) {
      final def = VehicleForecastSettingsModel(
        id: id,
        vehicleId: (vehicleId != null && vehicleId != 'all') ? vehicleId : null,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await db.insert(DatabaseTables.vehicleForecastSettings, def.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      return def;
    }
    return VehicleForecastSettingsModel.fromMap(maps.first);
  }

  Future<void> saveForecastSettings(VehicleForecastSettingsModel settings) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.vehicleForecastSettings,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Transparent formula-based maintenance & expense forecast using historical records.
  Future<Map<String, dynamic>> computeForecast({
    String? vehicleId,
    required VehicleForecastSettingsModel settings,
  }) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'vehicle_id = ?' : null;
    final args = hasV ? [vehicleId] : null;

    // 1. Maintenance interval forecasting
    final maints = await db.query(
      DatabaseTables.maintenanceRecords,
      where: where,
      whereArgs: args,
      orderBy: 'service_date ASC, odometer ASC',
    );

    bool hasEnoughMaintData = maints.length >= 2;
    double avgIntervalDays = 0.0;
    double avgIntervalOdo = 0.0;
    String? prevMaintDate;
    double? prevMaintOdo;
    String? estNextMaintDate;
    double? estNextMaintOdo;

    if (maints.isNotEmpty) {
      prevMaintDate = maints.last['service_date'] as String;
      prevMaintOdo = (maints.last['odometer'] as num).toDouble();
    }
    if (hasEnoughMaintData) {
      double totalDays = 0.0;
      double totalOdo = 0.0;
      int dayIntervals = 0;
      int odoIntervals = 0;
      for (int i = 1; i < maints.length; i++) {
        final d1 = DateTime.tryParse(maints[i - 1]['service_date'] as String);
        final d2 = DateTime.tryParse(maints[i]['service_date'] as String);
        if (d1 != null && d2 != null && d2.isAfter(d1)) {
          totalDays += d2.difference(d1).inDays;
          dayIntervals++;
        }
        final o1 = (maints[i - 1]['odometer'] as num).toDouble();
        final o2 = (maints[i]['odometer'] as num).toDouble();
        if (o2 > o1) {
          totalOdo += (o2 - o1);
          odoIntervals++;
        }
      }
      avgIntervalDays = dayIntervals > 0 ? totalDays / dayIntervals : 180.0;
      avgIntervalOdo = odoIntervals > 0 ? totalOdo / odoIntervals : 5000.0;

      final lastDt = DateTime.tryParse(prevMaintDate!);
      if (lastDt != null) {
        estNextMaintDate = lastDt.add(Duration(days: avgIntervalDays.round())).toIso8601String().split('T').first;
      }
      if (prevMaintOdo != null) {
        estNextMaintOdo = prevMaintOdo + avgIntervalOdo;
      }
    }

    // 2. Expense forecasting (Historical Average vs User-Defined)
    final fuels = await db.query(DatabaseTables.fuelRecords, where: where, whereArgs: args);
    final exps = await db.query(DatabaseTables.expenses, where: where, whereArgs: args);

    final fuelMonths = <String>{};
    double totalFuel = 0.0;
    for (final f in fuels) {
      totalFuel += (f['total_cost'] as num).toDouble();
      final d = f['fuel_date'] as String;
      if (d.length >= 7) fuelMonths.add(d.substring(0, 7));
    }

    final expMonths = <String>{};
    double totalMaint = 0.0;
    double totalRepair = 0.0;
    double totalInsurance = 0.0;
    double totalOther = 0.0;

    for (final e in exps) {
      final amt = (e['amount'] as num).toDouble();
      final cat = e['category_name'] as String;
      final d = e['expense_date'] as String;
      if (d.length >= 7) expMonths.add(d.substring(0, 7));

      if (cat.startsWith('Maintenance')) {
        totalMaint += amt;
      } else if (cat.startsWith('Repairs')) {
        totalRepair += amt;
      } else if (cat.startsWith('Insurance')) {
        totalInsurance += amt;
      } else {
        totalOther += amt;
      }
    }

    final hasHistorical = fuels.isNotEmpty || exps.isNotEmpty;
    final fMonthCount = fuelMonths.isEmpty ? 1 : fuelMonths.length;
    final eMonthCount = expMonths.isEmpty ? 1 : expMonths.length;

    double estMonthlyFuel;
    double estMonthlyMaint;
    double estMonthlyRepair;
    double estMonthlyInsurance;
    double estMonthlyOther;

    if (settings.forecastMethod == 'Historical Average' && hasHistorical) {
      estMonthlyFuel = totalFuel / fMonthCount;
      estMonthlyMaint = totalMaint / eMonthCount;
      estMonthlyRepair = totalRepair / eMonthCount;
      estMonthlyInsurance = totalInsurance / eMonthCount;
      estMonthlyOther = totalOther / eMonthCount;
    } else if (settings.forecastMethod == 'Fixed Monthly Amount') {
      estMonthlyFuel = settings.expectedFuelPrice * (settings.expectedMonthlyDistance / (settings.expectedFuelMpg > 0 ? settings.expectedFuelMpg : 25.0));
      estMonthlyMaint = settings.expectedMonthlyMaintenance;
      estMonthlyRepair = 0.0;
      estMonthlyInsurance = 0.0;
      estMonthlyOther = settings.expectedMonthlyOther;
    } else if (settings.forecastMethod == 'Fixed Yearly Amount') {
      // Fixed Yearly projection treats monthly expected inputs as fixed recurring baseline (annualized x 12)
      estMonthlyFuel = settings.expectedFuelPrice * (settings.expectedMonthlyDistance / (settings.expectedFuelMpg > 0 ? settings.expectedFuelMpg : 25.0));
      estMonthlyMaint = settings.expectedMonthlyMaintenance;
      estMonthlyRepair = 0.0;
      estMonthlyInsurance = 0.0;
      estMonthlyOther = settings.expectedMonthlyOther;
    } else {
      // User-Defined Estimate: combines user-defined fuel/maint/other with historical repair & insurance averages
      estMonthlyFuel = settings.expectedFuelPrice * (settings.expectedMonthlyDistance / (settings.expectedFuelMpg > 0 ? settings.expectedFuelMpg : 25.0));
      estMonthlyMaint = settings.expectedMonthlyMaintenance;
      estMonthlyRepair = hasHistorical ? (totalRepair / eMonthCount) : 0.0;
      estMonthlyInsurance = hasHistorical ? (totalInsurance / eMonthCount) : 0.0;
      estMonthlyOther = settings.expectedMonthlyOther;
    }

    final estMonthlyTotal = estMonthlyFuel + estMonthlyMaint + estMonthlyRepair + estMonthlyInsurance + estMonthlyOther;
    final estPeriodTotal = estMonthlyTotal * settings.forecastMonths;

    return {
      'hasEnoughMaintData': hasEnoughMaintData,
      'hasHistoricalData': hasHistorical,
      'maintRecordCount': maints.length,
      'avgIntervalDays': avgIntervalDays,
      'avgIntervalOdo': avgIntervalOdo,
      'prevMaintDate': prevMaintDate,
      'prevMaintOdo': prevMaintOdo,
      'estNextMaintDate': estNextMaintDate,
      'estNextMaintOdo': estNextMaintOdo,
      'estMonthlyFuel': estMonthlyFuel,
      'estMonthlyMaint': estMonthlyMaint,
      'estMonthlyRepair': estMonthlyRepair,
      'estMonthlyInsurance': estMonthlyInsurance,
      'estMonthlyOther': estMonthlyOther,
      'estMonthlyTotal': estMonthlyTotal,
      'estYearlyTotal': estMonthlyTotal * 12,
      'estPeriodTotal': estPeriodTotal,
    };
  }

  /// Generates tailorable tabular dataset per selected report type.
  Future<({List<String> headers, List<List<String>> rows})> getReportDataset({
    required String reportType,
    String? vehicleId,
  }) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final args = hasV ? [vehicleId] : [];

    switch (reportType) {
      case 'Monthly & Yearly Expense Report':
        final fuelMonthly = await db.rawQuery('''
          SELECT substr(fuel_date, 1, 7) as ym, COALESCE(SUM(total_cost), 0.0) as total
          FROM ${DatabaseTables.fuelRecords} $where
          GROUP BY ym
        ''', args);
        final expMonthly = await db.rawQuery('''
          SELECT substr(expense_date, 1, 7) as ym, COALESCE(SUM(amount), 0.0) as total
          FROM ${DatabaseTables.expenses} $where
          GROUP BY ym
        ''', args);
        final byMonth = <String, ({double fuel, double other})>{};
        for (final r in fuelMonthly) {
          final ym = (r['ym'] as String?) ?? '';
          if (ym.isEmpty) continue;
          byMonth[ym] = (fuel: (r['total'] as num?)?.toDouble() ?? 0.0, other: 0.0);
        }
        for (final r in expMonthly) {
          final ym = (r['ym'] as String?) ?? '';
          if (ym.isEmpty) continue;
          final prev = byMonth[ym];
          byMonth[ym] = (
            fuel: prev?.fuel ?? 0.0,
            other: (prev?.other ?? 0.0) + ((r['total'] as num?)?.toDouble() ?? 0.0),
          );
        }
        final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
        return (
          headers: ['Month', 'Fuel', 'Other Expenses', 'Monthly Total'],
          rows: months.map((m) {
            final v = byMonth[m]!;
            return [m, Formatters.currency(v.fuel), Formatters.currency(v.other), Formatters.currency(v.fuel + v.other)];
          }).toList(),
        );

      case 'Fuel Economy & Mileage Report':
        final fuels = await db.query(
          DatabaseTables.fuelRecords,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
          orderBy: 'fuel_date DESC',
          limit: 200,
        );
        return (
          headers: ['Date', 'Odometer (${AppFormatters.distanceUnit})', 'Quantity', 'Unit Price', 'Total Cost', 'Full Tank'],
          rows: fuels.map((f) {
            return [
              '${f['fuel_date']}',
              ((f['odometer'] as num?)?.toDouble() ?? 0).toStringAsFixed(0),
              '${((f['fuel_quantity'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} ${f['fuel_unit'] ?? ''}',
              Formatters.currency(f['price_per_unit'] as num? ?? 0),
              Formatters.currency(f['total_cost'] as num? ?? 0),
              (f['is_full_tank'] as int? ?? 0) == 1 ? 'Yes' : 'No',
            ];
          }).toList(),
        );

      case 'Maintenance & Repair Report':
        final maints = await db.query(
          DatabaseTables.maintenanceRecords,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
          orderBy: 'service_date DESC',
          limit: 150,
        );
        final repairs = await db.query(
          DatabaseTables.repairRecords,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
          orderBy: 'repair_date DESC',
          limit: 150,
        );
        final rows = <List<String>>[
          ...maints.map((m) => [
                'Maintenance',
                '${m['service_date']}',
                '${m['service_title'] ?? m['category_name'] ?? 'Service'}',
                ((m['odometer'] as num?)?.toDouble() ?? 0).toStringAsFixed(0),
                Formatters.currency(m['total_cost'] as num? ?? 0),
              ]),
          ...repairs.map((r) => [
                'Repair',
                '${r['repair_date']}',
                '${r['repair_title'] ?? r['category_name'] ?? 'Repair'}',
                ((r['odometer'] as num?)?.toDouble() ?? 0).toStringAsFixed(0),
                Formatters.currency(r['total_cost'] as num? ?? 0),
              ]),
        ];
        rows.sort((a, b) => b[1].compareTo(a[1]));
        return (
          headers: ['Kind', 'Date', 'Description', 'Odometer (${AppFormatters.distanceUnit})', 'Cost'],
          rows: rows,
        );

      case 'Insurance, Registration & Loan Summary':
        final ins = await db.query(
          DatabaseTables.insurancePolicies,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
        );
        final regs = await db.query(
          DatabaseTables.vehicleRegistrations,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
        );
        final loans = await db.query(
          DatabaseTables.vehicleLoans,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
        );
        final leases = await db.query(
          DatabaseTables.vehicleLeases,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
        );
        return (
          headers: ['Type', 'Provider / Ref', 'Status', 'Expiry / End Date', 'Amount'],
          rows: [
            ...ins.map((p) => ['Insurance', '${p['provider_name']} (${p['policy_number']})', '${p['status']}', '${p['expiry_date']}', Formatters.currency(p['premium_amount'] as num? ?? 0)]),
            ...regs.map((r) => ['Registration', '${r['registration_number']} (${r['registration_type']})', '${r['status']}', '${r['expiry_date']}', Formatters.currency(r['renewal_cost'] as num? ?? 0)]),
            ...loans.map((l) => ['Loan', '${l['lender_name']}', '${l['status']}', '${l['end_date']}', '${Formatters.currency(l['monthly_payment'] as num? ?? 0)}/mo']),
            ...leases.map((ls) => ['Lease', '${ls['leasing_provider']}', '${ls['status']}', '${ls['end_date']}', '${Formatters.currency(ls['monthly_payment'] as num? ?? 0)}/mo']),
          ],
        );

      case 'Trip & Parking Expense Report':
        final trips = await db.query(
          DatabaseTables.vehicleTrips,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
          orderBy: 'start_date DESC',
          limit: 150,
        );
        final parking = await db.query(
          DatabaseTables.parkingSessions,
          where: hasV ? 'vehicle_id = ?' : null,
          whereArgs: hasV ? [vehicleId] : null,
          orderBy: 'start_date DESC',
          limit: 150,
        );
        return (
          headers: ['Kind', 'Date', 'Title / Location', 'Detail', 'Purpose / Notes', 'Est. IRS Deduction', 'Cost'],
          rows: [
            ...trips.map((t) {
                  final dist = (t['total_distance'] as num?)?.toDouble() ?? 0.0;
                  final unit = (t['distance_unit'] as String?) ?? AppFormatters.distanceUnit;
                  final type = (t['trip_type'] as String?) ?? 'Personal';
                  final irs = AppFormatters.estimateIrsDeduction(
                    distance: dist,
                    distanceUnit: unit,
                    tripType: type,
                  );
                  return [
                    'Trip ($type)',
                    '${t['start_date']}',
                    '${t['trip_name']} (${t['start_location']} -> ${t['destination']})',
                    '${dist.toStringAsFixed(1)} $unit',
                    '${t['purpose'] ?? ''}',
                    irs > 0 ? Formatters.currency(irs) : '-',
                    Formatters.currency(t['total_cost'] as num? ?? 0),
                  ];
                }),
            ...parking.map((p) => [
                  'Parking',
                  '${p['start_date']}',
                  '${p['location_name']}',
                  '${p['duration_minutes']} min (${p['status']})',
                  '',
                  '-',
                  Formatters.currency(p['cost'] as num? ?? 0),
                ]),
          ],
        );

      default:
        // 'Vehicle Ownership Cost Statement'
        final oc = await getComprehensiveOwnershipCost(vehicleId: vehicleId);
        return (
          headers: ['Category', 'Amount'],
          rows: [
            ['Vehicle Purchase Price', Formatters.currency(oc['purchasePrice'] as num? ?? 0)],
            ['Fuel Expenses', Formatters.currency(oc['fuelTotal'] as num? ?? 0)],
            ['Maintenance Expenses', Formatters.currency(oc['maintTotal'] as num? ?? 0)],
            ['Repair Expenses', Formatters.currency(oc['repairTotal'] as num? ?? 0)],
            ['Insurance Premiums', Formatters.currency(oc['insuranceTotal'] as num? ?? 0)],
            ['Registration Expenses', Formatters.currency(oc['registrationTotal'] as num? ?? 0)],
            ['Inspection Fees', Formatters.currency(oc['inspectionTotal'] as num? ?? 0)],
            ['Parking & Tolls', Formatters.currency(((oc['parkingTotal'] as num? ?? 0) + (oc['tollTotal'] as num? ?? 0)))],
            ['Parts & Accessories', Formatters.currency(oc['partsAccTotal'] as num? ?? 0)],
            ['Loan Interest & Fees', Formatters.currency(((oc['loanInterest'] as num? ?? 0) + (oc['loanFees'] as num? ?? 0)))],
            if ((oc['leasePaymentsTotal'] as num? ?? 0) > 0)
              ['Lease Payments', Formatters.currency(oc['leasePaymentsTotal'] as num? ?? 0)],
            ['Total Operating Cost', Formatters.currency(oc['operatingCost'] as num? ?? 0)],
            ['Total Ownership Cost', Formatters.currency(oc['totalOwnershipCost'] as num? ?? 0)],
            ['Cost per ${AppFormatters.distanceUnit}', Formatters.currency(oc['costPerDistance'] as num? ?? 0)],
          ],
        );
    }
  }
}
