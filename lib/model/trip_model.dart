import 'dart:convert';

/// Represents a validated US city location with geographic coordinates
class CityLocation {
  final String name;
  final String displayName;
  final String state;
  final String stateCode;
  final double lat;
  final double lon;

  CityLocation({
    required this.name,
    required this.displayName,
    required this.state,
    this.stateCode = '',
    required this.lat,
    required this.lon,
  });

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    final name = json['c'] ?? json['name'] ?? '';
    final state = json['s'] ?? json['state'] ?? '';
    final stateCode = json['a'] ?? json['stateCode'] ?? '';
    final rawDisplayName = json['displayName'] ?? json['display_name'];
    final displayName = (rawDisplayName != null && rawDisplayName.toString().isNotEmpty)
        ? rawDisplayName.toString()
        : (stateCode.isNotEmpty ? '$name, $stateCode' : (state.isNotEmpty ? '$name, $state' : name));

    return CityLocation(
      name: name,
      displayName: displayName,
      state: state,
      stateCode: stateCode,
      lat: (json['lat'] is num)
          ? (json['lat'] as num).toDouble()
          : double.tryParse(json['lat']?.toString() ?? '0') ?? 0.0,
      lon: (json['lon'] is num)
          ? (json['lon'] as num).toDouble()
          : double.tryParse(json['lon']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'displayName': displayName,
      'state': state,
      'stateCode': stateCode,
      'lat': lat,
      'lon': lon,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityLocation &&
          runtimeType == other.runtimeType &&
          name.toLowerCase() == other.name.toLowerCase() &&
          (stateCode.isNotEmpty && other.stateCode.isNotEmpty
              ? stateCode.toLowerCase() == other.stateCode.toLowerCase()
              : state.toLowerCase() == other.state.toLowerCase());

  @override
  int get hashCode =>
      name.toLowerCase().hashCode ^
      (stateCode.isNotEmpty
          ? stateCode.toLowerCase().hashCode
          : state.toLowerCase().hashCode);
}

/// The 4 required fuel / energy categories
enum VehicleFuelType {
  gasoline, // Petrol (Gasoline)
  diesel, // Diesel
  gas, // Gas (CNG / LPG / Natural Gas)
  ev; // EV (Electric Vehicle)

  String get displayName {
    switch (this) {
      case VehicleFuelType.gasoline:
        return 'Petrol (Gasoline)';
      case VehicleFuelType.diesel:
        return 'Diesel';
      case VehicleFuelType.gas:
        return 'Gas (CNG / LPG)';
      case VehicleFuelType.ev:
        return 'EV (Electric)';
    }
  }

  String get shortName {
    switch (this) {
      case VehicleFuelType.gasoline:
        return 'Gasoline';
      case VehicleFuelType.diesel:
        return 'Diesel';
      case VehicleFuelType.gas:
        return 'Gas';
      case VehicleFuelType.ev:
        return 'EV';
    }
  }

  String get efficiencyUnit {
    switch (this) {
      case VehicleFuelType.gasoline:
      case VehicleFuelType.diesel:
      case VehicleFuelType.gas:
        return 'MPG';
      case VehicleFuelType.ev:
        return 'kWh / 100 mi';
    }
  }

  String get priceUnit {
    switch (this) {
      case VehicleFuelType.gasoline:
      case VehicleFuelType.diesel:
        return '\$ / gallon';
      case VehicleFuelType.gas:
        return '\$ / GGE';
      case VehicleFuelType.ev:
        return '\$ / kWh';
    }
  }

  String get consumptionUnitName {
    switch (this) {
      case VehicleFuelType.gasoline:
      case VehicleFuelType.diesel:
        return 'gallons';
      case VehicleFuelType.gas:
        return 'GGE';
      case VehicleFuelType.ev:
        return 'kWh';
    }
  }

  static VehicleFuelType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'diesel':
        return VehicleFuelType.diesel;
      case 'gas':
        return VehicleFuelType.gas;
      case 'ev':
        return VehicleFuelType.ev;
      case 'gasoline':
      case 'petrol':
      default:
        return VehicleFuelType.gasoline;
    }
  }
}

/// User-created trip record
class TripModel {
  final String id;
  final String title;
  final CityLocation fromCity;
  final CityLocation toCity;
  final double distanceMiles; // Approximate straight-line distance in miles
  final VehicleFuelType fuelType;
  final double fuelPrice; // Price per unit ($/gal, $/GGE, $/kWh)
  final double fuelEfficiency; // MPG or kWh/100mi
  final bool isRoundTrip;
  final double tolls; // Optional user toll budget
  final int passengerCount; // Number of passengers to split cost
  final String? vehicleName; // Optional vehicle profile/name (e.g., "Family SUV")
  final double? actualExpense; // Optional actual recorded money spent
  final int? tripDurationMinutes; // Optional recorded or estimated travel duration
  final String? notes; // Optional user notes
  final DateTime createdAt;
  final DateTime updatedAt;

