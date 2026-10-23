import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/services/city_data_service.dart';

class RoutingException implements Exception {
  final String message;
  RoutingException(this.message);

  @override
  String toString() => message;
}

/// Offline routing and city lookup service.
///
/// **Notice**:
/// - Operates 100% locally on-device without external APIs (no Google Maps, OSM, OSRM, GraphHopper).
/// - Calculations return the **approximate straight-line distance** in statute miles via the Haversine formula.
class RoutingService {
  /// Returns all available US states and territories
  static Future<List<String>> getUSStates() async {
    try {
      await CityDataService.instance.ensureLoaded();
      return CityDataService.instance.states;
    } catch (e) {
      debugPrint('RoutingService.getUSStates error: $e');
      return [];
    }
  }

  /// Searches for US cities matching the given query from the embedded offline dataset
  static Future<List<CityLocation>> searchUSCities(
    String query, {
    String? stateFilter,
    int limit = 50,
    int offset = 0,
    CityLocation? excludeCity,
  }) async {
    try {
      await CityDataService.instance.ensureLoaded();
      return CityDataService.instance.searchCities(
        query,
        stateFilter: stateFilter,
        limit: limit,
        offset: offset,
        excludeCity: excludeCity,
      );
    } catch (e) {
      debugPrint('RoutingService.searchUSCities error: $e');
      throw RoutingException('Failed to load local city data: $e');
    }
  }

  /// Returns total count of matching cities
  static Future<int> countMatchingCities(
    String query, {
    String? stateFilter,
    CityLocation? excludeCity,
  }) async {
    try {
      await CityDataService.instance.ensureLoaded();
      return CityDataService.instance.countMatches(
        query,
        stateFilter: stateFilter,
        excludeCity: excludeCity,
      );
    } catch (e) {
      debugPrint('RoutingService.countMatchingCities error: $e');
      return 0;
    }
  }

  /// Calculates the approximate straight-line distance in miles between two US cities locally
  static Future<double> calculateDrivingDistance({
    required CityLocation from,
    required CityLocation to,
  }) async {
    try {
      await CityDataService.instance.ensureLoaded();
      return CityDataService.instance.calculateStraightLineDistanceMiles(
        from: from,
        to: to,
      );
    } on ArgumentError catch (e) {
      throw RoutingException(e.message.toString());
    } catch (e) {
      debugPrint('RoutingService.calculateDrivingDistance error: $e');
      throw RoutingException(
          'Failed to calculate distance: ${e.toString().replaceAll("Exception: ", "")}');
    }
  }
}
