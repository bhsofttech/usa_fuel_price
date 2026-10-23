import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:usa_gas_price/model/trip_model.dart';

/// Service managing the local offline USA city dataset and geographic distance calculations.
///
/// **Data Source & Coverage:**
/// - Embedded local dataset: `assets/data/us_cities.json`
/// - Derived from comprehensive US Census Bureau Gazetteer and official geographic databases.
/// - Contains 29,738 incorporated cities, towns, villages, and communities across all 50 states,
///   the District of Columbia, and US territories.
/// - Completely offline: requires no network requests, no API keys, and no external routing services.
class CityDataService {
  CityDataService._();
  static final CityDataService instance = CityDataService._();

  List<CityLocation> _allCities = [];
  final Map<String, List<CityLocation>> _citiesByState = {};
  List<String> _states = [];
  bool _isLoaded = false;
  bool _isLoading = false;

  bool get isLoaded => _isLoaded;
  List<CityLocation> get allCities => _allCities;
  List<String> get states => _states;
  int get totalCitiesCount => _allCities.length;

  /// Returns all cities for a specific US state (e.g. "Ohio", "California")
  List<CityLocation> getCitiesForState(String state) {
    return _citiesByState[state] ?? [];
  }

  // Curated list of major/popular US cities displayed before user enters search query
  static const List<String> _popularCityKeys = [
    'new york_ny',
    'los angeles_ca',
    'chicago_il',
    'houston_tx',
    'phoenix_az',
    'philadelphia_pa',
    'san antonio_tx',
    'san diego_ca',
    'dallas_tx',
    'austin_tx',
    'jacksonville_fl',
    'san jose_ca',
    'columbus_oh',
    'charlotte_nc',
    'indianapolis_in',
    'san francisco_ca',
    'seattle_wa',
    'denver_co',
    'washington_dc',
    'boston_ma',
    'el paso_tx',
    'nashville_tn',
    'detroit_mi',
    'portland_or',
    'las vegas_nv',
    'oklahoma city_ok',
    'memphis_tn',
    'louisville_ky',
    'baltimore_md',
    'milwaukee_wi',
    'albuquerque_nm',
    'tucson_az',
    'fresno_ca',
    'sacramento_ca',
    'mesa_az',
    'kansas city_mo',
    'atlanta_ga',
    'omaha_ne',
    'colorado springs_co',
    'raleigh_nc',
    'miami_fl',
    'tampa_fl',
    'orlando_fl',
    'cleveland_oh',
    'minneapolis_mn',
    'honolulu_hi',
    'anchorage_ak',
  ];

  List<CityLocation> _popularCities = [];

  /// Loads the embedded JSON asset into memory once
  Future<void> ensureLoaded() async {
    if (_isLoaded) return;
    if (_isLoading) {
      while (_isLoading) {
        await Future.delayed(const Duration(milliseconds: 20));
      }
      return;
    }

    _isLoading = true;
    try {
      final jsonStr = await rootBundle.loadString('assets/data/us_cities.json');
      final List<dynamic> rawList = json.decode(jsonStr);
      _allCities = rawList
          .map((e) => CityLocation.fromJson(e as Map<String, dynamic>))
          .toList();

      // Build quick lookup for popular cities
      final Map<String, CityLocation> map = {
        for (var c in _allCities)
          '${c.name.toLowerCase()}_${c.stateCode.toLowerCase()}': c
      };

      _popularCities = _popularCityKeys
          .map((k) => map[k])
          .whereType<CityLocation>()
          .toList();

      // Group all cities by state for complete state-wise coverage
      _citiesByState.clear();
      for (final city in _allCities) {
        if (city.state.isNotEmpty) {
          _citiesByState.putIfAbsent(city.state, () => []).add(city);
        }
      }
      _states = _citiesByState.keys.toList()..sort();
      for (final list in _citiesByState.values) {
        list.sort((a, b) => a.name.compareTo(b.name));
      }

      _isLoaded = true;
      debugPrint(
          'CityDataService: Loaded ${_allCities.length} US cities across ${_states.length} states/territories offline successfully.');
    } catch (e) {
      debugPrint('CityDataService.ensureLoaded error: $e');
    } finally {
      _isLoading = false;
    }
  }