  TripModel({
    required this.id,
    required this.title,
    required this.fromCity,
    required this.toCity,
    required this.distanceMiles,
    required this.fuelType,
    required this.fuelPrice,
    required this.fuelEfficiency,
    this.isRoundTrip = false,
    this.tolls = 0.0,
    this.passengerCount = 1,
    this.vehicleName,
    this.actualExpense,
    this.tripDurationMinutes,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // --- Dynamic Calculations ---
  double get effectiveDistanceMiles =>
      isRoundTrip ? distanceMiles * 2 : distanceMiles;

  /// Quantity of fuel or energy consumed for the trip
  double get energyNeeded {
    if (fuelEfficiency <= 0 || effectiveDistanceMiles <= 0) return 0.0;
    if (fuelType == VehicleFuelType.ev) {
      // For EV: fuelEfficiency is kWh per 100 miles
      return (effectiveDistanceMiles / 100.0) * fuelEfficiency;
    } else {
      // For Liquid/Gas: fuelEfficiency is MPG (Miles Per Gallon / GGE)
      return effectiveDistanceMiles / fuelEfficiency;
    }
  }

  /// Estimated energy / fuel cost
  double get fuelCost => energyNeeded * fuelPrice;

  /// Effective tolls (doubled if round-trip)
  double get effectiveTolls => isRoundTrip ? tolls * 2 : tolls;

  /// Total trip cost (fuel + tolls) - estimated
  double get totalTripCost => fuelCost + effectiveTolls;

  /// Whether an actual expense was recorded for this trip
  bool get hasActualExpense => actualExpense != null && actualExpense! > 0;

  /// Effective expense (actual if recorded and positive, otherwise calculated estimated)
  double get effectiveExpense => hasActualExpense ? actualExpense! : totalTripCost;

  /// Cost per traveler (based on estimated total trip cost)
  double get costPerPerson {
    final count = passengerCount > 0 ? passengerCount : 1;
    return totalTripCost / count;
  }

  /// Cost per mile (based on estimated total trip cost)
  double get costPerMile {
    if (effectiveDistanceMiles <= 0) return 0.0;
    return totalTripCost / effectiveDistanceMiles;
  }

  /// Fuel or energy cost per mile
  double get fuelCostPerMile {
    if (effectiveDistanceMiles <= 0) return 0.0;
    return fuelCost / effectiveDistanceMiles;
  }

  /// Formatted route label: e.g. "Dallas, TX ➔ Austin, TX"
  String get routeKey {
    final fromState = fromCity.stateCode.isNotEmpty ? fromCity.stateCode : fromCity.state;
    final toState = toCity.stateCode.isNotEmpty ? toCity.stateCode : toCity.state;
    final fromStr = fromState.isNotEmpty ? '${fromCity.name}, $fromState' : fromCity.name;
    final toStr = toState.isNotEmpty ? '${toCity.name}, $toState' : toCity.name;
    return '$fromStr ➔ $toStr';
  }

  /// Canonical route pair regardless of direction (for grouping repeated routes)
  String get canonicalRoutePair {
    final city1 = fromCity.displayName;
    final city2 = toCity.displayName;
    return city1.compareTo(city2) <= 0 ? '$city1 ⇄ $city2' : '$city2 ⇄ $city1';
  }

  /// Formatted duration if available (e.g. "2h 15m" or "45m")
  String? get formattedDuration {
    if (tripDurationMinutes == null || tripDurationMinutes! <= 0) return null;
    final hours = tripDurationMinutes! ~/ 60;
    final mins = tripDurationMinutes! % 60;
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
    if (hours > 0) return '${hours}h';
    return '${mins}m';
  }

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      fromCity: CityLocation.fromJson(json['fromCity'] ?? {}),
      toCity: CityLocation.fromJson(json['toCity'] ?? {}),
      distanceMiles: (json['distanceMiles'] as num?)?.toDouble() ?? 0.0,
      fuelType: VehicleFuelType.fromString(json['fuelType']?.toString() ?? 'gasoline'),
      fuelPrice: (json['fuelPrice'] as num?)?.toDouble() ?? 0.0,
      fuelEfficiency: (json['fuelEfficiency'] as num?)?.toDouble() ?? 0.0,
      isRoundTrip: json['isRoundTrip'] ?? false,
      tolls: (json['tolls'] as num?)?.toDouble() ?? 0.0,
      passengerCount: (json['passengerCount'] as num?)?.toInt() ?? 1,
      vehicleName: json['vehicleName']?.toString(),
      actualExpense: (json['actualExpense'] as num?)?.toDouble(),
      tripDurationMinutes: (json['tripDurationMinutes'] as num?)?.toInt(),
      notes: json['notes']?.toString(),
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'fromCity': fromCity.toJson(),
      'toCity': toCity.toJson(),
      'distanceMiles': distanceMiles,
      'fuelType': fuelType.name,
      'fuelPrice': fuelPrice,
      'fuelEfficiency': fuelEfficiency,
      'isRoundTrip': isRoundTrip,
      'tolls': tolls,
      'passengerCount': passengerCount,
      if (vehicleName != null && vehicleName!.isNotEmpty) 'vehicleName': vehicleName,
      if (actualExpense != null) 'actualExpense': actualExpense,
      if (tripDurationMinutes != null) 'tripDurationMinutes': tripDurationMinutes,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  TripModel copyWith({
    String? id,
    String? title,
    CityLocation? fromCity,
    CityLocation? toCity,
    double? distanceMiles,
    VehicleFuelType? fuelType,
    double? fuelPrice,
    double? fuelEfficiency,
    bool? isRoundTrip,
    double? tolls,
    int? passengerCount,
    String? vehicleName,
    double? actualExpense,
    int? tripDurationMinutes,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TripModel(
      id: id ?? this.id,
      title: title ?? this.title,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      distanceMiles: distanceMiles ?? this.distanceMiles,
      fuelType: fuelType ?? this.fuelType,
      fuelPrice: fuelPrice ?? this.fuelPrice,
      fuelEfficiency: fuelEfficiency ?? this.fuelEfficiency,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      tolls: tolls ?? this.tolls,
      passengerCount: passengerCount ?? this.passengerCount,
      vehicleName: vehicleName ?? this.vehicleName,
      actualExpense: actualExpense ?? this.actualExpense,
      tripDurationMinutes: tripDurationMinutes ?? this.tripDurationMinutes,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

List<TripModel> tripListFromJson(String str) =>
    List<TripModel>.from(json.decode(str).map((x) => TripModel.fromJson(x)));

String tripListToJson(List<TripModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
