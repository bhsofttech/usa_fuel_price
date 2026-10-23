import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/services/routing_service.dart';

class TripController extends GetxController {
  static const String _storageKey = 'user_saved_route_trips';
  static const String _prefFuelPricePrefix = 'user_pref_fuel_price_';
  static const String _prefEfficiencyPrefix = 'user_pref_efficiency_';
  static const String _prefTimezoneKey = 'user_pref_timezone';

  final RxList<TripModel> savedTrips = <TripModel>[].obs;
  final RxBool isLoadingTrips = false.obs;
  final RxString userTimezone = ''.obs;

  // City Search State
  final RxBool isSearchingCities = false.obs;
  final RxBool isLoadingMoreCities = false.obs;
  final RxList<CityLocation> citySearchResults = <CityLocation>[].obs;
  final RxString citySearchError = ''.obs;
  final RxList<String> availableStates = <String>[].obs;
  final RxString selectedStateFilter = ''.obs;
  final RxInt totalCityMatches = 0.obs;

  // Route Distance State
  final RxBool isCalculatingDistance = false.obs;
  final RxString routeCalculationError = ''.obs;

  // --- Dynamic Summary Metrics for Quick Access ---
  double get totalEstimatedCost {
    return savedTrips.fold(0.0, (sum, trip) {
      final cost = trip.totalTripCost;
      return sum + (cost.isNaN || cost.isInfinite ? 0.0 : cost);
    });
  }

  double get totalActualExpense {
    return savedTrips.where((t) => t.hasActualExpense).fold(0.0, (sum, trip) {
      final expense = trip.actualExpense ?? 0.0;
      return sum + (expense.isNaN || expense.isInfinite ? 0.0 : expense);
    });
  }

  bool get hasAnyActualExpenses => savedTrips.any((t) => t.hasActualExpense);

  int get totalTripsCount => savedTrips.length;

  double get totalDistanceMiles {
    return savedTrips.fold(0.0, (sum, trip) {
      final dist = trip.effectiveDistanceMiles;
      return sum + (dist.isNaN || dist.isInfinite ? 0.0 : dist);
    });
  }

  double get averageCostPerTrip =>
      totalTripsCount > 0 ? totalEstimatedCost / totalTripsCount : 0.0;

  double get averageDistancePerTrip =>
      totalTripsCount > 0 ? totalDistanceMiles / totalTripsCount : 0.0;

  double get averageCostPerMile =>
      totalDistanceMiles > 0 ? totalEstimatedCost / totalDistanceMiles : 0.0;

  Completer<void>? _initCompleter;

  @override
  void onInit() {
    super.onInit();
    _initCompleter = Completer<void>();
    _initController();
  }

  Future<void> _initController() async {
    try {
      await _loadUserTimezone();
      await loadTrips();
      await loadStates();
      final list = await RoutingService.searchUSCities('');
      if (citySearchResults.isEmpty) {
        citySearchResults.assignAll(list);
      }
    } catch (_) {
    } finally {
      if (_initCompleter != null && !_initCompleter!.isCompleted) {
        _initCompleter!.complete();
      }
    }
  }

  Future<void> ensureInitialized() async {
    if (_initCompleter != null) {
      await _initCompleter!.future;
    }
  }

