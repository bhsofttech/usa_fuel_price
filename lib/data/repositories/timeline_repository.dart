import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../routes/app_routes.dart';
import '../models/activity_timeline_item_model.dart';

class TimelineRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ActivityTimelineItemModel>> getTimelineItems({
    String? vehicleId,
    String? activityType,
    String? searchQuery,
    String? startDate,
    String? endDate,
  }) async {
    final db = await _dbHelper.database;
    final items = <ActivityTimelineItemModel>[];

    final vFilter = (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') ? vehicleId : null;

    // 1. FUEL RECORDS
    if (activityType == null || activityType == 'all' || activityType == 'Fuel') {
      final fuelWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final fuelArgs = vFilter != null ? [vFilter] : null;
      final fuels = await db.query(DatabaseTables.fuelRecords, where: fuelWhere, whereArgs: fuelArgs);

      for (final f in fuels) {
        items.add(ActivityTimelineItemModel(
          id: f['id'] as String,
          vehicleId: f['vehicle_id'] as String,
          activityType: 'Fuel',
          date: f['fuel_date'] as String,
          odometer: (f['odometer'] as num).toDouble(),
          title: 'Refueling • ${f['fuel_quantity']} ${f['fuel_unit']}',
          subtitle: '${f['fuel_type']} ${f['fuel_station_name'] != null ? 'at ${f['fuel_station_name']}' : ''}',
          cost: (f['total_cost'] as num).toDouble(),
          route: AppRoutes.fuelDetail,
          routeArgs: f['id'],
        ));
      }
    }

    // 2. MAINTENANCE RECORDS
    if (activityType == null || activityType == 'all' || activityType == 'Maintenance') {
      final mWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final mArgs = vFilter != null ? [vFilter] : null;
      final maints = await db.query(DatabaseTables.maintenanceRecords, where: mWhere, whereArgs: mArgs);

      for (final m in maints) {
        items.add(ActivityTimelineItemModel(
          id: m['id'] as String,
          vehicleId: m['vehicle_id'] as String,
          activityType: 'Maintenance',
          date: m['service_date'] as String,
          odometer: (m['odometer'] as num).toDouble(),
          title: m['title'] as String,
          subtitle: '${m['category_name']} • ${m['provider_name']}',
          cost: (m['total_cost'] as num).toDouble(),
          route: AppRoutes.maintenanceDetail,
          routeArgs: m['id'],
        ));
      }
    }

    // 3. REPAIR RECORDS
    if (activityType == null || activityType == 'all' || activityType == 'Repair') {
      final rWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final rArgs = vFilter != null ? [vFilter] : null;
      final repairs = await db.query(DatabaseTables.repairRecords, where: rWhere, whereArgs: rArgs);

      for (final r in repairs) {
        items.add(ActivityTimelineItemModel(
          id: r['id'] as String,
          vehicleId: r['vehicle_id'] as String,
          activityType: 'Repair',
          date: r['repair_date'] as String,
          odometer: (r['odometer'] as num).toDouble(),
          title: r['title'] as String,
          subtitle: '${r['category_name']} • ${r['repair_shop']}',
          cost: (r['total_cost'] as num).toDouble(),
          route: AppRoutes.repairDetail,
          routeArgs: r['id'],
        ));
      }
    }

    // 4. TIRE ROTATIONS & REPLACEMENTS
    if (activityType == null || activityType == 'all' || activityType == 'Tires') {
      final rotWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final rotArgs = vFilter != null ? [vFilter] : null;
      final rots = await db.query(DatabaseTables.tireRotationRecords, where: rotWhere, whereArgs: rotArgs);

      for (final rot in rots) {
        items.add(ActivityTimelineItemModel(
          id: rot['id'] as String,
          vehicleId: rot['vehicle_id'] as String,
          activityType: 'Tire Rotation',
          date: rot['rotation_date'] as String,
          odometer: (rot['odometer'] as num).toDouble(),
          title: 'Tire Rotation: ${rot['rotation_type']}',
          subtitle: (rot['service_provider'] as String?) ?? 'Tire Service',
          cost: (rot['rotation_cost'] as num?)?.toDouble(),
          route: AppRoutes.tireList,
        ));
      }

      final reps = await db.query(DatabaseTables.tireReplacementRecords, where: rotWhere, whereArgs: rotArgs);
      for (final rep in reps) {
        items.add(ActivityTimelineItemModel(
          id: rep['id'] as String,
          vehicleId: rep['vehicle_id'] as String,
          activityType: 'Tire Replacement',
          date: rep['replacement_date'] as String,
          odometer: (rep['odometer'] as num).toDouble(),
          title: 'Tire Replacement: ${rep['quantity']}x ${rep['brand']} ${rep['model']}',
          subtitle: 'Size: ${rep['size']} ${rep['vendor'] != null ? 'at ${rep['vendor']}' : ''}',
          cost: (rep['total_cost'] as num).toDouble(),
          route: AppRoutes.tireList,
        ));
      }
    }

    // 5. BATTERY
    if (activityType == null || activityType == 'all' || activityType == 'Battery') {
      final bWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final bArgs = vFilter != null ? [vFilter] : null;
      final bats = await db.query(DatabaseTables.batteryRecords, where: bWhere, whereArgs: bArgs);

      for (final b in bats) {
        items.add(ActivityTimelineItemModel(
          id: b['id'] as String,
          vehicleId: b['vehicle_id'] as String,
          activityType: 'Battery',
          date: b['installation_date'] as String,
          odometer: (b['installation_odometer'] as num).toDouble(),
          title: 'Battery Installed: ${b['brand']} ${b['model']}',
          subtitle: '${b['battery_type']} ${b['specification'] != null ? '• ${b['specification']}' : ''}',
          cost: (b['total_cost'] as num).toDouble(),
          route: AppRoutes.batteryDetail,
          routeArgs: b['id'],
        ));
      }
    }

    // 6. INSPECTIONS / CHECKLISTS
    if (activityType == null || activityType == 'all' || activityType == 'Inspection') {
      final cWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final cArgs = vFilter != null ? [vFilter] : null;
      final chks = await db.query(DatabaseTables.vehicleChecklists, where: cWhere, whereArgs: cArgs);

      for (final c in chks) {
        items.add(ActivityTimelineItemModel(
          id: c['id'] as String,
          vehicleId: c['vehicle_id'] as String,
          activityType: 'Inspection',
          date: c['inspection_date'] as String,
          odometer: (c['odometer'] as num).toDouble(),
          title: c['title'] as String,
          subtitle: '${c['inspection_type']} • Condition: ${c['overall_condition']}',
          route: AppRoutes.checklistDetail,
          routeArgs: c['id'],
        ));
      }
    }

    // 7. VEHICLE NOTES
    if (activityType == null || activityType == 'all' || activityType == 'Note') {
      final nWhere = vFilter != null ? 'vehicle_id = ?' : null;
      final nArgs = vFilter != null ? [vFilter] : null;
      final notes = await db.query(DatabaseTables.vehicleNotes, where: nWhere, whereArgs: nArgs);

      for (final n in notes) {
        items.add(ActivityTimelineItemModel(
          id: n['id'] as String,
          vehicleId: n['vehicle_id'] as String,
          activityType: 'Note',
          date: n['note_date'] as String,
          odometer: (n['odometer'] as num?)?.toDouble(),
          title: n['title'] as String,
          subtitle: 'Category: ${n['category']}',
          route: AppRoutes.noteDetail,
          routeArgs: n['id'],
        ));
      }
    }

    // 8. DIRECT EXPENSES (only those without linked service to avoid duplicate display)
    if (activityType == null || activityType == 'all' || activityType == 'Expense') {
      String expWhere = "category_name NOT LIKE 'Repairs - %' AND category_name NOT LIKE 'Maintenance - %' AND category_name NOT LIKE 'Tires - %' AND category_name NOT LIKE 'Battery - %'";
      List<dynamic> expArgs = [];
      if (vFilter != null) {
        expWhere = '$expWhere AND vehicle_id = ?';
        expArgs.add(vFilter);
      }
      final exps = await db.query(DatabaseTables.expenses, where: expWhere, whereArgs: expArgs);

      for (final e in exps) {
        items.add(ActivityTimelineItemModel(
          id: e['id'] as String,
          vehicleId: e['vehicle_id'] as String,
          activityType: 'Expense',
          date: e['expense_date'] as String,
          odometer: (e['odometer'] as num?)?.toDouble(),
          title: e['category_name'] as String,
          subtitle: (e['notes'] as String?) ?? 'Direct vehicle expense',
          cost: (e['amount'] as num).toDouble(),
          route: AppRoutes.expenseDetail,
          routeArgs: e['id'],
        ));
      }
    }

    // 9. PHASE 3 OWNERSHIP & DOCUMENT EVENTS
    final p3Where = vFilter != null ? 'vehicle_id = ?' : null;
    final p3Args = vFilter != null ? [vFilter] : null;

    if (activityType == null || activityType == 'all' || activityType == 'Insurance') {
      final policies = await db.query(DatabaseTables.insurancePolicies, where: p3Where, whereArgs: p3Args);
      for (final p in policies) {
        items.add(ActivityTimelineItemModel(
          id: p['id'] as String,
          vehicleId: p['vehicle_id'] as String,
          activityType: 'Insurance',
          date: p['start_date'] as String,
          title: 'Insurance Policy: ${p['provider_name']}',
          subtitle: '${p['policy_name']} (#${p['policy_number']})',
          cost: (p['premium_amount'] as num).toDouble(),
          route: AppRoutes.insuranceDetail,
          routeArgs: p['id'],
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Registration') {
      final regs = await db.query(DatabaseTables.vehicleRegistrations, where: p3Where, whereArgs: p3Args);
      for (final r in regs) {
        items.add(ActivityTimelineItemModel(
          id: r['id'] as String,
          vehicleId: r['vehicle_id'] as String,
          activityType: 'Registration',
          date: r['issue_date'] as String,
          title: 'Registration: ${r['registration_number']}',
          subtitle: '${r['registration_type']} • Exp ${r['expiry_date']}',
          cost: (r['renewal_cost'] as num?)?.toDouble(),
          route: AppRoutes.regDocList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Loan') {
      final loans = await db.query(DatabaseTables.vehicleLoans, where: p3Where, whereArgs: p3Args);
      for (final l in loans) {
        items.add(ActivityTimelineItemModel(
          id: l['id'] as String,
          vehicleId: l['vehicle_id'] as String,
          activityType: 'Loan',
          date: l['start_date'] as String,
          title: 'Loan Started: ${l['lender_name']}',
          subtitle: '${l['loan_term']} ${l['loan_term_unit']} • ${l['status']}',
          cost: (l['principal_amount'] as num).toDouble(),
          route: AppRoutes.loanLeaseList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Part') {
      final parts = await db.query(DatabaseTables.vehiclePartsAccessories, where: p3Where, whereArgs: p3Args);
      for (final pt in parts) {
        items.add(ActivityTimelineItemModel(
          id: pt['id'] as String,
          vehicleId: pt['vehicle_id'] as String,
          activityType: 'Part',
          date: pt['purchase_date'] as String,
          odometer: (pt['installation_odometer'] as num?)?.toDouble(),
          title: '${(pt['is_accessory'] as int?) == 1 ? 'Accessory' : 'Part'}: ${pt['name']}',
          subtitle: '${pt['brand']} ${pt['model']} • ${pt['status']}',
          cost: (pt['purchase_price'] as num).toDouble(),
          route: AppRoutes.partList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Warranty') {
      final wars = await db.query(DatabaseTables.vehicleWarranties, where: p3Where, whereArgs: p3Args);
      for (final w in wars) {
        items.add(ActivityTimelineItemModel(
          id: w['id'] as String,
          vehicleId: w['vehicle_id'] as String,
          activityType: 'Warranty',
          date: w['start_date'] as String,
          title: 'Warranty: ${w['warranty_name']}',
          subtitle: '${w['provider']} • Exp ${w['expiry_date']}',
          cost: (w['cost'] as num?)?.toDouble(),
          route: AppRoutes.warrantyList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Official Inspection') {
      final insps = await db.query(DatabaseTables.vehicleInspectionRecords, where: p3Where, whereArgs: p3Args);
      for (final i in insps) {
        items.add(ActivityTimelineItemModel(
          id: i['id'] as String,
          vehicleId: i['vehicle_id'] as String,
          activityType: 'Official Inspection',
          date: i['inspection_date'] as String,
          odometer: (i['odometer'] as num).toDouble(),
          title: i['title'] as String,
          subtitle: '${i['inspection_type']} • ${i['result']}',
          cost: (i['cost'] as num).toDouble(),
          route: AppRoutes.officialInspectionList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Accident') {
      final accs = await db.query(DatabaseTables.accidentRecords, where: p3Where, whereArgs: p3Args);
      for (final a in accs) {
        items.add(ActivityTimelineItemModel(
          id: a['id'] as String,
          vehicleId: a['vehicle_id'] as String,
          activityType: 'Accident',
          date: a['accident_date'] as String,
          odometer: (a['odometer'] as num).toDouble(),
          title: 'Accident: ${a['accident_type']}',
          subtitle: '${a['location']} • ${a['status']}',
          route: AppRoutes.emergencyHub,
        ));
      }
    }

    // 10. PHASE 4 USAGE, TRIPS, PARKING & VALUATION EVENTS
    if (activityType == null || activityType == 'all' || activityType == 'Trip') {
      final trips = await db.query(DatabaseTables.vehicleTrips, where: p3Where, whereArgs: p3Args);
      for (final t in trips) {
        items.add(ActivityTimelineItemModel(
          id: t['id'] as String,
          vehicleId: t['vehicle_id'] as String,
          activityType: 'Trip',
          date: t['start_date'] as String,
          odometer: (t['start_odometer'] as num).toDouble(),
          title: 'Trip: ${t['trip_name']}',
          subtitle: '${t['start_location']} -> ${t['destination']} (${t['total_distance']} ${t['distance_unit']})',
          cost: (t['total_cost'] as num).toDouble(),
          route: AppRoutes.tripList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Parking') {
      final parks = await db.query(DatabaseTables.parkingSessions, where: p3Where, whereArgs: p3Args);
      for (final pk in parks) {
        items.add(ActivityTimelineItemModel(
          id: pk['id'] as String,
          vehicleId: pk['vehicle_id'] as String,
          activityType: 'Parking',
          date: pk['start_date'] as String,
          title: 'Parking: ${pk['location_name']}',
          subtitle: '${pk['parking_type']} • ${pk['status']}',
          cost: (pk['cost'] as num).toDouble(),
          route: AppRoutes.parkingList,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Valuation') {
      final vals = await db.query(DatabaseTables.vehicleValuations, where: p3Where, whereArgs: p3Args);
      for (final v in vals) {
        items.add(ActivityTimelineItemModel(
          id: v['id'] as String,
          vehicleId: v['vehicle_id'] as String,
          activityType: 'Valuation',
          date: v['valuation_date'] as String,
          title: 'Valuation: ${v['valuation_source']}',
          subtitle: 'Estimated Market Value',
          cost: (v['estimated_market_value'] as num).toDouble(),
          route: AppRoutes.valuationResale,
        ));
      }
    }

    if (activityType == null || activityType == 'all' || activityType == 'Resale') {
      final resales = await db.query(DatabaseTables.vehicleResaleRecords, where: p3Where, whereArgs: p3Args);
      for (final rs in resales) {
        items.add(ActivityTimelineItemModel(
          id: rs['id'] as String,
          vehicleId: rs['vehicle_id'] as String,
          activityType: 'Resale',
          date: (rs['selling_date'] as String?) ?? (rs['listing_date'] as String?) ?? (rs['created_at'] as String).split('T').first,
          title: 'Resale Status: ${rs['resale_status']}',
          subtitle: rs['selling_location'] as String? ?? 'Vehicle Resale Record',
          cost: (rs['actual_selling_price'] as num?)?.toDouble() ?? (rs['asking_price'] as num?)?.toDouble(),
          route: AppRoutes.valuationResale,
        ));
      }
    }

    // Apply optional search filter
    var result = items;
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      result = result.where((it) {
        return it.title.toLowerCase().contains(q) ||
            it.subtitle.toLowerCase().contains(q) ||
            it.activityType.toLowerCase().contains(q);
      }).toList();
    }

    // Sort chronologically descending
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }
}
