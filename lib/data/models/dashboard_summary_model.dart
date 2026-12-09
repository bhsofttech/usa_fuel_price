import 'expense_model.dart';
import 'fuel_record_model.dart';
import 'vehicle_model.dart';

class MonthlyExpenseData {
  final String monthLabel; // e.g. "Jan", "Feb" or "2026-01"
  final int year;
  final int month;
  final double fuelExpense;
  final double generalExpense;

  MonthlyExpenseData({
    required this.monthLabel,
    required this.year,
    required this.month,
    required this.fuelExpense,
    required this.generalExpense,
  });

  double get totalExpense => fuelExpense + generalExpense;
}

class CategoryExpenseData {
  final String categoryName;
  final double amount;
  final double percentage;
  final int colorHex;

  CategoryExpenseData({
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.colorHex,
  });
}

class VehicleExpenseSummaryItem {
  final VehicleModel vehicle;
  final double totalFuelExpense;
  final double totalGeneralExpense;
  final double currentOdometer;

  VehicleExpenseSummaryItem({
    required this.vehicle,
    required this.totalFuelExpense,
    required this.totalGeneralExpense,
    required this.currentOdometer,
  });

  double get totalExpense => totalFuelExpense + totalGeneralExpense;
}

class DashboardSummaryModel {
  final double totalExpenses;
  final double totalFuelExpenses;
  final double totalGeneralExpenses;
  final double currentMonthExpenses;
  final double lastMonthExpenses;
  final double currentYearExpenses;
  final double lifetimeExpenses;
  final double currentOdometer;
  final int totalVehiclesCount;
  final VehicleModel? activeVehicle;
  final double? avgCostPerDistance; // Cost per mi or km
  final double totalDistanceTracked;
  final List<MonthlyExpenseData> monthlyExpenses;
  final List<CategoryExpenseData> categoryBreakdown;
  final List<ExpenseModel> recentExpenses;
  final List<FuelRecordModel> recentFuelRecords;
  final List<VehicleExpenseSummaryItem> vehicleSummaries;

  DashboardSummaryModel({
    required this.totalExpenses,
    required this.totalFuelExpenses,
    required this.totalGeneralExpenses,
    required this.currentMonthExpenses,
    required this.lastMonthExpenses,
    required this.currentYearExpenses,
    required this.lifetimeExpenses,
    required this.currentOdometer,
    required this.totalVehiclesCount,
    this.activeVehicle,
    this.avgCostPerDistance,
    this.totalDistanceTracked = 0.0,
    required this.monthlyExpenses,
    required this.categoryBreakdown,
    required this.recentExpenses,
    required this.recentFuelRecords,
    required this.vehicleSummaries,
  });

  double get monthOverMonthChangePercentage {
    if (lastMonthExpenses == 0) {
      return currentMonthExpenses > 0 ? 100.0 : 0.0;
    }
    return ((currentMonthExpenses - lastMonthExpenses) / lastMonthExpenses) * 100.0;
  }
}
