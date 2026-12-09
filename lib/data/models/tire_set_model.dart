class TireSetModel {
  final String id;
  final String vehicleId;
  final String setName;
  final String brand;
  final String model;
  final String tireType; // All-Season, Summer, Winter / Snow, All-Terrain, Mud-Terrain, Performance, Run-Flat, Other
  final String tireSize;
  final String positionConfiguration; // All 4 Tires, Front Pair, Rear Pair, Individual, Spare Tire
  final String? purchaseDate;
  final double? purchasePrice;
  final String installationDate;
  final double installationOdometer;
  final int quantity;
  final String? vendor;
  final String? warrantyDuration;
  final String? warrantyExpiryDate;
  final String? dotCode;
  final int? treadDepth32nds;
  final String? notes;
  final String status; // Installed, Stored, Retired
  final String createdAt;
  final String updatedAt;

  const TireSetModel({
    required this.id,
    required this.vehicleId,
    required this.setName,
    required this.brand,
    required this.model,
    required this.tireType,
    required this.tireSize,
    this.positionConfiguration = 'All 4 Tires',
    this.purchaseDate,
    this.purchasePrice,
    required this.installationDate,
    required this.installationOdometer,
    this.quantity = 4,
    this.vendor,
    this.warrantyDuration,
    this.warrantyExpiryDate,
    this.dotCode,
    this.treadDepth32nds,
    this.notes,
    this.status = 'Installed',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'set_name': setName,
      'brand': brand,
      'model': model,
      'tire_type': tireType,
      'tire_size': tireSize,
      'position_configuration': positionConfiguration,
      'purchase_date': purchaseDate,
      'purchase_price': purchasePrice,
      'installation_date': installationDate,
      'installation_odometer': installationOdometer,
      'quantity': quantity,
      'vendor': vendor,
      'warranty_duration': warrantyDuration,
      'warranty_expiry_date': warrantyExpiryDate,
      'dot_code': dotCode,
      'tread_depth_32nds': treadDepth32nds,
      'notes': notes,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory TireSetModel.fromMap(Map<String, dynamic> map) {
    return TireSetModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      setName: map['set_name'] as String,
      brand: map['brand'] as String,
      model: map['model'] as String,
      tireType: map['tire_type'] as String,
      tireSize: map['tire_size'] as String,
      positionConfiguration: (map['position_configuration'] as String?) ?? 'All 4 Tires',
      purchaseDate: map['purchase_date'] as String?,
      purchasePrice: (map['purchase_price'] as num?)?.toDouble(),
      installationDate: map['installation_date'] as String,
      installationOdometer: (map['installation_odometer'] as num).toDouble(),
      quantity: (map['quantity'] as int?) ?? 4,
      vendor: map['vendor'] as String?,
      warrantyDuration: map['warranty_duration'] as String?,
      warrantyExpiryDate: map['warranty_expiry_date'] as String?,
      dotCode: map['dot_code'] as String?,
      treadDepth32nds: (map['tread_depth_32nds'] as num?)?.toInt(),
      notes: map['notes'] as String?,
      status: (map['status'] as String?) ?? 'Installed',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  TireSetModel copyWith({
    String? id,
    String? vehicleId,
    String? setName,
    String? brand,
    String? model,
    String? tireType,
    String? tireSize,
    String? positionConfiguration,
    String? purchaseDate,
    double? purchasePrice,
    String? installationDate,
    double? installationOdometer,
    int? quantity,
    String? vendor,
    String? warrantyDuration,
    String? warrantyExpiryDate,
    String? dotCode,
    int? treadDepth32nds,
    String? notes,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return TireSetModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      setName: setName ?? this.setName,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      tireType: tireType ?? this.tireType,
      tireSize: tireSize ?? this.tireSize,
      positionConfiguration: positionConfiguration ?? this.positionConfiguration,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      installationDate: installationDate ?? this.installationDate,
      installationOdometer: installationOdometer ?? this.installationOdometer,
      quantity: quantity ?? this.quantity,
      vendor: vendor ?? this.vendor,
      warrantyDuration: warrantyDuration ?? this.warrantyDuration,
      warrantyExpiryDate: warrantyExpiryDate ?? this.warrantyExpiryDate,
      dotCode: dotCode ?? this.dotCode,
      treadDepth32nds: treadDepth32nds ?? this.treadDepth32nds,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
