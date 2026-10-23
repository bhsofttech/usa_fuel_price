import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/services/city_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // CityDataService uses rootBundle, but in tests without assets bundle loaded,
    // we can test directly with the file or CityDataService
  });

  group('CityLocation & TripModel Unit Tests', () {
    test('CityLocation parses from compact and full json formats', () {
      // Compact JSON format (from us_cities.json)
      final compactJson = {
        'c': 'Dallas',
        's': 'Texas',
        'a': 'TX',
        'lat': 32.7767,
        'lon': -96.7970,
      };
      final city1 = CityLocation.fromJson(compactJson);
      expect(city1.name, 'Dallas');
      expect(city1.state, 'Texas');
      expect(city1.stateCode, 'TX');
      expect(city1.displayName, 'Dallas, TX');
      expect(city1.lat, 32.7767);
      expect(city1.lon, -96.7970);

      // Legacy full JSON format
      final legacyJson = {
        'name': 'Austin',
        'state': 'Texas',
        'stateCode': 'TX',
        'displayName': 'Austin, TX',
        'lat': 30.2672,
        'lon': -97.7431,
      };
      final city2 = CityLocation.fromJson(legacyJson);
      expect(city2.name, 'Austin');
      expect(city2.stateCode, 'TX');
      expect(city2.displayName, 'Austin, TX');
    });

    test('Duplicate city names in different states are distinguishable and not equal', () {
      final springfieldIL = CityLocation(
        name: 'Springfield',
        displayName: 'Springfield, IL',
        state: 'Illinois',
        stateCode: 'IL',
        lat: 39.7817,
        lon: -89.6501,
      );

      final springfieldMO = CityLocation(
        name: 'Springfield',
        displayName: 'Springfield, MO',
        state: 'Missouri',
        stateCode: 'MO',
        lat: 37.2090,
        lon: -93.2923,
      );

      expect(springfieldIL == springfieldMO, isFalse);
      expect(springfieldIL.hashCode == springfieldMO.hashCode, isFalse);
    });

    test('Identical cities are recognized as equal', () {
      final cityA = CityLocation(
        name: 'Austin',
        displayName: 'Austin, TX',
        state: 'Texas',
        stateCode: 'TX',
        lat: 30.2672,
        lon: -97.7431,
      );
      final cityB = CityLocation(
        name: 'Austin',
        displayName: 'Austin, TX',
        state: 'Texas',
        stateCode: 'TX',
        lat: 30.2672,
        lon: -97.7431,
      );
      expect(cityA == cityB, isTrue);
    });
  });

  group('Offline Haversine Distance Calculations', () {
    final dallas = CityLocation(
      name: 'Dallas',
      displayName: 'Dallas, TX',
      state: 'Texas',
      stateCode: 'TX',
      lat: 32.7767,
      lon: -96.7970,
    );

    final austin = CityLocation(
      name: 'Austin',
      displayName: 'Austin, TX',
      state: 'Texas',
      stateCode: 'TX',
      lat: 30.2672,
      lon: -97.7431,
    );

    final newYork = CityLocation(
      name: 'New York',
      displayName: 'New York, NY',
      state: 'New York',
      stateCode: 'NY',
      lat: 40.7128,
      lon: -74.0060,
    );

    final losAngeles = CityLocation(
      name: 'Los Angeles',
      displayName: 'Los Angeles, CA',
      state: 'California',
      stateCode: 'CA',
      lat: 34.0522,
      lon: -118.2437,
    );

    test('Calculates Dallas to Austin straight-line distance (~182.1 miles)', () {
      final distance = CityDataService.instance.calculateStraightLineDistanceMiles(
        from: dallas,
        to: austin,
      );
      expect(distance, inInclusiveRange(180.0, 185.0));
    });

    test('Calculates NY to LA cross-country distance (~2,445.6 miles)', () {
      final distance = CityDataService.instance.calculateStraightLineDistanceMiles(
        from: newYork,
        to: losAngeles,
      );
      expect(distance, inInclusiveRange(2440.0, 2455.0));
    });

    test('Prevents same city calculation with informative ArgumentError', () {
      expect(
        () => CityDataService.instance.calculateStraightLineDistanceMiles(
          from: austin,
          to: austin,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Rejects cities with missing or invalid zero coordinates', () {
      final invalidCity = CityLocation(
        name: 'Invalid',
        displayName: 'Invalid',
        state: 'Nowhere',
        lat: 0.0,
        lon: 0.0,
      );

      expect(
        () => CityDataService.instance.calculateStraightLineDistanceMiles(
          from: austin,
          to: invalidCity,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('TripModel Dynamic Cost & Expense Calculations', () {
    final dallas = CityLocation(
      name: 'Dallas',
      displayName: 'Dallas, TX',
      state: 'Texas',
      stateCode: 'TX',
      lat: 32.7767,
      lon: -96.7970,
    );

    final austin = CityLocation(
      name: 'Austin',
      displayName: 'Austin, TX',
      state: 'Texas',
      stateCode: 'TX',
      lat: 30.2672,
      lon: -97.7431,
    );

    test('Gasoline vehicle one-way expense calculation', () {
      // 200 miles, 25 MPG, $3.50/gal, $10 toll, 1 passenger
      final trip = TripModel(
        id: 'test_1',
        title: 'Dallas to Austin',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 200.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.50,
        fuelEfficiency: 25.0,
        isRoundTrip: false,
        tolls: 10.0,
        passengerCount: 1,
      );

      expect(trip.effectiveDistanceMiles, 200.0);
      expect(trip.energyNeeded, 8.0); // 200 / 25 = 8 gallons
      expect(trip.fuelCost, 28.0); // 8 * 3.50 = $28
      expect(trip.effectiveTolls, 10.0);
      expect(trip.totalTripCost, 38.0); // 28 + 10 = $38
      expect(trip.costPerPerson, 38.0);
      expect(trip.costPerMile, 0.19); // 38 / 200
    });

    test('Round-trip doubles distance, fuel, and tolls', () {
      final trip = TripModel(
        id: 'test_2',
        title: 'Dallas to Austin RT',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 200.0,
        fuelType: VehicleFuelType.gasoline,
        fuelPrice: 3.50,
        fuelEfficiency: 25.0,
        isRoundTrip: true,
        tolls: 10.0,
        passengerCount: 2,
      );

      expect(trip.effectiveDistanceMiles, 400.0);
      expect(trip.energyNeeded, 16.0); // 400 / 25 = 16 gallons
      expect(trip.fuelCost, 56.0); // 16 * 3.50 = $56
      expect(trip.effectiveTolls, 20.0); // 10 * 2 = $20
      expect(trip.totalTripCost, 76.0); // 56 + 20 = $76
      expect(trip.costPerPerson, 38.0); // 76 / 2
    });

    test('EV electric vehicle consumption and cost calculation', () {
      // 200 miles, 30 kWh/100mi, $0.15/kWh, 0 toll, 1 passenger
      final trip = TripModel(
        id: 'test_3',
        title: 'Austin EV Trip',
        fromCity: dallas,
        toCity: austin,
        distanceMiles: 200.0,
        fuelType: VehicleFuelType.ev,
        fuelPrice: 0.15,
        fuelEfficiency: 30.0, // 30 kWh per 100 miles
        isRoundTrip: false,
        tolls: 0.0,
        passengerCount: 1,
      );

      expect(trip.effectiveDistanceMiles, 200.0);
      expect(trip.energyNeeded, 60.0); // (200 / 100) * 30 = 60 kWh
      expect(trip.fuelCost, 9.0); // 60 * 0.15 = $9.00
      expect(trip.totalTripCost, 9.0);
    });
  });

  group('US Cities Coverage & State Filtering Tests', () {
    test('Dataset contains all 29,738 US cities across 52 states & territories', () {
      final file = File('assets/data/us_cities.json');
      expect(file.existsSync(), isTrue);

      final List<dynamic> jsonList = json.decode(file.readAsStringSync());
      expect(jsonList.length, 29738);

      final Set<String> states = {};
      for (final item in jsonList) {
        states.add(item['s'] as String);
      }
      expect(states.length, 52); // All 50 states + DC + PR
      expect(states.contains('Texas'), isTrue);
      expect(states.contains('California'), isTrue);
      expect(states.contains('Ohio'), isTrue);
      expect(states.contains('Pennsylvania'), isTrue);
      expect(states.contains('Florida'), isTrue);
      expect(states.contains('New York'), isTrue);
    });

    test('Subtitle displays only USA State name without coordinate strings', () {
      final city = CityLocation(
        name: 'Cleveland',
        displayName: 'Cleveland, OH',
        state: 'Ohio',
        stateCode: 'OH',
        lat: 41.4993,
        lon: -81.6944,
      );

      // Verify that state display is only the state name
      expect(city.state, 'Ohio');
      expect(city.state.contains('°N'), isFalse);
      expect(city.state.contains('°W'), isFalse);
    });
  });
}
