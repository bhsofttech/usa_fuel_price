import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:usa_gas_price/data/world_cities_data.dart';
import 'package:usa_gas_price/model/time_info.dart';
import 'package:usa_gas_price/services/city_data_service.dart';

class TimeController extends GetxController {
  // Existing USA specific list (preserved for backwards-compatibility)
  List<Timeinfo> usaTimeInfo = [];

  // Map to hold data for each continent/tab
  // Keys: 'All', 'USA', 'Europe', 'North America', 'South America', 'Australia', 'Asia', 'Africa'
  Map<String, List<Timeinfo>> continentData = {};

  // Loading states for regions
  Map<String, bool> continentLoading = {};

  // Favorites list
  List<Timeinfo> favorites = [];

  // Search state
  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  List<Timeinfo> searchResults = [];
  bool isSearching = false;

  RxBool showLoading = false.obs;
  RxBool showFavouritesLoading = false.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  static const Map<String, String> timezoneAliases = {
    'Europe/Tirana': 'Europe/Tirane',
    'Asia/Yangon': 'Asia/Rangoon',
    'Asia/Calcutta': 'Asia/Kolkata',
    'Asia/Katmandu': 'Asia/Kathmandu',
    'Asia/Saigon': 'Asia/Ho_Chi_Minh',
    'America/Buenos_Aires': 'America/Argentina/Buenos_Aires',
    'US/Eastern': 'America/New_York',
    'US/Central': 'America/Chicago',
    'US/Mountain': 'America/Denver',
    'US/Pacific': 'America/Los_Angeles',
    'US/Alaska': 'America/Anchorage',
    'US/Hawaii': 'Pacific/Honolulu',
    'UTC': 'UTC',
    'GMT': 'UTC',
  };

  /// Safely resolves an IANA tz.Location with alias mapping and world city fallback
  tz.Location safeGetLocation(
    String? timezoneId, {
    String? cityName,
    String? countryName,
    String? stateName,
  }) {
    if (timezoneId != null && timezoneId.isNotEmpty) {
      final mappedId = timezoneAliases[timezoneId] ?? timezoneId;
      try {
        return tz.getLocation(mappedId);
      } catch (_) {}
    }

    final cityLower = cityName?.trim().toLowerCase();

    if (cityLower != null && cityLower.isNotEmpty) {
      for (final wc in WorldCitiesData.allCities) {
        if (wc.city.trim().toLowerCase() == cityLower) {
          final mappedId = timezoneAliases[wc.timezoneId] ?? wc.timezoneId;
          try {
            return tz.getLocation(mappedId);
          } catch (_) {}
        }
      }
    }

    if (stateName != null && stateName.isNotEmpty) {
      final stateTz = WorldCitiesData.usStateTimezones[stateName];
      if (stateTz != null) {
        try {
          return tz.getLocation(stateTz);
        } catch (_) {}
      }
    }

    if (cityLower != null && cityLower.isNotEmpty) {
      for (final k in tz.timeZoneDatabase.locations.keys) {
        final locCity = k.split('/').last.replaceAll('_', ' ').toLowerCase();
        if (locCity == cityLower) {
          try {
            return tz.getLocation(k);
          } catch (_) {}
        }
      }
    }

    try {
      return tz.getLocation('UTC');
    } catch (_) {
      return tz.local;
    }
  }

