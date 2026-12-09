const _vehicleSentinel = Object();

class VehicleModel {
  final String id;
  final String name;
  final String make;
  final String model;
  final int year;
  final String? trim;
  final String vehicleType;
  final String fuelType;
  final String licensePlate;
  final String? vin;
  final String? color;
  final String? purchaseDate;
  final double? purchasePrice;
  final double currentOdometer;
  final String? engineCapacity;
  final String? transmission;
  final String ownershipType;
  final String? photoPath;
  final String? notes;
  final bool isDefault;
  final String status;
  final String? plateState;
  final String? titleStatus;
  final String createdAt;
  final String updatedAt;

  VehicleModel({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    this.trim,
    required this.vehicleType,
    required this.fuelType,
    required this.licensePlate,
    this.vin,
    this.color,
    this.purchaseDate,
    this.purchasePrice,
    required this.currentOdometer,
    this.engineCapacity,
    this.transmission,
    required this.ownershipType,
    this.photoPath,
    this.notes,
    this.isDefault = false,
    this.status = 'Active',
    this.plateState,
    this.titleStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName => '$year $make $model';
  String get formattedPlate =>
      (plateState != null && plateState!.isNotEmpty) ? '$plateState • $licensePlate' : licensePlate;
  bool get isArchived => status == 'Archived';
  bool get isSold => status == 'Sold';
  bool get isActive => status == 'Active';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'make': make,
      'model': model,
      'year': year,
      'trim': trim,
      'vehicle_type': vehicleType,
      'fuel_type': fuelType,
      'license_plate': licensePlate,
      'vin': vin,
      'color': color,
      'purchase_date': purchaseDate,
      'purchase_price': purchasePrice,
      'current_odometer': currentOdometer,
      'engine_capacity': engineCapacity,
      'transmission': transmission,
      'ownership_type': ownershipType,
      'photo_path': photoPath,
      'notes': notes,
      'is_default': isDefault ? 1 : 0,
      'status': status,
      'plate_state': plateState,
      'title_status': titleStatus,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] as String,
      name: map['name'] as String,
      make: map['make'] as String,
      model: map['model'] as String,
      year: (map['year'] as num).toInt(),
      trim: map['trim'] as String?,
      vehicleType: map['vehicle_type'] as String,
      fuelType: map['fuel_type'] as String,
      licensePlate: map['license_plate'] as String,
      vin: map['vin'] as String?,
      color: map['color'] as String?,
      purchaseDate: map['purchase_date'] as String?,
      purchasePrice: (map['purchase_price'] as num?)?.toDouble(),
      currentOdometer: (map['current_odometer'] as num?)?.toDouble() ?? 0.0,
      engineCapacity: map['engine_capacity'] as String?,
      transmission: map['transmission'] as String?,
      ownershipType: map['ownership_type'] as String,
      photoPath: map['photo_path'] as String?,
      notes: map['notes'] as String?,
      isDefault: (map['is_default'] as int?) == 1,
      status: (map['status'] as String?) ?? 'Active',
      plateState: map['plate_state'] as String?,
      titleStatus: map['title_status'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  VehicleModel copyWith({
    String? id,
    String? name,
    String? make,
    String? model,
    int? year,
    Object? trim = _vehicleSentinel,
    String? vehicleType,
    String? fuelType,
    String? licensePlate,
    Object? vin = _vehicleSentinel,
    Object? color = _vehicleSentinel,
    Object? purchaseDate = _vehicleSentinel,
    Object? purchasePrice = _vehicleSentinel,
    double? currentOdometer,
    Object? engineCapacity = _vehicleSentinel,
    Object? transmission = _vehicleSentinel,
    String? ownershipType,
    Object? photoPath = _vehicleSentinel,
    Object? notes = _vehicleSentinel,
    bool? isDefault,
    String? status,
    Object? plateState = _vehicleSentinel,
    Object? titleStatus = _vehicleSentinel,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      trim: identical(trim, _vehicleSentinel) ? this.trim : trim as String?,
      vehicleType: vehicleType ?? this.vehicleType,
      fuelType: fuelType ?? this.fuelType,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: identical(vin, _vehicleSentinel) ? this.vin : vin as String?,
      color: identical(color, _vehicleSentinel) ? this.color : color as String?,
      purchaseDate: identical(purchaseDate, _vehicleSentinel) ? this.purchaseDate : purchaseDate as String?,
      purchasePrice: identical(purchasePrice, _vehicleSentinel) ? this.purchasePrice : purchasePrice as double?,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      engineCapacity: identical(engineCapacity, _vehicleSentinel) ? this.engineCapacity : engineCapacity as String?,
      transmission: identical(transmission, _vehicleSentinel) ? this.transmission : transmission as String?,
      ownershipType: ownershipType ?? this.ownershipType,
      photoPath: identical(photoPath, _vehicleSentinel) ? this.photoPath : photoPath as String?,
      notes: identical(notes, _vehicleSentinel) ? this.notes : notes as String?,
      isDefault: isDefault ?? this.isDefault,
      status: status ?? this.status,
      plateState: identical(plateState, _vehicleSentinel) ? this.plateState : plateState as String?,
      titleStatus: identical(titleStatus, _vehicleSentinel) ? this.titleStatus : titleStatus as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