  Future<void> _loadUserTimezone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userTimezone.value = prefs.getString(_prefTimezoneKey) ?? '';
    } catch (_) {}
  }

  Future<void> setUserTimezone(String tzName) async {
    userTimezone.value = tzName;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefTimezoneKey, tzName);
    } catch (_) {}
  }

  Future<void> loadStates() async {
    try {
      final states = await RoutingService.getUSStates();
      availableStates.assignAll(states);
    } catch (_) {}
  }

  /// Loads user-saved trips from SharedPreferences
  Future<void> loadTrips() async {
    try {
      isLoadingTrips.value = true;
      final prefs = await SharedPreferences.getInstance();
      final String? rawData = prefs.getString(_storageKey);

      if (rawData != null && rawData.isNotEmpty) {
        final List<dynamic> list = json.decode(rawData);
        final loaded = list
            .map((item) => TripModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
        // Requirement 1: Sort by most recently created trips first by default
        loaded.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        savedTrips.assignAll(loaded);
      } else if (savedTrips.isEmpty) {
        savedTrips.clear();
      }
    } catch (e) {
      debugPrint('TripController.loadTrips error: $e');
    } finally {
      isLoadingTrips.value = false;
    }
  }

  /// Saves a newly created trip
  Future<bool> saveTrip(TripModel trip) async {
    await ensureInitialized();
    try {
      // Remove any existing with same id if any
      savedTrips.removeWhere((t) => t.id == trip.id);
      savedTrips.add(trip);

      // Sort newest created first by default
      savedTrips.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await _persistTrips();
      // Save last used preferences for fuel price and efficiency
      await saveLastFuelPrice(trip.fuelType, trip.fuelPrice);
      await saveLastFuelEfficiency(trip.fuelType, trip.fuelEfficiency);
      return true;
    } catch (e) {
      debugPrint('TripController.saveTrip error: $e');
      return false;
    }
  }

  /// Updates an existing trip while strictly preserving its original creation timestamp
  Future<bool> updateTrip(TripModel trip) async {
    await ensureInitialized();
    try {
      final index = savedTrips.indexWhere((t) => t.id == trip.id);
      final originalCreatedAt = index != -1 ? savedTrips[index].createdAt : trip.createdAt;

      final updatedTrip = trip.copyWith(
        createdAt: originalCreatedAt,
        updatedAt: DateTime.now(),
      );

      if (index != -1) {
        savedTrips[index] = updatedTrip;
      } else {
        savedTrips.add(updatedTrip);
      }

      // Maintain sort order by creation timestamp
      savedTrips.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await _persistTrips();
      await saveLastFuelPrice(trip.fuelType, trip.fuelPrice);
      await saveLastFuelEfficiency(trip.fuelType, trip.fuelEfficiency);
      return true;
    } catch (e) {
      debugPrint('TripController.updateTrip error: $e');
      return false;
    }
  }

  /// Deletes a trip with the given ID
  Future<bool> deleteTrip(String tripId) async {
    await ensureInitialized();
    try {
      savedTrips.removeWhere((t) => t.id == tripId);
      await _persistTrips();
      return true;
    } catch (e) {
      debugPrint('TripController.deleteTrip error: $e');
      return false;
    }
  }

  Future<void> _persistTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = savedTrips.map((t) => t.toJson()).toList();
    await prefs.setString(_storageKey, json.encode(jsonList));
  }

  // --- User Preferences for Fuel Price & Efficiency ---
  Future<void> saveLastFuelPrice(VehicleFuelType type, double price) async {
    if (price <= 0) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('$_prefFuelPricePrefix${type.name}', price);
    } catch (e) {
      debugPrint('saveLastFuelPrice error: $e');
    }
  }

  Future<double?> getLastFuelPrice(VehicleFuelType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble('$_prefFuelPricePrefix${type.name}');
    } catch (e) {
      return null;
    }
  }

  Future<void> saveLastFuelEfficiency(
      VehicleFuelType type, double efficiency) async {
    if (efficiency <= 0) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('$_prefEfficiencyPrefix${type.name}', efficiency);
    } catch (e) {
      debugPrint('saveLastFuelEfficiency error: $e');
    }
  }

  Future<double?> getLastFuelEfficiency(VehicleFuelType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble('$_prefEfficiencyPrefix${type.name}');
    } catch (e) {
      return null;
    }
  }

  // --- Local Offline City Search with State Filter & Pagination ---
  Future<List<CityLocation>> searchCities(
    String query, {
    String? stateFilter,
    int limit = 50,
    int offset = 0,
    CityLocation? disabledCity,
    bool append = false,
  }) async {
    citySearchError.value = '';

    if (!append) {
      isSearchingCities.value = true;
    } else {
      isLoadingMoreCities.value = true;
    }

    try {
      final results = await RoutingService.searchUSCities(
        query,
        stateFilter: stateFilter,
        limit: limit,
        offset: offset,
        excludeCity: disabledCity,
      );

      final total = await RoutingService.countMatchingCities(
        query,
        stateFilter: stateFilter,
        excludeCity: disabledCity,
      );
      totalCityMatches.value = total;

      if (append) {
        citySearchResults.addAll(results);
      } else {
        citySearchResults.assignAll(results);
      }
      return results;
    } on RoutingException catch (e) {
      citySearchError.value = e.message;
      if (!append) citySearchResults.clear();
      return [];
    } catch (e) {
      citySearchError.value = 'Failed to search cities: \$e';
      if (!append) citySearchResults.clear();
      return [];
    } finally {
      isSearchingCities.value = false;
      isLoadingMoreCities.value = false;
    }
  }

  // --- Dynamic Route Distance Calculation ---
  Future<double?> calculateDistance({
    required CityLocation from,
    required CityLocation to,
  }) async {
    routeCalculationError.value = '';
    isCalculatingDistance.value = true;

    try {
      final distance = await RoutingService.calculateDrivingDistance(
        from: from,
        to: to,
      );
      routeCalculationError.value = '';
      return distance;
    } on RoutingException catch (e) {
      routeCalculationError.value = e.message;
      return null;
    } catch (e) {
      routeCalculationError.value =
          'Failed to calculate route distance. Please retry.';
      return null;
    } finally {
      isCalculatingDistance.value = false;
    }
  }
}