  /// Refreshes/enriches a Timeinfo with current time, accurate timezone, and metadata
  void resolveAndEnrichTimeinfo(Timeinfo item) {
    final cityLower = item.city.trim().toLowerCase();
    WorldCity? matchedWc;
    for (final wc in WorldCitiesData.allCities) {
      if (wc.city.trim().toLowerCase() == cityLower) {
        matchedWc = wc;
        break;
      }
    }

    if (matchedWc != null) {
      item.timezoneId ??= matchedWc.timezoneId;
      if (item.flag == null || item.flag!.isEmpty || item.flag == '🌐') {
        item.flag = matchedWc.flag;
      }
      if (item.country.isEmpty) item.country = matchedWc.country;
      item.state ??= matchedWc.state;
      item.region ??= matchedWc.region;
    }

    final loc = safeGetLocation(
      item.timezoneId,
      cityName: item.city,
      countryName: item.country,
      stateName: item.state,
    );
    item.timezoneId = loc.name;

    final nowInTz = tz.TZDateTime.now(loc);
    item.timerCurrentTime = nowInTz;
    item.time = DateFormat('HH:mm').format(nowInTz);

    final offset = nowInTz.timeZoneOffset;
    final offsetHours = offset.inHours;
    final offsetMins = (offset.inMinutes % 60).abs();
    final sign = offsetHours >= 0 ? '+' : '-';
    item.utcOffset =
        'UTC$sign${offsetHours.abs()}${offsetMins > 0 ? ':${offsetMins.toString().padLeft(2, '0')}' : ''}';

    final localNow = DateTime.now();
    final diffMinutes = offset.inMinutes - localNow.timeZoneOffset.inMinutes;
    final absDiff = diffMinutes.abs();
    final dHours = absDiff ~/ 60;
    final dMins = absDiff % 60;
    if (diffMinutes == 0) {
      item.timeDiff = 'Same time';
    } else {
      final s = diffMinutes > 0 ? '+' : '-';
      if (dHours > 0 && dMins > 0) {
        item.timeDiff = '$s${dHours}h ${dMins}m';
      } else if (dHours > 0) {
        item.timeDiff = '$s${dHours}h';
      } else {
        item.timeDiff = '$s${dMins}m';
      }
    }

    item.isFavourit =
        favorites.any((f) => f.city.trim().toLowerCase() == cityLower);
  }

  /// Create a complete, enriched Timeinfo model from location & timezone
  Timeinfo createTimeinfoFromLocation({
    required String city,
    required String country,
    String? state,
    required String region,
    required String timezoneId,
    String flag = '🌐',
  }) {
    final location = safeGetLocation(
      timezoneId,
      cityName: city,
      countryName: country,
      stateName: state,
    );

    final nowInTz = tz.TZDateTime.now(location);
    final timeStr = DateFormat('HH:mm').format(nowInTz);

    final offset = nowInTz.timeZoneOffset;
    final offsetHours = offset.inHours;
    final offsetMins = (offset.inMinutes % 60).abs();
    final sign = offsetHours >= 0 ? '+' : '-';
    final offsetStr =
        'UTC$sign${offsetHours.abs()}${offsetMins > 0 ? ':${offsetMins.toString().padLeft(2, '0')}' : ''}';

    final localNow = DateTime.now();
    final diffMinutes = offset.inMinutes - localNow.timeZoneOffset.inMinutes;
    final absDiff = diffMinutes.abs();
    final dHours = absDiff ~/ 60;
    final dMins = absDiff % 60;
    String diffStr;
    if (diffMinutes == 0) {
      diffStr = 'Same time';
    } else {
      final s = diffMinutes > 0 ? '+' : '-';
      if (dHours > 0 && dMins > 0) {
        diffStr = '$s${dHours}h ${dMins}m';
      } else if (dHours > 0) {
        diffStr = '$s${dHours}h';
      } else {
        diffStr = '$s${dMins}m';
      }
    }

    final isFav =
        favorites.any((f) => f.city.trim().toLowerCase() == city.trim().toLowerCase());

    return Timeinfo(
      city: city,
      country: country,
      state: state,
      region: region,
      timezoneId: location.name,
      flag: flag,
      time: timeStr,
      timerCurrentTime: nowInTz,
      utcOffset: offsetStr,
      timeDiff: diffStr,
      isFavourit: isFav,
    );
  }

  /// Fetch time data for a given region/continent
  Future<void> fetchContinentTime(String regionKey) async {
    try {
      continentLoading[regionKey] = true;
      update();

      List<Timeinfo> extracted = _getTimeinfoListForRegion(regionKey);
      continentData[regionKey] = extracted;
      _syncFavoritesWithList(extracted);

      continentLoading[regionKey] = false;

      if (_timer == null || !_timer!.isActive) {
        _startTimer();
      }

      update();
    } catch (e) {
      debugPrint("Error fetching $regionKey: $e");
      continentLoading[regionKey] = false;
      update();
    }
  }

  /// Preserved for USATimeScreen compatibility
  Future<void> fetchTime() async {
    try {
      showLoading.value = true;
      update();

      usaTimeInfo = _getTimeinfoListForRegion('USA');
      _syncFavoritesWithList(usaTimeInfo);

      if (_timer == null || !_timer!.isActive) {
        _startTimer();
      }

      showLoading.value = false;
      update();
    } catch (e) {
      debugPrint("Error fetching USA time: $e");
      showLoading.value = false;
      update();
    }
  }

