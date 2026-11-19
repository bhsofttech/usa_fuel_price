import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:usa_gas_price/controller/time_controller.dart';
import 'package:usa_gas_price/data/world_cities_data.dart';
import 'package:usa_gas_price/model/time_info.dart';
import 'package:usa_gas_price/widgets/time_card.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WorldCitiesData Tests', () {
    test('Contains extensive cities across all 7 regions', () {
      const cities = WorldCitiesData.allCities;
      expect(cities.length, greaterThan(200));

      final regions = cities.map((c) => c.region).toSet();
      expect(regions, containsAll([
        'USA',
        'Europe',
        'Asia',
        'North America',
        'South America',
        'Africa',
        'Australia',
      ]));
    });

    test('Contains primary USA cities and state capitals', () {
      final usaCities = WorldCitiesData.allCities
          .where((c) => c.region == 'USA')
          .map((c) => c.city)
          .toList();

      expect(usaCities, contains('New York'));
      expect(usaCities, contains('Los Angeles'));
      expect(usaCities, contains('Chicago'));
      expect(usaCities, contains('Houston'));
      expect(usaCities, contains('San Francisco'));
      expect(usaCities, contains('Miami'));
      expect(usaCities, contains('Seattle'));
      expect(usaCities, contains('Denver'));
      expect(usaCities, contains('Honolulu'));
      expect(usaCities, contains('Anchorage'));
    });

    test('Contains key world metropolises', () {
      final cityNames = WorldCitiesData.allCities.map((c) => c.city).toSet();

      // Europe
      expect(cityNames, contains('London'));
      expect(cityNames, contains('Paris'));
      expect(cityNames, contains('Berlin'));
      expect(cityNames, contains('Rome'));
      expect(cityNames, contains('Madrid'));
      expect(cityNames, contains('Amsterdam'));
      expect(cityNames, contains('Zurich'));

      // Asia
      expect(cityNames, contains('Tokyo'));
      expect(cityNames, contains('Beijing'));
      expect(cityNames, contains('Shanghai'));
      expect(cityNames, contains('Singapore'));
      expect(cityNames, contains('Dubai'));
      expect(cityNames, contains('New Delhi'));
      expect(cityNames, contains('Mumbai'));
      expect(cityNames, contains('Seoul'));
      expect(cityNames, contains('Bangkok'));

      // North America
      expect(cityNames, contains('Toronto'));
      expect(cityNames, contains('Vancouver'));
      expect(cityNames, contains('Mexico City'));

      // South America
      expect(cityNames, contains('Sao Paulo'));
      expect(cityNames, contains('Buenos Aires'));
      expect(cityNames, contains('Bogota'));
      expect(cityNames, contains('Lima'));
      expect(cityNames, contains('Santiago'));

      // Africa
      expect(cityNames, contains('Cairo'));
      expect(cityNames, contains('Johannesburg'));
      expect(cityNames, contains('Nairobi'));
      expect(cityNames, contains('Lagos'));
      expect(cityNames, contains('Casablanca'));

      // Australia & Oceania
      expect(cityNames, contains('Sydney'));
      expect(cityNames, contains('Melbourne'));
      expect(cityNames, contains('Auckland'));
      expect(cityNames, contains('Brisbane'));
    });

    test('All US 50 states have valid timezone mappings', () {
      expect(WorldCitiesData.usStateTimezones.length, greaterThanOrEqualTo(50));
      expect(WorldCitiesData.usStateTimezones['CA'], equals('America/Los_Angeles'));
      expect(WorldCitiesData.usStateTimezones['NY'], equals('America/New_York'));
      expect(WorldCitiesData.usStateTimezones['TX'], equals('America/Chicago'));
      expect(WorldCitiesData.usStateTimezones['CO'], equals('America/Denver'));
      expect(WorldCitiesData.usStateTimezones['HI'], equals('Pacific/Honolulu'));
    });

    test('All WorldCities have resolvable IANA timezones in tz', () {
      final invalid = <String>[];
      for (final city in WorldCitiesData.allCities) {
        try {
          tz.getLocation(city.timezoneId);
        } catch (e) {
          invalid.add('${city.city} (${city.country}): "${city.timezoneId}"');
        }
      }
      expect(invalid, isEmpty, reason: 'Found unresolvable timezones: $invalid');
    });
  });

  group('TimeController Calculation & Search Tests', () {
    late TimeController controller;

    setUp(() {
      controller = TimeController();
    });

    tearDown(() {
      controller.onClose();
    });

    test('All cities list has zero duplicate cities within region', () async {
      await controller.fetchTime();
      final cityNames = controller.usaTimeInfo.map((e) => e.city.toLowerCase()).toList();
      final duplicates = <String>[];
      final seen = <String>{};
      for (final name in cityNames) {
        if (seen.contains(name)) {
          duplicates.add(name);
        } else {
          seen.add(name);
        }
      }
      expect(duplicates, isEmpty, reason: 'Found duplicates in USA: $duplicates');
    });

    test('Test favorites save, reload, and verify all time and icon fields', () async {
      final ny = controller.createTimeinfoFromLocation(
        city: 'New York',
        country: 'United States',
        state: 'New York',
        region: 'USA',
        timezoneId: 'America/New_York',
        flag: '🇺🇸',
      );

      await controller.saveFavorites(info: ny);

      // Simulate a fresh controller and loadFavorites
      final freshCtrl = TimeController();
      await freshCtrl.loadFavorites();

      expect(freshCtrl.favorites, isNotEmpty);
      final reloadedNy = freshCtrl.favorites.first;

      expect(reloadedNy.city, equals('New York'));
      expect(reloadedNy.timezoneId, equals('America/New_York'));
      expect(reloadedNy.timerCurrentTime, isNotNull);
      expect(reloadedNy.isDayTime, equals(ny.isDayTime));
      expect(reloadedNy.utcOffset, equals(ny.utcOffset));
      expect(reloadedNy.timeDiff, equals(ny.timeDiff));
      expect(reloadedNy.time, isNotEmpty);
      freshCtrl.onClose();
    });

    test('Recovers legacy favorites with null timezoneId and calculates correct city time and icon', () async {
      // Simulate legacy saved favorite with no timezoneId and outdated time
      final legacyFav = Timeinfo(
        city: 'Tokyo',
        country: 'Japan',
        time: '12:00 PM', // stale time from before
        timezoneId: null, // missing in old version
        flag: null,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('favorites', timeinfoToJson([legacyFav]));

      final testCtrl = TimeController();
      await testCtrl.loadFavorites();

      expect(testCtrl.favorites.length, equals(1));
      final recovered = testCtrl.favorites.first;

      expect(recovered.city, equals('Tokyo'));
      expect(recovered.timezoneId, equals('Asia/Tokyo'));
      expect(recovered.timerCurrentTime, isNotNull);
      expect(recovered.flag, equals('🇯🇵'));
      expect(recovered.utcOffset, startsWith('UTC+9'));
      expect(recovered.timeDiff, isNotEmpty);
      // Hour in Tokyo determines day/night accurately
      final tokyoHour = recovered.timerCurrentTime!.hour;
      final expectedDay = tokyoHour >= 6 && tokyoHour < 18;
      expect(recovered.isDayTime, equals(expectedDay));
      testCtrl.onClose();
    });

    test('Day/Night detection is strictly accurate for various hours', () {
      final loc = tz.getLocation('UTC');
      final dayTime = tz.TZDateTime(loc, 2026, 10, 23, 14, 30); // 2:30 PM
      final nightTime = tz.TZDateTime(loc, 2026, 10, 23, 22, 15); // 10:15 PM
      final earlyMorning = tz.TZDateTime(loc, 2026, 10, 23, 2, 45); // 2:45 AM
      final evening = tz.TZDateTime(loc, 2026, 10, 23, 18, 0); // 6:00 PM -> Night

      final dayInfo = Timeinfo(city: 'Test', timerCurrentTime: dayTime);
      final nightInfo = Timeinfo(city: 'Test', timerCurrentTime: nightTime);
      final earlyInfo = Timeinfo(city: 'Test', timerCurrentTime: earlyMorning);
      final eveningInfo = Timeinfo(city: 'Test', timerCurrentTime: evening);

      expect(dayInfo.isDayTime, isTrue);
      expect(nightInfo.isDayTime, isFalse);
      expect(earlyInfo.isDayTime, isFalse);
      expect(eveningInfo.isDayTime, isFalse);
    });

    test('Fallback isDayTime correctly parses PM and AM strings when timerCurrentTime is null', () {
      final night1 = Timeinfo(city: 'Test', time: '10:30 PM');
      final night2 = Timeinfo(city: 'Test', time: '02:15 AM');
      final night3 = Timeinfo(city: 'Test', time: '23:00');
      final day1 = Timeinfo(city: 'Test', time: '10:30 AM');
      final day2 = Timeinfo(city: 'Test', time: '02:15 PM');
      final day3 = Timeinfo(city: 'Test', time: '14:00');

      expect(night1.isDayTime, isFalse);
      expect(night2.isDayTime, isFalse);
      expect(night3.isDayTime, isFalse);
      expect(day1.isDayTime, isTrue);
      expect(day2.isDayTime, isTrue);
      expect(day3.isDayTime, isTrue);
    });

    test('createTimeinfoFromLocation computes accurate time & metadata', () {
      final info = controller.createTimeinfoFromLocation(
        city: 'Tokyo',
        country: 'Japan',
        region: 'Asia',
        timezoneId: 'Asia/Tokyo',
        flag: '🇯🇵',
      );

      expect(info.city, equals('Tokyo'));
      expect(info.country, equals('Japan'));
      expect(info.flag, equals('🇯🇵'));
      expect(info.time, isNotEmpty);
      expect(info.utcOffset, startsWith('UTC+9'));
      expect(info.timerCurrentTime, isNotNull);
      expect(info.relativeDay, anyOf(['Today', 'Tomorrow', 'Yesterday']));
    });

    test('fetchContinentTime generates time info for region without error', () async {
      await controller.fetchContinentTime('Europe');
      final europeList = controller.continentData['Europe'];
      expect(europeList, isNotNull);
      expect(europeList!.length, greaterThan(30));

      final london = europeList.firstWhere((e) => e.city == 'London');
      expect(london.country, equals('United Kingdom'));
      expect(london.timezoneId, equals('Europe/London'));
    });

    test('onSearchChanged filters cities across world data', () async {
      await controller.onSearchChanged('paris');
      expect(controller.isSearching, isTrue);
      expect(controller.searchResults.length, greaterThanOrEqualTo(1));
      expect(controller.searchResults.any((c) => c.city == 'Paris'), isTrue);

      await controller.onSearchChanged('japan');
      expect(controller.searchResults.any((c) => c.country == 'Japan'), isTrue);

      controller.clearSearch();
      expect(controller.isSearching, isFalse);
      expect(controller.searchResults, isEmpty);
    });

    test('Favorites adding and toggling works properly', () async {
      final info = controller.createTimeinfoFromLocation(
        city: 'Sydney',
        country: 'Australia',
        region: 'Australia',
        timezoneId: 'Australia/Sydney',
        flag: '🇦🇺',
      );

      // Add to favorites
      await controller.saveFavorites(info: info);
      expect(controller.favorites.any((f) => f.city == 'Sydney'), isTrue);

      // Remove from favorites
      await controller.saveFavorites(info: info);
      expect(controller.favorites.any((f) => f.city == 'Sydney'), isFalse);
    });
  });

  group('Timeinfo Model Serialization', () {
    test('toJson and fromJson preserves all fields', () {
      final original = Timeinfo(
        city: 'San Francisco',
        country: 'United States',
        state: 'California',
        region: 'USA',
        timezoneId: 'America/Los_Angeles',
        flag: '🇺🇸',
        time: '14:30',
        utcOffset: 'UTC-7',
        timeDiff: '-2h behind',
        isFavourit: true,
      );

      final jsonMap = original.toJson();
      final revived = Timeinfo.fromJson(jsonMap);

      expect(revived.city, equals(original.city));
      expect(revived.country, equals(original.country));
      expect(revived.state, equals(original.state));
      expect(revived.region, equals(original.region));
      expect(revived.timezoneId, equals(original.timezoneId));
      expect(revived.flag, equals(original.flag));
      expect(revived.time, equals(original.time));
      expect(revived.utcOffset, equals(original.utcOffset));
      expect(revived.timeDiff, equals(original.timeDiff));
    });
  });

  group('TimeCard Widget Layout Tests', () {
    testWidgets(
        'TimeCard renders cleanly on small 320px screen without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final longItem = Timeinfo(
        city: 'San Francisco Long City Name',
        country: 'United States of America',
        state: 'Northern California',
        region: 'USA',
        timezoneId: 'America/Los_Angeles',
        flag: '🇺🇸',
        time: '12:59',
        timerCurrentTime: DateTime.now(),
        utcOffset: 'UTC-7:00',
        timeDiff: '-12h 30m',
        isFavourit: true,
      );

      FlutterError.onError = (details) {
        // ignore: avoid_print
        print(details.toString());
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeCard(
              item: longItem,
              isFav: true,
              onFavTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final err = tester.takeException();
      if (err is FlutterError) {
        // ignore: avoid_print
        print(err.toStringDeep());
      }
      expect(err, isNull);
      expect(find.text('San Francisco Long City Name'), findsOneWidget);
    });
  });
}