  /// Searches cities locally by name, state code, or full state name with optional state filter.
  ///
  /// - Fast local execution (< 5 ms across 29,700+ records).
  /// - Supports complete state-wise filtering or nationwide search.
  /// - Supports offset/limit pagination to smoothly browse all 29,738 cities.
  /// - Excludes [excludeCity] so starting city and destination cannot be identical.
  List<CityLocation> searchCities(
    String query, {
    String? stateFilter,
    int limit = 50,
    int offset = 0,
    CityLocation? excludeCity,
  }) {
    if (!_isLoaded || _allCities.isEmpty) return [];

    final trimmed = query.trim().toLowerCase();
    final bool hasStateFilter = stateFilter != null &&
        stateFilter.isNotEmpty &&
        stateFilter != 'All States';

    // Source list to search/filter from
    final List<CityLocation> sourceList = hasStateFilter
        ? (_citiesByState[stateFilter] ?? [])
        : _allCities;

    // When query is empty: Return state cities or popular first + alphabetical nationwide
    if (trimmed.isEmpty) {
      List<CityLocation> baseList;
      if (hasStateFilter) {
        baseList = sourceList;
      } else {
        // Nationwide: Show popular cities first, followed by remainder of all cities
        final Set<CityLocation> popularSet = _popularCities.toSet();
        final List<CityLocation> remainder =
            _allCities.where((c) => !popularSet.contains(c)).toList();
        baseList = [..._popularCities, ...remainder];
      }

      final filtered = excludeCity == null
          ? baseList
          : baseList.where((c) => c != excludeCity).toList();

      if (offset >= filtered.length) return [];
      final end = math.min(offset + limit, filtered.length);
      return filtered.sublist(offset, end);
    }

    // High priority: City name begins with query (prefix matches)
    final List<CityLocation> prefixMatches = [];
    // Secondary priority: City name contains query or state matches
    final List<CityLocation> secondaryMatches = [];

    // Support searching "Austin, TX" or "Austin TX"
    final cleanQuery =
        trimmed.replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ');

    for (final city in sourceList) {
      if (excludeCity != null && city == excludeCity) continue;

      final nameLower = city.name.toLowerCase();
      final stateCodeLower = city.stateCode.toLowerCase();
      final stateNameLower = city.state.toLowerCase();
      final combined = '$nameLower $stateCodeLower';

      if (nameLower.startsWith(trimmed) || combined.startsWith(cleanQuery)) {
        prefixMatches.add(city);
      } else if (nameLower.contains(trimmed) ||
          combined.contains(cleanQuery) ||
          (!hasStateFilter &&
              (stateNameLower.startsWith(trimmed) ||
                  stateCodeLower == trimmed))) {
        secondaryMatches.add(city);
      }
    }

    final allMatches = [...prefixMatches, ...secondaryMatches];
    if (offset >= allMatches.length) return [];
    final end = math.min(offset + limit, allMatches.length);
    return allMatches.sublist(offset, end);
  }

  /// Returns total count of matching cities for pagination and UI counters
  int countMatches(
    String query, {
    String? stateFilter,
    CityLocation? excludeCity,
  }) {
    if (!_isLoaded || _allCities.isEmpty) return 0;

    final trimmed = query.trim().toLowerCase();
    final bool hasStateFilter = stateFilter != null &&
        stateFilter.isNotEmpty &&
        stateFilter != 'All States';

    final List<CityLocation> sourceList = hasStateFilter
        ? (_citiesByState[stateFilter] ?? [])
        : _allCities;

    if (trimmed.isEmpty) {
      if (excludeCity == null) return sourceList.length;
      return sourceList.where((c) => c != excludeCity).length;
    }

    final cleanQuery =
        trimmed.replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ');
    int count = 0;

    for (final city in sourceList) {
      if (excludeCity != null && city == excludeCity) continue;

      final nameLower = city.name.toLowerCase();
      final stateCodeLower = city.stateCode.toLowerCase();
      final stateNameLower = city.state.toLowerCase();
      final combined = '$nameLower $stateCodeLower';

      if (nameLower.startsWith(trimmed) ||
          combined.startsWith(cleanQuery) ||
          nameLower.contains(trimmed) ||
          combined.contains(cleanQuery) ||
          (!hasStateFilter &&
              (stateNameLower.startsWith(trimmed) ||
                  stateCodeLower == trimmed))) {
        count++;
      }
    }

    return count;
  }

  /// Calculates the approximate straight-line distance in statute miles between two cities
  /// using the Haversine spherical trigonometry formula.
  ///
  /// - Earth radius: 3958.7613 statute miles
  /// - Operates 100% offline without any network requests or external routing APIs.
  /// - Returns distance in miles rounded to 1 decimal place.
  double calculateStraightLineDistanceMiles({
    required CityLocation from,
    required CityLocation to,
  }) {
    // Prevent same city selection
    if (from == to ||
        (from.name.toLowerCase() == to.name.toLowerCase() &&
            (from.stateCode.isNotEmpty && to.stateCode.isNotEmpty
                ? from.stateCode.toLowerCase() == to.stateCode.toLowerCase()
                : from.state.toLowerCase() == to.state.toLowerCase()))) {
      throw ArgumentError(
          'Starting city and destination cannot be the same location.');
    }

    // Validate coordinates
    if (from.lat == 0.0 && from.lon == 0.0) {
      throw ArgumentError('Starting city "${from.name}" has missing coordinates.');
    }
    if (to.lat == 0.0 && to.lon == 0.0) {
      throw ArgumentError('Destination city "${to.name}" has missing coordinates.');
    }

    const double earthRadiusMiles = 3958.7613; // Statute miles

    final dLat = (to.lat - from.lat) * math.pi / 180.0;
    final dLon = (to.lon - from.lon) * math.pi / 180.0;

    final lat1Rad = from.lat * math.pi / 180.0;
    final lat2Rad = to.lat * math.pi / 180.0;

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final distance = earthRadiusMiles * c;

    if (distance <= 0.0) {
      throw ArgumentError('Calculated distance between locations is zero.');
    }

    return double.parse(distance.toStringAsFixed(1));
  }
}