  /// Build city list for a given region (or all regions)
  List<Timeinfo> _getTimeinfoListForRegion(String regionKey) {
    List<Timeinfo> results = [];
    final Set<String> addedCityKeys = {};

    // 1. Curated primary cities
    Iterable<WorldCity> primary;
    if (regionKey == 'All') {
      primary = WorldCitiesData.allCities;
    } else {
      primary =
          WorldCitiesData.allCities.where((c) => c.region == regionKey);
    }

    for (final wc in primary) {
      final key = wc.city.trim().toLowerCase();
      if (!addedCityKeys.contains(key)) {
        addedCityKeys.add(key);
        results.add(createTimeinfoFromLocation(
          city: wc.city,
          country: wc.country,
          state: wc.state,
          region: wc.region,
          timezoneId: wc.timezoneId,
          flag: wc.flag,
        ));
      }
    }

    // 2. Supplement with any additional IANA database keys so nothing is missed
    final allKeys = tz.timeZoneDatabase.locations.keys.toList();
    Iterable<String> ianaLocations = [];

    if (regionKey == 'Europe') {
      ianaLocations = allKeys.where((k) => k.startsWith('Europe/'));
    } else if (regionKey == 'Asia') {
      ianaLocations = allKeys
          .where((k) => k.startsWith('Asia/') || k.startsWith('Indian/'));
    } else if (regionKey == 'Africa') {
      ianaLocations = allKeys.where((k) => k.startsWith('Africa/'));
    } else if (regionKey == 'Australia') {
      ianaLocations = allKeys.where((k) =>
          k.startsWith('Australia/') ||
          k.startsWith('Pacific/') ||
          k.startsWith('Antarctica/'));
    } else if (regionKey == 'North America') {
      ianaLocations =
          allKeys.where((k) => k.startsWith('America/') && !_isSouthAmerica(k));
    } else if (regionKey == 'South America') {
      ianaLocations =
          allKeys.where((k) => k.startsWith('America/') && _isSouthAmerica(k));
    } else if (regionKey == 'USA') {
      ianaLocations = allKeys.where((k) => _isUSA(k));
    }

    for (String iana in ianaLocations) {
      try {
        String cityName = iana.split('/').last.replaceAll('_', ' ');
        final key = cityName.trim().toLowerCase();
        if (!addedCityKeys.contains(key)) {
          addedCityKeys.add(key);
          results.add(createTimeinfoFromLocation(
            city: cityName,
            country: regionKey,
            region: regionKey,
            timezoneId: iana,
            flag: _getFlagForRegion(regionKey),
          ));
        }
      } catch (e) {
        debugPrint("Error loading IANA location: $iana ($e)");
      }
    }

    // Sort alphabetically by city name for optimal UX
    results.sort((a, b) => a.city.compareTo(b.city));

    return results;
  }

  String _getFlagForRegion(String regionKey) {
    switch (regionKey) {
      case 'USA':
        return '🇺🇸';
      case 'Europe':
        return '🇪🇺';
      case 'Asia':
        return '🌏';
      case 'North America':
        return '🌎';
      case 'South America':
        return '🌎';
      case 'Africa':
        return '🌍';
      case 'Australia':
        return '🇦🇺';
      default:
        return '🌐';
    }
  }

  bool _isSouthAmerica(String iana) {
    const southAmericanPrefixes = [
      'America/Argentina',
      'America/Araguaina',
      'America/Asuncion',
      'America/Bahia',
      'America/Belem',
      'America/Boa_Vista',
      'America/Bogota',
      'America/Branco',
      'America/Buenos_Aires',
      'America/Campo_Grande',
      'America/Caracas',
      'America/Catamarca',
      'America/Cayenne',
      'America/Cordoba',
      'America/Cuiaba',
      'America/Fortaleza',
      'America/Guayaquil',
      'America/Guyana',
      'America/Jujuy',
      'America/La_Paz',
      'America/Lima',
      'America/Maceio',
      'America/Manaus',
      'America/Mendoza',
      'America/Montevideo',
      'America/Noronha',
      'America/Paramaribo',
      'America/Porto_Velho',
      'America/Punta_Arenas',
      'America/Recife',
      'America/Rio_Branco',
      'America/Rosario',
      'America/Santiago',
      'America/Santarem',
      'America/Sao_Paulo',
      'America/Tucuman',
      'America/Ushuaia'
    ];
    for (var prefix in southAmericanPrefixes) {
      if (iana.startsWith(prefix)) return true;
    }
    return false;
  }

