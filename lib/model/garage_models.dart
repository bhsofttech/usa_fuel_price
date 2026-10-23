import 'dart:convert';

/// Generic vehicle category (no manufacturer or proprietary presets)
enum VehicleCategory {
  sedan('Sedan'),
  suv('SUV'),
  pickupTruck('Pickup Truck'),
  van('Van'),
  motorcycle('Motorcycle'),
  electricVehicle('Electric Vehicle'),
  hybridVehicle('Hybrid Vehicle'),
  other('Other');

  final String displayName;
  const VehicleCategory(this.displayName);
}

/// Vehicle fuel or energy configuration
enum VehicleFuelTypeConfig {
  gasoline('Gasoline'),
  diesel('Diesel'),
  electric('Electric (EV)'),
  hybrid('Hybrid'),
  other('Other Fuel');

  final String displayName;
  const VehicleFuelTypeConfig(this.displayName);
}

/// Generic vehicle profile stored in user's garage
class VehicleProfile {
  final String id;
  final String nickname; // Required, e.g. "Work Van", "Family SUV", "Vehicle 1"
  final VehicleCategory category;
  final VehicleFuelTypeConfig fuelType;
  final double currentOdometer; // in miles
  final String? year;
  final String? customDescription;
  final double? baselineMpg;
  final double? evKwhPer100Miles;
  final double? fuelTankCapacityGallons;
  final DateTime? purchaseDate;
  final double? purchasePrice;
  final String? notes;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VehicleProfile({
    required this.id,
    required this.nickname,
    required this.category,
    required this.fuelType,
    required this.currentOdometer,
    this.year,
    this.customDescription,
    this.baselineMpg,
    this.evKwhPer100Miles,
    this.fuelTankCapacityGallons,
    this.purchaseDate,
    this.purchasePrice,
    this.notes,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName =>
      (year != null && year!.trim().isNotEmpty) ? '$year $nickname' : nickname;

  bool get isElectric =>
      fuelType == VehicleFuelTypeConfig.electric ||
      category == VehicleCategory.electricVehicle;

  bool get isHybrid =>
      fuelType == VehicleFuelTypeConfig.hybrid ||
      category == VehicleCategory.hybridVehicle;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'category': category.name,
        'fuelType': fuelType.name,
        'currentOdometer': currentOdometer,
        'year': year,
        'customDescription': customDescription,
        'baselineMpg': baselineMpg,
        'evKwhPer100Miles': evKwhPer100Miles,
        'fuelTankCapacityGallons': fuelTankCapacityGallons,
        'purchaseDate': purchaseDate?.toIso8601String(),
        'purchasePrice': purchasePrice,
        'notes': notes,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory VehicleProfile.fromJson(Map<String, dynamic> json) => VehicleProfile(
        id: json['id']?.toString() ?? '',
        nickname: json['nickname']?.toString() ?? 'Vehicle',
        category: VehicleCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => VehicleCategory.other,
        ),
        fuelType: VehicleFuelTypeConfig.values.firstWhere(
          (f) => f.name == json['fuelType'],
          orElse: () => VehicleFuelTypeConfig.gasoline,
        ),
        currentOdometer: (json['currentOdometer'] as num?)?.toDouble() ?? 0.0,
        year: json['year']?.toString(),
        customDescription: json['customDescription']?.toString(),
        baselineMpg: (json['baselineMpg'] as num?)?.toDouble(),
        evKwhPer100Miles: (json['evKwhPer100Miles'] as num?)?.toDouble(),
        fuelTankCapacityGallons:
            (json['fuelTankCapacityGallons'] as num?)?.toDouble(),
        purchaseDate: json['purchaseDate'] != null
            ? DateTime.tryParse(json['purchaseDate'])
            : null,
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
        notes: json['notes']?.toString(),
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt']) ?? DateTime.now())
            : DateTime.now(),
      );

  VehicleProfile copyWith({
    String? id,
    String? nickname,
    VehicleCategory? category,
    VehicleFuelTypeConfig? fuelType,
    double? currentOdometer,
    String? year,
    String? customDescription,
    double? baselineMpg,
    double? evKwhPer100Miles,
    double? fuelTankCapacityGallons,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? notes,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VehicleProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      category: category ?? this.category,
      fuelType: fuelType ?? this.fuelType,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      year: year ?? this.year,
      customDescription: customDescription ?? this.customDescription,
      baselineMpg: baselineMpg ?? this.baselineMpg,
      evKwhPer100Miles: evKwhPer100Miles ?? this.evKwhPer100Miles,
      fuelTankCapacityGallons:
          fuelTankCapacityGallons ?? this.fuelTankCapacityGallons,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Fuel fill-up log entry
class FuelFillUpModel {
  final String id;
  final String vehicleId;
  final DateTime dateTime;
  final double odometer; // in miles
  final double gallons; // US gallons
  final double totalCost; // USD
  final double pricePerGallon; // USD / gal (totalCost / gallons)
  final bool isFullTank;
  final String? stationName;
  final String? notes;
  final String? receiptPath;

  // Dynamically calculated historical fields
  final double? distanceSincePrevious;
  final double? calculatedMpg;
  final double? costPerMile;

  const FuelFillUpModel({
    required this.id,
    required this.vehicleId,
    required this.dateTime,
    required this.odometer,
    required this.gallons,
    required this.totalCost,
    required this.pricePerGallon,
    required this.isFullTank,
    this.stationName,
    this.notes,
    this.receiptPath,
    this.distanceSincePrevious,
    this.calculatedMpg,
    this.costPerMile,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'dateTime': dateTime.toIso8601String(),
        'odometer': odometer,
        'gallons': gallons,
        'totalCost': totalCost,
        'pricePerGallon': pricePerGallon,
        'isFullTank': isFullTank,
        'stationName': stationName,
        'notes': notes,
        'receiptPath': receiptPath,
        'distanceSincePrevious': distanceSincePrevious,
        'calculatedMpg': calculatedMpg,
        'costPerMile': costPerMile,
      };

  factory FuelFillUpModel.fromJson(Map<String, dynamic> json) => FuelFillUpModel(
        id: json['id']?.toString() ?? '',
        vehicleId: json['vehicleId']?.toString() ?? '',
        dateTime: json['dateTime'] != null
            ? (DateTime.tryParse(json['dateTime']) ?? DateTime.now())
            : DateTime.now(),
        odometer: (json['odometer'] as num?)?.toDouble() ?? 0.0,
        gallons: (json['gallons'] as num?)?.toDouble() ?? 0.0,
        totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0.0,
        pricePerGallon: (json['pricePerGallon'] as num?)?.toDouble() ??
            ((json['gallons'] as num?) != null &&
                    (json['gallons'] as num) > 0 &&
                    (json['totalCost'] as num?) != null
                ? ((json['totalCost'] as num).toDouble() /
                    (json['gallons'] as num).toDouble())
                : 0.0),
        isFullTank: json['isFullTank'] as bool? ?? true,
        stationName: json['stationName']?.toString(),
        notes: json['notes']?.toString(),
        receiptPath: json['receiptPath']?.toString(),
        distanceSincePrevious:
            (json['distanceSincePrevious'] as num?)?.toDouble(),
        calculatedMpg: (json['calculatedMpg'] as num?)?.toDouble(),
        costPerMile: (json['costPerMile'] as num?)?.toDouble(),
      );

  FuelFillUpModel copyWith({
    String? id,
    String? vehicleId,
    DateTime? dateTime,
    double? odometer,
    double? gallons,
    double? totalCost,
    double? pricePerGallon,
    bool? isFullTank,
    String? stationName,
    String? notes,
    String? receiptPath,
    double? distanceSincePrevious,
    double? calculatedMpg,
    double? costPerMile,
  }) {
    return FuelFillUpModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      dateTime: dateTime ?? this.dateTime,
      odometer: odometer ?? this.odometer,
      gallons: gallons ?? this.gallons,
      totalCost: totalCost ?? this.totalCost,
      pricePerGallon: pricePerGallon ?? this.pricePerGallon,
      isFullTank: isFullTank ?? this.isFullTank,
      stationName: stationName ?? this.stationName,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      distanceSincePrevious:
          distanceSincePrevious ?? this.distanceSincePrevious,
      calculatedMpg: calculatedMpg ?? this.calculatedMpg,
      costPerMile: costPerMile ?? this.costPerMile,
    );
  }
}

/// EV Charging session type
enum EvChargingType {
  home('Home Level 1/2'),
  publicAc('Public AC (Level 2)'),
  dcFast('DC Fast Charging'),
  other('Other');

  final String displayName;
  const EvChargingType(this.displayName);
}

/// EV Charging session log entry
class EvChargingLogModel {
  final String id;
  final String vehicleId;
  final DateTime dateTime;
  final double odometer;
  final double kwhAdded;
  final double totalCost;
  final double pricePerKwh; // totalCost / kwhAdded
  final EvChargingType chargingType;
  final double? chargingFee;
  final String? notes;

  // Calculated fields
  final double? distanceSincePrevious;
  final double? kwhPer100Miles;
  final double? costPerMile;

  const EvChargingLogModel({
    required this.id,
    required this.vehicleId,
    required this.dateTime,
    required this.odometer,
    required this.kwhAdded,
    required this.totalCost,
    required this.pricePerKwh,
    required this.chargingType,
    this.chargingFee,
    this.notes,
    this.distanceSincePrevious,
    this.kwhPer100Miles,
    this.costPerMile,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'dateTime': dateTime.toIso8601String(),
        'odometer': odometer,
        'kwhAdded': kwhAdded,
        'totalCost': totalCost,
        'pricePerKwh': pricePerKwh,
        'chargingType': chargingType.name,
        'chargingFee': chargingFee,
        'notes': notes,
        'distanceSincePrevious': distanceSincePrevious,
        'kwhPer100Miles': kwhPer100Miles,
        'costPerMile': costPerMile,
      };

  factory EvChargingLogModel.fromJson(Map<String, dynamic> json) =>
      EvChargingLogModel(
        id: json['id']?.toString() ?? '',
        vehicleId: json['vehicleId']?.toString() ?? '',
        dateTime: json['dateTime'] != null
            ? (DateTime.tryParse(json['dateTime']) ?? DateTime.now())
            : DateTime.now(),
        odometer: (json['odometer'] as num?)?.toDouble() ?? 0.0,
        kwhAdded: (json['kwhAdded'] as num?)?.toDouble() ?? 0.0,
        totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0.0,
        pricePerKwh: (json['pricePerKwh'] as num?)?.toDouble() ??
            ((json['kwhAdded'] as num?) != null &&
                    (json['kwhAdded'] as num) > 0 &&
                    (json['totalCost'] as num?) != null
                ? ((json['totalCost'] as num).toDouble() /
                    (json['kwhAdded'] as num).toDouble())
                : 0.0),
        chargingType: EvChargingType.values.firstWhere(
          (t) => t.name == json['chargingType'],
          orElse: () => EvChargingType.home,
        ),
        chargingFee: (json['chargingFee'] as num?)?.toDouble(),
        notes: json['notes']?.toString(),
        distanceSincePrevious:
            (json['distanceSincePrevious'] as num?)?.toDouble(),
        kwhPer100Miles: (json['kwhPer100Miles'] as num?)?.toDouble(),
        costPerMile: (json['costPerMile'] as num?)?.toDouble(),
      );

  EvChargingLogModel copyWith({
    String? id,
    String? vehicleId,
    DateTime? dateTime,
    double? odometer,
    double? kwhAdded,
    double? totalCost,
    double? pricePerKwh,
    EvChargingType? chargingType,
    double? chargingFee,
    String? notes,
    double? distanceSincePrevious,
    double? kwhPer100Miles,
    double? costPerMile,
  }) {
    return EvChargingLogModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      dateTime: dateTime ?? this.dateTime,
      odometer: odometer ?? this.odometer,
      kwhAdded: kwhAdded ?? this.kwhAdded,
      totalCost: totalCost ?? this.totalCost,
      pricePerKwh: pricePerKwh ?? this.pricePerKwh,
      chargingType: chargingType ?? this.chargingType,
      chargingFee: chargingFee ?? this.chargingFee,
      notes: notes ?? this.notes,
      distanceSincePrevious:
          distanceSincePrevious ?? this.distanceSincePrevious,
      kwhPer100Miles: kwhPer100Miles ?? this.kwhPer100Miles,
      costPerMile: costPerMile ?? this.costPerMile,
    );
  }
}

/// Generic purpose categories for business trip mileage logging
enum BusinessTripPurpose {
  clientMeeting('Client Meeting'),
  businessDelivery('Business Delivery'),
  businessTravel('Business Travel'),
  workErrand('Work-Related Errand'),
  siteVisit('Site Visit'),
  other('Other Business Purpose');

  final String displayName;
  const BusinessTripPurpose(this.displayName);
}

/// Category classification for business vs personal tracking
enum MileageCategory {
  business('Business'),
  personal('Personal'),
  unclassified('Unclassified');

  final String displayName;
  const MileageCategory(this.displayName);
}

/// US Business mileage and tax deduction record
class BusinessTripModel {
  final String id;
  final String vehicleId;
  final DateTime dateTime;
  final double startOdometer;
  final double endOdometer;
  final double businessMiles; // endOdometer - startOdometer
  final BusinessTripPurpose purpose;
  final MileageCategory category;
  final String? clientOrBusinessName;
  final String? startLocation;
  final String? destination;
  final String? notes;
  final double businessUsePercentage; // Default 100.0 (0-100%)
  final double? userRatePerMile; // User-entered rate for this tax year
  final double? estimatedDeduction; // businessMiles * (pct/100) * userRatePerMile
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusinessTripModel({
    required this.id,
    required this.vehicleId,
    required this.dateTime,
    required this.startOdometer,
    required this.endOdometer,
    required this.businessMiles,
    required this.purpose,
    this.category = MileageCategory.business,
    this.clientOrBusinessName,
    this.startLocation,
    this.destination,
    this.notes,
    this.businessUsePercentage = 100.0,
    this.userRatePerMile,
    this.estimatedDeduction,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isDeductible => category == MileageCategory.business;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'dateTime': dateTime.toIso8601String(),
        'startOdometer': startOdometer,
        'endOdometer': endOdometer,
        'businessMiles': businessMiles,
        'purpose': purpose.name,
        'category': category.name,
        'clientOrBusinessName': clientOrBusinessName,
        'startLocation': startLocation,
        'destination': destination,
        'notes': notes,
        'businessUsePercentage': businessUsePercentage,
        'userRatePerMile': userRatePerMile,
        'estimatedDeduction': estimatedDeduction,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BusinessTripModel.fromJson(Map<String, dynamic> json) =>
      BusinessTripModel(
        id: json['id']?.toString() ?? '',
        vehicleId: json['vehicleId']?.toString() ?? '',
        dateTime: json['dateTime'] != null
            ? (DateTime.tryParse(json['dateTime']) ?? DateTime.now())
            : DateTime.now(),
        startOdometer: (json['startOdometer'] as num?)?.toDouble() ?? 0.0,
        endOdometer: (json['endOdometer'] as num?)?.toDouble() ?? 0.0,
        businessMiles: (json['businessMiles'] as num?)?.toDouble() ??
            (((json['endOdometer'] as num?)?.toDouble() ?? 0.0) -
                ((json['startOdometer'] as num?)?.toDouble() ?? 0.0)),
        purpose: BusinessTripPurpose.values.firstWhere(
          (p) => p.name == json['purpose'],
          orElse: () => BusinessTripPurpose.other,
        ),
        category: MileageCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => MileageCategory.business,
        ),
        clientOrBusinessName: json['clientOrBusinessName']?.toString(),
        startLocation: json['startLocation']?.toString(),
        destination: json['destination']?.toString(),
        notes: json['notes']?.toString(),
        businessUsePercentage:
            (json['businessUsePercentage'] as num?)?.toDouble() ?? 100.0,
        userRatePerMile: (json['userRatePerMile'] as num?)?.toDouble(),
        estimatedDeduction: (json['estimatedDeduction'] as num?)?.toDouble(),
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt']) ?? DateTime.now())
            : DateTime.now(),
      );

  BusinessTripModel copyWith({
    String? id,
    String? vehicleId,
    DateTime? dateTime,
    double? startOdometer,
    double? endOdometer,
    double? businessMiles,
    BusinessTripPurpose? purpose,
    MileageCategory? category,
    String? clientOrBusinessName,
    String? startLocation,
    String? destination,
    String? notes,
    double? businessUsePercentage,
    double? userRatePerMile,
    double? estimatedDeduction,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BusinessTripModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      dateTime: dateTime ?? this.dateTime,
      startOdometer: startOdometer ?? this.startOdometer,
      endOdometer: endOdometer ?? this.endOdometer,
      businessMiles: businessMiles ?? this.businessMiles,
      purpose: purpose ?? this.purpose,
      category: category ?? this.category,
      clientOrBusinessName: clientOrBusinessName ?? this.clientOrBusinessName,
      startLocation: startLocation ?? this.startLocation,
      destination: destination ?? this.destination,
      notes: notes ?? this.notes,
      businessUsePercentage:
          businessUsePercentage ?? this.businessUsePercentage,
      userRatePerMile: userRatePerMile ?? this.userRatePerMile,
      estimatedDeduction: estimatedDeduction ?? this.estimatedDeduction,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// User-configured IRS business mileage rate for a specific tax year
class TaxYearRateConfig {
  final int taxYear; // e.g. 2026, 2025, 2024
  final double ratePerMile; // e.g. 0.67 ($/mile)
  final DateTime? effectiveDate;
  final String? sourceNote; // e.g. "User verified IRS rate"
  final DateTime createdAt;
  final DateTime updatedAt;

  TaxYearRateConfig({
    required this.taxYear,
    required this.ratePerMile,
    this.effectiveDate,
    this.sourceNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'taxYear': taxYear,
        'ratePerMile': ratePerMile,
        'effectiveDate': effectiveDate?.toIso8601String(),
        'sourceNote': sourceNote,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TaxYearRateConfig.fromJson(Map<String, dynamic> json) =>
      TaxYearRateConfig(
        taxYear: (json['taxYear'] as num?)?.toInt() ?? DateTime.now().year,
        ratePerMile: (json['ratePerMile'] as num?)?.toDouble() ?? 0.0,
        effectiveDate: json['effectiveDate'] != null
            ? DateTime.tryParse(json['effectiveDate'])
            : null,
        sourceNote: json['sourceNote']?.toString(),
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt']) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt']) ?? DateTime.now())
            : DateTime.now(),
      );

  TaxYearRateConfig copyWith({
    int? taxYear,
    double? ratePerMile,
    DateTime? effectiveDate,
    String? sourceNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaxYearRateConfig(
      taxYear: taxYear ?? this.taxYear,
      ratePerMile: ratePerMile ?? this.ratePerMile,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      sourceNote: sourceNote ?? this.sourceNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// JSON Helper lists
List<VehicleProfile> vehiclesFromJson(String str) =>
    List<VehicleProfile>.from(json.decode(str).map((x) => VehicleProfile.fromJson(x)));

String vehiclesToJson(List<VehicleProfile> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

List<FuelFillUpModel> fillUpsFromJson(String str) =>
    List<FuelFillUpModel>.from(json.decode(str).map((x) => FuelFillUpModel.fromJson(x)));

String fillUpsToJson(List<FuelFillUpModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

List<EvChargingLogModel> chargingLogsFromJson(String str) =>
    List<EvChargingLogModel>.from(
        json.decode(str).map((x) => EvChargingLogModel.fromJson(x)));

String chargingLogsToJson(List<EvChargingLogModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

List<BusinessTripModel> businessTripsFromJson(String str) =>
    List<BusinessTripModel>.from(
        json.decode(str).map((x) => BusinessTripModel.fromJson(x)));

String businessTripsToJson(List<BusinessTripModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

List<TaxYearRateConfig> taxRatesFromJson(String str) =>
    List<TaxYearRateConfig>.from(
        json.decode(str).map((x) => TaxYearRateConfig.fromJson(x)));

String taxRatesToJson(List<TaxYearRateConfig> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
