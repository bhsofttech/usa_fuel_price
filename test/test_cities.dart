import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';

class CityLocationTest {
  final String name;
  final String state;
  final String stateCode;
  final double lat;
  final double lon;

  CityLocationTest({
    required this.name,
    required this.state,
    required this.stateCode,
    required this.lat,
    required this.lon,
  });

  factory CityLocationTest.fromJson(Map<String, dynamic> json) {
    return CityLocationTest(
      name: json['c'] ?? json['name'] ?? '',
      state: json['s'] ?? json['state'] ?? '',
      stateCode: json['a'] ?? json['stateCode'] ?? '',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  String get displayName => '$name, $stateCode';
}

double calculateHaversineMiles({
  required double lat1,
  required double lon1,
  required double lat2,
  required double lon2,
}) {
  const double earthRadiusMiles = 3958.7613; // Mean radius of Earth in statute miles

  final dLat = (lat2 - lat1) * math.pi / 180.0;
  final dLon = (lon2 - lon1) * math.pi / 180.0;

  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180.0) *
          math.cos(lat2 * math.pi / 180.0) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);

  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  final distance = earthRadiusMiles * c;

  return double.parse(distance.toStringAsFixed(1));
}

void main() {
  test('Load and benchmark US Cities dataset', () {
    final file = File('assets/data/us_cities.json');
    expect(file.existsSync(), isTrue);

    final stopwatch = Stopwatch()..start();
    final jsonStr = file.readAsStringSync();
    final List<dynamic> rawList = json.decode(jsonStr);
    final cities = rawList.map((e) => CityLocationTest.fromJson(e)).toList();
    stopwatch.stop();

    print('Loaded and parsed ${cities.length} cities in ${stopwatch.elapsedMilliseconds} ms');
    expect(cities.length, greaterThan(25000));

    // Test Search performance
    final searchQueries = ['New York', 'Dallas', 'Austin', 'Springfield', 'San', 'Miami'];
    for (var q in searchQueries) {
      final s = Stopwatch()..start();
      final qLower = q.toLowerCase();
      final results = cities.where((c) {
        return c.name.toLowerCase().contains(qLower) ||
            c.state.toLowerCase().contains(qLower) ||
            c.stateCode.toLowerCase() == qLower;
      }).take(30).toList();
      s.stop();
      print('Query "$q": found ${results.length} results in ${s.elapsedMicroseconds} µs (${s.elapsedMilliseconds} ms)');
      expect(results, isNotEmpty);
    }
  });

  test('Haversine distance calculations', () {
    // New York (40.7128, -74.0060) to Los Angeles (34.0522, -118.2437)
    final nyToLa = calculateHaversineMiles(
      lat1: 40.7128,
      lon1: -74.0060,
      lat2: 34.0522,
      lon2: -118.2437,
    );
    print('NY to LA straight-line distance: $nyToLa miles');
    // Expected ~2445 to 2455 miles
    expect(nyToLa, inInclusiveRange(2440.0, 2460.0));

    // Dallas (32.7767, -96.7970) to Austin (30.2672, -97.7431)
    final dallasToAustin = calculateHaversineMiles(
      lat1: 32.7767,
      lon1: -96.7970,
      lat2: 30.2672,
      lon2: -97.7431,
    );
    print('Dallas to Austin straight-line distance: $dallasToAustin miles');
    // Expected ~180 to 195 miles
    expect(dallasToAustin, inInclusiveRange(180.0, 195.0));

    // Same location
    final zero = calculateHaversineMiles(
      lat1: 30.2672,
      lon1: -97.7431,
      lat2: 30.2672,
      lon2: -97.7431,
    );
    expect(zero, 0.0);
  });
}