  bool _isUSA(String iana) {
    const usaPrefixes = [
      'America/Adak',
      'America/Anchorage',
      'America/Boise',
      'America/Chicago',
      'America/Denver',
      'America/Detroit',
      'America/Indiana',
      'America/Juneau',
      'America/Kentucky',
      'America/Los_Angeles',
      'America/Menominee',
      'America/Metlakatla',
      'America/New_York',
      'America/Nome',
      'America/North_Dakota',
      'America/Phoenix',
      'America/Sitka',
      'America/Yakutat',
      'Pacific/Honolulu'
    ];
    for (var prefix in usaPrefixes) {
      if (iana.startsWith(prefix)) return true;
    }
    return false;
  }

  // --- Real-time Search Across World Cities & US Cities Database ---

  Future<void> onSearchChanged(String query, {String? activeRegion}) async {
    _searchQuery = query.trim();
    if (_searchQuery.isEmpty) {
      isSearching = false;
      searchResults = [];
      update();
      return;
    }

    isSearching = true;
    final lowerQuery = _searchQuery.toLowerCase();
    List<Timeinfo> matched = [];
    final Set<String> addedCityKeys = {};

    // 1. Search in curated world cities
    for (final wc in WorldCitiesData.allCities) {
      if (activeRegion != null &&
          activeRegion != 'All' &&
          wc.region != activeRegion) {
        continue;
      }
      final matchCity = wc.city.toLowerCase().contains(lowerQuery);
      final matchCountry = wc.country.toLowerCase().contains(lowerQuery);
      final matchState = wc.state?.toLowerCase().contains(lowerQuery) ?? false;

      if (matchCity || matchCountry || matchState) {
        final key = '${wc.city.toLowerCase()}_${wc.country.toLowerCase()}';
        if (!addedCityKeys.contains(key)) {
          addedCityKeys.add(key);
          matched.add(createTimeinfoFromLocation(
            city: wc.city,
            country: wc.country,
            state: wc.state,
            region: wc.region,
            timezoneId: wc.timezoneId,
            flag: wc.flag,
          ));
        }
      }
    }

    // 2. If activeRegion is 'All' or 'USA', search across full 29,738 US cities dataset
    if (activeRegion == null || activeRegion == 'All' || activeRegion == 'USA') {
      try {
        await CityDataService.instance.ensureLoaded();
        final usCities = CityDataService.instance.allCities;
        int count = 0;
        for (final usc in usCities) {
          if (count >= 50) break; // Keep search snappy
          final cName = usc.name.toLowerCase();
          final sName = usc.state.toLowerCase();
          if (cName.contains(lowerQuery) || sName.contains(lowerQuery)) {
            final key = '${usc.name.toLowerCase()}_united states';
            if (!addedCityKeys.contains(key)) {
              addedCityKeys.add(key);
              final tzId = WorldCitiesData.usStateTimezones[usc.stateCode] ??
                  'America/New_York';
              matched.add(createTimeinfoFromLocation(
                city: usc.name,
                country: 'United States',
                state: usc.state,
                region: 'USA',
                timezoneId: tzId,
                flag: '🇺🇸',
              ));
              count++;
            }
          }
        }
      } catch (e) {
        debugPrint("Error loading US cities for search: $e");
      }
    }

    // 3. Search in IANA database keys
    final allKeys = tz.timeZoneDatabase.locations.keys;
    for (final k in allKeys) {
      if (matched.length >= 80) break;
      final cityName = k.split('/').last.replaceAll('_', ' ');
      if (cityName.toLowerCase().contains(lowerQuery)) {
        final key = cityName.toLowerCase();
        if (!addedCityKeys.contains(key)) {
          addedCityKeys.add(key);
          matched.add(createTimeinfoFromLocation(
            city: cityName,
            country: k.split('/').first,
            region: 'World',
            timezoneId: k,
            flag: '🌐',
          ));
        }
      }
    }

    // Sort matches: items starting with query first, then alphabetical
    matched.sort((a, b) {
      final aStarts = a.city.toLowerCase().startsWith(lowerQuery);
      final bStarts = b.city.toLowerCase().startsWith(lowerQuery);
      if (aStarts && !bStarts) return -1;
      if (!aStarts && bStarts) return 1;
      return a.city.compareTo(b.city);
    });

    searchResults = matched;
    update();
  }

