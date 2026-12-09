import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../data/models/dashboard_summary_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class DashboardController extends GetxController {
  final DashboardRepository _dashboardRepository = DashboardRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final Rx<DashboardSummaryModel?> summary = Rx<DashboardSummaryModel?>(null);
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxString selectedVehicleId = 'all'.obs;
  final RxBool isLoading = false.obs;

  // Phase 3 live counts
  final RxInt activeInsuranceCount = 0.obs;
  final RxInt activeWarrantiesCount = 0.obs;
  final RxInt activeLoansLeasesCount = 0.obs;
  final RxInt expiringSoonCount = 0.obs;

  // Phase 4 live counts
  final RxInt totalTripsCount = 0.obs;
  final RxDouble totalTripDistance = 0.0.obs;
  final RxDouble totalParkingCost = 0.0.obs;
  final RxDouble latestEstimatedValue = 0.0.obs;

  // Phase 5 live counts
  final RxInt activeBudgetsCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      final vehicles = await _vehicleRepository.getAllVehicles(status: 'Active');
      activeVehicles.assignAll(vehicles);

      // Verify selected vehicle exists
      if (selectedVehicleId.value != 'all') {
        final match = vehicles.firstWhereOrNull((v) => v.id == selectedVehicleId.value);
        if (match == null) {
          selectedVehicleId.value = 'all';
        }
      }

      final data = await _dashboardRepository.getDashboardSummary(
        selectedVehicleId: selectedVehicleId.value,
      );
      summary.value = data;
      await _loadPhase3Summary();
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadPhase3Summary() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final vId = selectedVehicleId.value;
      final hasV = vId != 'all';
      final where = hasV ? "vehicle_id = ? AND status = 'Active'" : "status = 'Active'";
      final args = hasV ? [vId] : null;

      final ins = await db.query(DatabaseTables.insurancePolicies, where: where, whereArgs: args);
      final war = await db.query(DatabaseTables.vehicleWarranties, where: where, whereArgs: args);
      final loans = await db.query(DatabaseTables.vehicleLoans, where: where, whereArgs: args);
      final leases = await db.query(DatabaseTables.vehicleLeases, where: where, whereArgs: args);
      final regs = await db.query(DatabaseTables.vehicleRegistrations, where: where, whereArgs: args);

      activeInsuranceCount.value = ins.length;
      activeWarrantiesCount.value = war.length;
      activeLoansLeasesCount.value = loans.length + leases.length;

      final soonThreshold = DateTime.now().add(const Duration(days: 30)).toIso8601String().split('T').first;
      int soon = 0;
      for (final p in ins) {
        final exp = p['expiry_date'] as String?;
        if (exp != null && exp.compareTo(soonThreshold) <= 0) soon++;
      }
      for (final r in regs) {
        final exp = r['expiry_date'] as String?;
        if (exp != null && exp.compareTo(soonThreshold) <= 0) soon++;
      }
      for (final w in war) {
        final exp = w['expiry_date'] as String?;
        if (exp != null && exp.compareTo(soonThreshold) <= 0) soon++;
      }
      expiringSoonCount.value = soon;

      // Phase 4 summary
      final p4Where = hasV ? 'WHERE vehicle_id = ?' : '';
      final p4Args = hasV ? [vId] : [];
      final tripRes = await db.rawQuery(
        'SELECT COUNT(*) as cnt, COALESCE(SUM(total_distance), 0.0) as dist FROM ${DatabaseTables.vehicleTrips} $p4Where',
        p4Args,
      );
      totalTripsCount.value = tripRes.first['cnt'] as int? ?? 0;
      totalTripDistance.value = (tripRes.first['dist'] as num?)?.toDouble() ?? 0.0;

      final parkRes = await db.rawQuery(
        'SELECT COALESCE(SUM(cost), 0.0) as total FROM ${DatabaseTables.parkingSessions} $p4Where',
        p4Args,
      );
      totalParkingCost.value = (parkRes.first['total'] as num?)?.toDouble() ?? 0.0;

      final valRes = await db.query(
        DatabaseTables.vehicleValuations,
        where: hasV ? 'vehicle_id = ?' : null,
        whereArgs: args,
        orderBy: 'valuation_date DESC',
        limit: 1,
      );
      latestEstimatedValue.value = valRes.isNotEmpty ? (valRes.first['estimated_market_value'] as num).toDouble() : 0.0;

      // Phase 5 active budgets count
      final bRes = await db.query(
        DatabaseTables.vehicleBudgets,
        where: hasV ? '(vehicle_id = ? OR vehicle_id IS NULL) AND is_active = 1' : 'is_active = 1',
        whereArgs: args,
      );
      activeBudgetsCount.value = bRes.length;
    } catch (e) {
      debugPrint('Error loading Phase 3 dashboard summary: $e');
    }
  }

  void onVehicleChanged(String vehicleId) {
    selectedVehicleId.value = vehicleId;
    loadDashboardData();
  }
}
