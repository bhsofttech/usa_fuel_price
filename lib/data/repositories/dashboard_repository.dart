import 'package:intl/intl.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/dashboard_summary_model.dart';
import '../models/expense_model.dart';
import '../models/fuel_record_model.dart';
import '../models/vehicle_model.dart';
import 'category_repository.dart';
import 'vehicle_repository.dart';

class DashboardRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();

  Future<DashboardSummaryModel> getDashboardSummary({String? selectedVehicleId}) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;

    final currentMonthStart = DateFormat('yyyy-MM-01').format(now);
    final nextMonthDate = DateTime(currentYear, currentMonth + 1, 1);
    final currentMonthEnd = DateFormat('yyyy-MM-dd').format(nextMonthDate.subtract(const Duration(days: 1)));

    final lastMonthDate = DateTime(currentYear, currentMonth - 1, 1);
    final lastMonthStart = DateFormat('yyyy-MM-01').format(lastMonthDate);
    final lastMonthEnd = DateFormat('yyyy-MM-dd').format(DateTime(currentYear, currentMonth, 0));

    final currentYearStart = '$currentYear-01-01';
    final currentYearEnd = '$currentYear-12-31';

    // 1. Vehicle info
    final allVehicles = await _vehicleRepository.getAllVehicles(status: 'Active');
    final totalVehiclesCount = allVehicles.length;

    VehicleModel? activeVehicle;
    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      activeVehicle = allVehicles.firstWhere(
        (v) => v.id == selectedVehicleId,
        orElse: () => allVehicles.isNotEmpty ? allVehicles.first : VehicleModel(
          id: '',
          name: '',
          make: '',
          model: '',
          year: 2024,
          vehicleType: '',
          fuelType: '',
          licensePlate: '',
          currentOdometer: 0,
          ownershipType: '',
          createdAt: '',
          updatedAt: '',
        ),
      );
    } else if (allVehicles.isNotEmpty) {
      activeVehicle = allVehicles.firstWhere((v) => v.isDefault, orElse: () => allVehicles.first);
    }

    String fuelWhere = '';
    String expenseWhere = '';
    List<dynamic> vehicleArgs = [];

    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      fuelWhere = ' WHERE ${DatabaseTables.colVehicleId} = ?';
      expenseWhere = ' WHERE ${DatabaseTables.colVehicleId} = ?';
      vehicleArgs.add(selectedVehicleId);
    }

    // 2. Total Fuel Expenses
    final totalFuelRes = await db.rawQuery(
      'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords}$fuelWhere',
      vehicleArgs,
    );
    final totalFuelExpenses = (totalFuelRes.first['total'] as num?)?.toDouble() ?? 0.0;

    // 3. Total General Expenses
    final totalGeneralRes = await db.rawQuery(
      'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses}$expenseWhere',
      vehicleArgs,
    );
    final totalGeneralExpenses = (totalGeneralRes.first['total'] as num?)?.toDouble() ?? 0.0;

    // 1. Total Expenses
    final totalExpenses = totalFuelExpenses + totalGeneralExpenses;
    final lifetimeExpenses = totalExpenses;

    // 4. Current Month Expenses
    String curMonthFuelSql = 'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colFuelDate} >= ? AND ${DatabaseTables.colFuelDate} <= ?';
    String curMonthExpSql = 'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colExpenseDate} >= ? AND ${DatabaseTables.colExpenseDate} <= ?';
    List<dynamic> curMonthArgs = [currentMonthStart, currentMonthEnd];
    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      curMonthFuelSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      curMonthExpSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      curMonthArgs.add(selectedVehicleId);
    }

    final curFuelMonthRes = await db.rawQuery(curMonthFuelSql, curMonthArgs);
    final curExpMonthRes = await db.rawQuery(curMonthExpSql, curMonthArgs);
    final currentMonthExpenses = ((curFuelMonthRes.first['total'] as num?)?.toDouble() ?? 0.0) +
        ((curExpMonthRes.first['total'] as num?)?.toDouble() ?? 0.0);

    // Last Month Expenses (for comparison)
    String lastMonthFuelSql = 'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colFuelDate} >= ? AND ${DatabaseTables.colFuelDate} <= ?';
    String lastMonthExpSql = 'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colExpenseDate} >= ? AND ${DatabaseTables.colExpenseDate} <= ?';
    List<dynamic> lastMonthArgs = [lastMonthStart, lastMonthEnd];
    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      lastMonthFuelSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      lastMonthExpSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      lastMonthArgs.add(selectedVehicleId);
    }
    final lastFuelMonthRes = await db.rawQuery(lastMonthFuelSql, lastMonthArgs);
    final lastExpMonthRes = await db.rawQuery(lastMonthExpSql, lastMonthArgs);
    final lastMonthExpenses = ((lastFuelMonthRes.first['total'] as num?)?.toDouble() ?? 0.0) +
        ((lastExpMonthRes.first['total'] as num?)?.toDouble() ?? 0.0);

    // 5. Current Year Expenses
    String curYearFuelSql = 'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colFuelDate} >= ? AND ${DatabaseTables.colFuelDate} <= ?';
    String curYearExpSql = 'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colExpenseDate} >= ? AND ${DatabaseTables.colExpenseDate} <= ?';
    List<dynamic> curYearArgs = [currentYearStart, currentYearEnd];
    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      curYearFuelSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      curYearExpSql += ' AND ${DatabaseTables.colVehicleId} = ?';
      curYearArgs.add(selectedVehicleId);
    }
    final curFuelYearRes = await db.rawQuery(curYearFuelSql, curYearArgs);
    final curExpYearRes = await db.rawQuery(curYearExpSql, curYearArgs);
    final currentYearExpenses = ((curFuelYearRes.first['total'] as num?)?.toDouble() ?? 0.0) +
        ((curExpYearRes.first['total'] as num?)?.toDouble() ?? 0.0);

    // 7. Current Odometer
    double currentOdometer = activeVehicle?.currentOdometer ?? 0.0;
    if (selectedVehicleId == null || selectedVehicleId == 'all') {
      if (allVehicles.isNotEmpty) {
        currentOdometer = allVehicles.map((v) => v.currentOdometer).reduce((a, b) => a > b ? a : b);
      }
    }

    // 10. Monthly Expense Summary (Last 6 Months)
    final List<MonthlyExpenseData> monthlyExpenses = [];
    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final mStart = DateFormat('yyyy-MM-01').format(monthDate);
      final mEnd = DateFormat('yyyy-MM-dd').format(DateTime(monthDate.year, monthDate.month + 1, 0));
      final label = DateFormat('MMM').format(monthDate);

      String mFuelSql = 'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colFuelDate} >= ? AND ${DatabaseTables.colFuelDate} <= ?';
      String mExpSql = 'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colExpenseDate} >= ? AND ${DatabaseTables.colExpenseDate} <= ?';
      List<dynamic> mArgs = [mStart, mEnd];
      if (selectedVehicleId != null && selectedVehicleId != 'all') {
        mFuelSql += ' AND ${DatabaseTables.colVehicleId} = ?';
        mExpSql += ' AND ${DatabaseTables.colVehicleId} = ?';
        mArgs.add(selectedVehicleId);
      }

      final fRes = await db.rawQuery(mFuelSql, mArgs);
      final eRes = await db.rawQuery(mExpSql, mArgs);
      final fVal = (fRes.first['total'] as num?)?.toDouble() ?? 0.0;
      final eVal = (eRes.first['total'] as num?)?.toDouble() ?? 0.0;

      monthlyExpenses.add(MonthlyExpenseData(
        monthLabel: label,
        year: monthDate.year,
        month: monthDate.month,
        fuelExpense: fVal,
        generalExpense: eVal,
      ));
    }

    // 11. Expense Category Breakdown
    final categoryTotals = await _categoryRepository.getCategoryWiseTotals(vehicleId: selectedVehicleId);
    final allCategories = await _categoryRepository.getAllCategories();
    final Map<String, int> categoryColors = {for (var c in allCategories) c.name: c.colorHex};

    final List<CategoryExpenseData> categoryBreakdown = [];
    if (totalExpenses > 0) {
      // Add Fuel as a prominent category
      if (totalFuelExpenses > 0) {
        categoryBreakdown.add(CategoryExpenseData(
          categoryName: 'Fuel',
          amount: totalFuelExpenses,
          percentage: (totalFuelExpenses / totalExpenses) * 100.0,
          colorHex: 0xFFEA580C, // Fuel Orange
        ));
      }

      categoryTotals.forEach((name, amount) {
        if (amount > 0) {
          categoryBreakdown.add(CategoryExpenseData(
            categoryName: name,
            amount: amount,
            percentage: (amount / totalExpenses) * 100.0,
            colorHex: categoryColors[name] ?? 0xFF2563EB,
          ));
        }
      });
    }

    // 12. Recent Expense History (last 5)
    final recentExpenses = await db.query(
      DatabaseTables.expenses,
      where: selectedVehicleId != null && selectedVehicleId != 'all' ? '${DatabaseTables.colVehicleId} = ?' : null,
      whereArgs: selectedVehicleId != null && selectedVehicleId != 'all' ? [selectedVehicleId] : null,
      orderBy: '${DatabaseTables.colExpenseDate} DESC, ${DatabaseTables.colCreatedAt} DESC',
      limit: 5,
    );
    final List<ExpenseModel> recentExpensesList = recentExpenses.map((e) => ExpenseModel.fromMap(e)).toList();

    // 13. Recent Fuel Records (last 5)
    final recentFuel = await db.query(
      DatabaseTables.fuelRecords,
      where: selectedVehicleId != null && selectedVehicleId != 'all' ? '${DatabaseTables.colVehicleId} = ?' : null,
      whereArgs: selectedVehicleId != null && selectedVehicleId != 'all' ? [selectedVehicleId] : null,
      orderBy: '${DatabaseTables.colFuelDate} DESC, ${DatabaseTables.colCreatedAt} DESC',
      limit: 5,
    );
    final List<FuelRecordModel> recentFuelList = recentFuel.map((e) => FuelRecordModel.fromMap(e)).toList();

    // 15. Average Cost per Mile/Kilometer
    // Calculate total tracked distance (max odometer - min odometer for selected vehicle or across vehicles)
    double totalDistanceTracked = 0.0;
    if (selectedVehicleId != null && selectedVehicleId != 'all') {
      final odoRange = await db.rawQuery('''
        SELECT MIN(${DatabaseTables.colOdometer}) as min_odo, MAX(${DatabaseTables.colOdometer}) as max_odo
        FROM ${DatabaseTables.fuelRecords}
        WHERE ${DatabaseTables.colVehicleId} = ?
      ''', [selectedVehicleId]);
      final minOdo = (odoRange.first['min_odo'] as num?)?.toDouble();
      final maxOdo = (odoRange.first['max_odo'] as num?)?.toDouble();
      if (minOdo != null && maxOdo != null && maxOdo > minOdo) {
        totalDistanceTracked = maxOdo - minOdo;
      }
    } else {
      for (final v in allVehicles) {
        final odoRange = await db.rawQuery('''
          SELECT MIN(${DatabaseTables.colOdometer}) as min_odo, MAX(${DatabaseTables.colOdometer}) as max_odo
          FROM ${DatabaseTables.fuelRecords}
          WHERE ${DatabaseTables.colVehicleId} = ?
        ''', [v.id]);
        final minOdo = (odoRange.first['min_odo'] as num?)?.toDouble();
        final maxOdo = (odoRange.first['max_odo'] as num?)?.toDouble();
        if (minOdo != null && maxOdo != null && maxOdo > minOdo) {
          totalDistanceTracked += (maxOdo - minOdo);
        }
      }
    }

    double? avgCostPerDistance;
    if (totalDistanceTracked > 0 && totalExpenses > 0) {
      avgCostPerDistance = totalExpenses / totalDistanceTracked;
    }

    // 16. Vehicle Expense Summary (per vehicle)
    final List<VehicleExpenseSummaryItem> vehicleSummaries = [];
    for (final v in allVehicles) {
      final fRes = await db.rawQuery(
        'SELECT SUM(${DatabaseTables.colTotalCost}) as total FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colVehicleId} = ?',
        [v.id],
      );
      final eRes = await db.rawQuery(
        'SELECT SUM(${DatabaseTables.colAmount}) as total FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colVehicleId} = ?',
        [v.id],
      );
      final fSum = (fRes.first['total'] as num?)?.toDouble() ?? 0.0;
      final eSum = (eRes.first['total'] as num?)?.toDouble() ?? 0.0;

      vehicleSummaries.add(VehicleExpenseSummaryItem(
        vehicle: v,
        totalFuelExpense: fSum,
        totalGeneralExpense: eSum,
        currentOdometer: v.currentOdometer,
      ));
    }

    return DashboardSummaryModel(
      totalExpenses: totalExpenses,
      totalFuelExpenses: totalFuelExpenses,
      totalGeneralExpenses: totalGeneralExpenses,
      currentMonthExpenses: currentMonthExpenses,
      lastMonthExpenses: lastMonthExpenses,
      currentYearExpenses: currentYearExpenses,
      lifetimeExpenses: lifetimeExpenses,
      currentOdometer: currentOdometer,
      totalVehiclesCount: totalVehiclesCount,
      activeVehicle: activeVehicle,
      avgCostPerDistance: avgCostPerDistance,
      totalDistanceTracked: totalDistanceTracked,
      monthlyExpenses: monthlyExpenses,
      categoryBreakdown: categoryBreakdown,
      recentExpenses: recentExpensesList,
      recentFuelRecords: recentFuelList,
      vehicleSummaries: vehicleSummaries,
    );
  }
}