  void clearSearch() {
    _searchQuery = '';
    isSearching = false;
    searchResults = [];
    update();
  }

  void _syncFavoritesWithList(List<Timeinfo> freshData) {
    for (var fav in favorites) {
      for (var fresh in freshData) {
        if (fav.city.trim().toLowerCase() == fresh.city.trim().toLowerCase()) {
          fav.timerCurrentTime = fresh.timerCurrentTime;
          fav.time = fresh.time;
          fav.flag = fresh.flag;
          fav.state = fresh.state;
          fav.country = fresh.country;
          fav.region = fresh.region;
          fav.timezoneId = fresh.timezoneId;
          fav.utcOffset = fresh.utcOffset;
          fav.timeDiff = fresh.timeDiff;
          fav.isFavourit = true;
          break;
        }
      }
    }
  }

  int _tickCount = 0;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickCount++;
      final shouldResync = (_tickCount % 30 == 0);

      void processItem(Timeinfo item) {
        if (shouldResync && item.timezoneId != null && item.timezoneId!.isNotEmpty) {
          try {
            final loc = tz.getLocation(item.timezoneId!);
            item.timerCurrentTime = tz.TZDateTime.now(loc);
            item.time = DateFormat('HH:mm').format(item.timerCurrentTime!);
            return;
          } catch (_) {}
        }
        _tickItem(item);
      }

      for (var item in usaTimeInfo) {
        processItem(item);
      }

      continentData.forEach((_, list) {
        for (var item in list) {
          processItem(item);
        }
      });

      for (var item in searchResults) {
        processItem(item);
      }

      for (var item in favorites) {
        processItem(item);
      }
      update();
    });
  }

  void _tickItem(Timeinfo item) {
    if (item.timerCurrentTime != null) {
      item.timerCurrentTime =
          item.timerCurrentTime!.add(const Duration(seconds: 1));
      item.time = DateFormat('HH:mm').format(item.timerCurrentTime!);
    } else {
      resolveAndEnrichTimeinfo(item);
    }
  }

  // --- Favorites Management ---

  Future<void> loadFavorites() async {
    try {
      showFavouritesLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString('favorites');

      if (favoritesJson != null && favoritesJson.isNotEmpty) {
        favorites = timeinfoFromJson(favoritesJson);
        // Refresh every favorite with real-time accuracy and complete metadata
        for (var fav in favorites) {
          resolveAndEnrichTimeinfo(fav);
          fav.isFavourit = true;
        }
        // Save back enriched data so persistent storage remains clean and valid
        String jsonString = timeinfoToJson(favorites);
        await prefs.setString('favorites', jsonString);
      }

      showFavouritesLoading.value = false;
      if (_timer == null || !_timer!.isActive) {
        _startTimer();
      }
      update();
    } catch (e) {
      debugPrint("Error loading favorites: $e");
      showFavouritesLoading.value = false;
      update();
    }
  }

  Future<void> saveFavorites({required Timeinfo info}) async {
    try {
      int index = favorites.indexWhere(
          (e) => e.city.trim().toLowerCase() == info.city.trim().toLowerCase());
      if (index >= 0) {
        favorites.removeAt(index);
        info.isFavourit = false;
      } else {
        info.isFavourit = true;
        final newFav = Timeinfo(
          city: info.city,
          country: info.country,
          state: info.state,
          region: info.region,
          timezoneId: info.timezoneId,
          flag: info.flag,
          time: info.time,
          timerCurrentTime: info.timerCurrentTime,
          utcOffset: info.utcOffset,
          timeDiff: info.timeDiff,
          isFavourit: true,
        );
        resolveAndEnrichTimeinfo(newFav);
        newFav.isFavourit = true;
        favorites.add(newFav);
      }
      final prefs = await SharedPreferences.getInstance();
      String jsonString = timeinfoToJson(favorites);
      await prefs.setString('favorites', jsonString);
      update();
    } catch (e) {
      debugPrint("Error saving favorites: $e");
    }
  }
}
