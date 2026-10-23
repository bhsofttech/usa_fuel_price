import 'package:get/get.dart';
import 'package:usa_gas_price/controller/trip_controller.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/services/trip_analytics_service.dart';

class TripAnalyticsController extends GetxController {
  final TripController tripController = Get.isRegistered<TripController>()
      ? Get.find<TripController>()
      : Get.put(TripController());

  // Filter States
  final Rx<TripTimeFilter> selectedTimeFilter = TripTimeFilter.allTime.obs;
  final Rxn<DateTime> customStartDate = Rxn<DateTime>();
  final Rxn<DateTime> customEndDate = Rxn<DateTime>();
  final Rxn<VehicleFuelType> selectedFuelType = Rxn<VehicleFuelType>();
  final RxnString selectedVehicle = RxnString();
  final RxnString selectedOrigin = RxnString();
  final RxnString selectedDestination = RxnString();
  final RxnDouble minCostFilter = RxnDouble();
  final RxnDouble maxCostFilter = RxnDouble();
  final RxnDouble minDistanceFilter = RxnDouble();
  final RxnDouble maxDistanceFilter = RxnDouble();
  final Rx<ExpenseTypeFilter> expenseTypeFilter = ExpenseTypeFilter.all.obs;
  final RxString searchQuery = ''.obs;
  final Rx<TripSortOption> sortOption = TripSortOption.newestFirst.obs;

  // Active View Tab (0: Overview, 1: Fuel & Energy, 2: Routes & Cities, 3: Trip Log)
  final RxInt selectedTab = 0.obs;

  // Cached Calculated Report
  late final Rx<TripAnalyticsReport> report;

  @override
  void onInit() {
    super.onInit();
    // Initialize report
    report = _calculateReport().obs;

    // React to trip list changes or filter updates
    ever(tripController.savedTrips, (_) => _refreshReport());
    ever(selectedTimeFilter, (_) => _refreshReport());
    ever(customStartDate, (_) => _refreshReport());
    ever(customEndDate, (_) => _refreshReport());
    ever(selectedFuelType, (_) => _refreshReport());
    ever(selectedVehicle, (_) => _refreshReport());
    ever(selectedOrigin, (_) => _refreshReport());
    ever(selectedDestination, (_) => _refreshReport());
    ever(minCostFilter, (_) => _refreshReport());
    ever(maxCostFilter, (_) => _refreshReport());
    ever(minDistanceFilter, (_) => _refreshReport());
    ever(maxDistanceFilter, (_) => _refreshReport());
    ever(expenseTypeFilter, (_) => _refreshReport());
    ever(searchQuery, (_) => _refreshReport());
    ever(sortOption, (_) => _refreshReport());
  }

  void _refreshReport() {
    report.value = _calculateReport();
  }

  TripAnalyticsReport _calculateReport() {
    return TripAnalyticsService.generateReport(
      allTrips: tripController.savedTrips.toList(),
      timeFilter: selectedTimeFilter.value,
      customStartDate: customStartDate.value,
      customEndDate: customEndDate.value,
      fuelTypeFilter: selectedFuelType.value,
      vehicleFilter: selectedVehicle.value,
      originCityFilter: selectedOrigin.value,
      destinationCityFilter: selectedDestination.value,
      minCostFilter: minCostFilter.value,
      maxCostFilter: maxCostFilter.value,
      minDistanceFilter: minDistanceFilter.value,
      maxDistanceFilter: maxDistanceFilter.value,
      expenseTypeFilter: expenseTypeFilter.value,
      searchQuery: searchQuery.value,
      sortOption: sortOption.value,
      userTimezone: tripController.userTimezone.value,
    );
  }

  void setTimeFilter(TripTimeFilter filter) {
    selectedTimeFilter.value = filter;
    if (filter != TripTimeFilter.custom) {
      customStartDate.value = null;
      customEndDate.value = null;
    }
  }

  void setCustomDateRange(DateTime start, DateTime end) {
    customStartDate.value = start;
    customEndDate.value = end;
    selectedTimeFilter.value = TripTimeFilter.custom;
  }

  void setFuelType(VehicleFuelType? type) {
    selectedFuelType.value = type;
  }

  void setVehicle(String? vehicle) {
    selectedVehicle.value = vehicle;
  }

  void setOrigin(String? origin) {
    selectedOrigin.value = origin;
  }

  void setDestination(String? destination) {
    selectedDestination.value = destination;
  }

  void setCostRange(double? min, double? max) {
    minCostFilter.value = min;
    maxCostFilter.value = max;
  }

  void setDistanceRange(double? min, double? max) {
    minDistanceFilter.value = min;
    maxDistanceFilter.value = max;
  }

  void setExpenseType(ExpenseTypeFilter type) {
    expenseTypeFilter.value = type;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setSortOption(TripSortOption option) {
    sortOption.value = option;
  }

  void resetAllFilters() {
    selectedTimeFilter.value = TripTimeFilter.allTime;
    customStartDate.value = null;
    customEndDate.value = null;
    selectedFuelType.value = null;
    selectedVehicle.value = null;
    selectedOrigin.value = null;
    selectedDestination.value = null;
    minCostFilter.value = null;
    maxCostFilter.value = null;
    minDistanceFilter.value = null;
    maxDistanceFilter.value = null;
    expenseTypeFilter.value = ExpenseTypeFilter.all;
    searchQuery.value = '';
    sortOption.value = TripSortOption.newestFirst;
  }

  int get activeFilterCount {
    int count = 0;
    if (selectedTimeFilter.value != TripTimeFilter.allTime) count++;
    if (selectedFuelType.value != null) count++;
    if (selectedVehicle.value != null && selectedVehicle.value!.isNotEmpty) count++;
    if (selectedOrigin.value != null && selectedOrigin.value!.isNotEmpty) count++;
    if (selectedDestination.value != null && selectedDestination.value!.isNotEmpty) count++;
    if (minCostFilter.value != null || maxCostFilter.value != null) count++;
    if (minDistanceFilter.value != null || maxDistanceFilter.value != null) count++;
    if (expenseTypeFilter.value != ExpenseTypeFilter.all) count++;
    if (searchQuery.value.trim().isNotEmpty) count++;
    return count;
  }

  // --- Dynamic Option Lists from Saved Trips ---
  List<String> get availableVehicles {
    final set = <String>{};
    for (final trip in tripController.savedTrips) {
      if (trip.vehicleName != null && trip.vehicleName!.trim().isNotEmpty) {
        set.add(trip.vehicleName!.trim());
      }
    }
    return set.toList()..sort();
  }

  List<String> get availableOriginCities {
    final set = <String>{};
    for (final trip in tripController.savedTrips) {
      set.add(trip.fromCity.displayName);
    }
    return set.toList()..sort();
  }

  List<String> get availableDestinationCities {
    final set = <String>{};
    for (final trip in tripController.savedTrips) {
      set.add(trip.toCity.displayName);
    }
    return set.toList()..sort();
  }
}
