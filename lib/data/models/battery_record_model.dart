class BatteryRecordModel {
  final String id;
  final String vehicleId;
  final String brand;
  final String model;
  final String batteryType; // Lead-Acid (Flooded), AGM, Gel Cell, EFB, Lithium-Ion, Other
  final String? specification; // CCA, Voltage, Ah, Group Size
  final String? serialNumber;
  final String? purchaseDate;
  final String installationDate;
  final double installationOdometer;
  final double purchasePrice;
  final double installationCost;
  final double totalCost;
  final String? vendor;
  final String? warrantyDuration; // e.g. "36 Months"
  final String? warrantyExpiryDate;
  final String status; // Installed, Replaced, Stored, Testing Required
  final String? notes;
  final String? receiptPath;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const BatteryRecordModel({
    required this.id,
    required this.vehicleId,
    required this.brand,
    required this.model,
    required this.batteryType,
    this.specification,
    this.serialNumber,
    this.purchaseDate,
    required this.installationDate,
    required this.installationOdometer,
    required this.purchasePrice,
    this.installationCost = 0.0,
    required this.totalCost,
    this.vendor,
    this.warrantyDuration,
    this.warrantyExpiryDate,
    this.status = 'Installed',
    this.notes,
    this.receiptPath,
    this.expenseId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'brand': brand,
      'model': model,
      'battery_type': batteryType,
      'specification': specification,
      'serial_number': serialNumber,
      'purchase_date': purchaseDate,
      'installation_date': installationDate,
      'installation_odometer': installationOdometer,
      'purchase_price': purchasePrice,
      'installation_cost': installationCost,
      'total_cost': totalCost,
      'vendor': vendor,
      'warranty_duration': warrantyDuration,
      'warranty_expiry_date': warrantyExpiryDate,
      'status': status,
      'notes': notes,
      'receipt_path': receiptPath,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory BatteryRecordModel.fromMap(Map<String, dynamic> map) {
    return BatteryRecordModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      brand: map['brand'] as String,
      model: map['model'] as String,
      batteryType: map['battery_type'] as String,
      specification: map['specification'] as String?,
      serialNumber: map['serial_number'] as String?,
      purchaseDate: map['purchase_date'] as String?,
      installationDate: map['installation_date'] as String,
      installationOdometer: (map['installation_odometer'] as num).toDouble(),
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      installationCost: (map['installation_cost'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num).toDouble(),
      vendor: map['vendor'] as String?,
      warrantyDuration: map['warranty_duration'] as String?,
      warrantyExpiryDate: map['warranty_expiry_date'] as String?,
      status: (map['status'] as String?) ?? 'Installed',
      notes: map['notes'] as String?,
      receiptPath: map['receipt_path'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  BatteryRecordModel copyWith({
    String? id,
    String? vehicleId,
    String? brand,
    String? model,
    String? batteryType,
    String? specification,
    String? serialNumber,
    String? purchaseDate,
    String? installationDate,
    double? installationOdometer,
    double? purchasePrice,
    double? installationCost,
    double? totalCost,
    String? vendor,
    String? warrantyDuration,
    String? warrantyExpiryDate,
    String? status,
    String? notes,
    String? receiptPath,
    String? expenseId,
    String? createdAt,
    String? updatedAt,
  }) {
    return BatteryRecordModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      batteryType: batteryType ?? this.batteryType,
      specification: specification ?? this.specification,
      serialNumber: serialNumber ?? this.serialNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      installationDate: installationDate ?? this.installationDate,
      installationOdometer: installationOdometer ?? this.installationOdometer,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      installationCost: installationCost ?? this.installationCost,
      totalCost: totalCost ?? this.totalCost,
      vendor: vendor ?? this.vendor,
      warrantyDuration: warrantyDuration ?? this.warrantyDuration,
      warrantyExpiryDate: warrantyExpiryDate ?? this.warrantyExpiryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      expenseId: expenseId ?? this.expenseId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
