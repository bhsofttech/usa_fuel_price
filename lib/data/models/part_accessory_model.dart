class VehiclePartModel {
  final String id;
  final String vehicleId;
  final String name;
  final String category;
  final bool isAccessory;
  final String brand;
  final String model;
  final String? partNumber;
  final String? serialNumber;
  final String purchaseDate;
  final double purchasePrice;
  final int quantity;
  final String? vendor;
  final String? installationDate;
  final double? installationOdometer;
  final double? installationCost;
  final String? warrantyDuration;
  final String? warrantyExpiryDate;
  final String? warrantyId;
  final String status; // Purchased, Installed, Stored, Removed, Replaced, Returned
  final String? receiptPath;
  final String? expenseId;
  final String? reminderId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehiclePartModel({
    required this.id,
    required this.vehicleId,
    required this.name,
    required this.category,
    this.isAccessory = false,
    required this.brand,
    required this.model,
    this.partNumber,
    this.serialNumber,
    required this.purchaseDate,
    required this.purchasePrice,
    this.quantity = 1,
    this.vendor,
    this.installationDate,
    this.installationOdometer,
    this.installationCost,
    this.warrantyDuration,
    this.warrantyExpiryDate,
    this.warrantyId,
    this.status = 'Purchased',
    this.receiptPath,
    this.expenseId,
    this.reminderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalCost => (purchasePrice * quantity) + (installationCost ?? 0.0);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'name': name,
      'category': category,
      'is_accessory': isAccessory ? 1 : 0,
      'brand': brand,
      'model': model,
      'part_number': partNumber,
      'serial_number': serialNumber,
      'purchase_date': purchaseDate,
      'purchase_price': purchasePrice,
      'quantity': quantity,
      'vendor': vendor,
      'installation_date': installationDate,
      'installation_odometer': installationOdometer,
      'installation_cost': installationCost,
      'warranty_duration': warrantyDuration,
      'warranty_expiry_date': warrantyExpiryDate,
      'warranty_id': warrantyId,
      'status': status,
      'receipt_path': receiptPath,
      'expense_id': expenseId,
      'reminder_id': reminderId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehiclePartModel.fromMap(Map<String, dynamic> map) {
    return VehiclePartModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      isAccessory: (map['is_accessory'] as int?) == 1,
      brand: map['brand'] as String,
      model: map['model'] as String,
      partNumber: map['part_number'] as String?,
      serialNumber: map['serial_number'] as String?,
      purchaseDate: map['purchase_date'] as String,
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      vendor: map['vendor'] as String?,
      installationDate: map['installation_date'] as String?,
      installationOdometer: (map['installation_odometer'] as num?)?.toDouble(),
      installationCost: (map['installation_cost'] as num?)?.toDouble(),
      warrantyDuration: map['warranty_duration'] as String?,
      warrantyExpiryDate: map['warranty_expiry_date'] as String?,
      warrantyId: map['warranty_id'] as String?,
      status: (map['status'] as String?) ?? 'Purchased',
      receiptPath: map['receipt_path'] as String?,
      expenseId: map['expense_id'] as String?,
      reminderId: map['reminder_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehiclePartModel copyWith({
    String? id,
    String? vehicleId,
    String? name,
    String? category,
    bool? isAccessory,
    String? brand,
    String? model,
    String? partNumber,
    String? serialNumber,
    String? purchaseDate,
    double? purchasePrice,
    int? quantity,
    String? vendor,
    String? installationDate,
    double? installationOdometer,
    double? installationCost,
    String? warrantyDuration,
    String? warrantyExpiryDate,
    String? warrantyId,
    String? status,
    String? receiptPath,
    Object? expenseId = _unset,
    Object? reminderId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehiclePartModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      name: name ?? this.name,
      category: category ?? this.category,
      isAccessory: isAccessory ?? this.isAccessory,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      partNumber: partNumber ?? this.partNumber,
      serialNumber: serialNumber ?? this.serialNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      quantity: quantity ?? this.quantity,
      vendor: vendor ?? this.vendor,
      installationDate: installationDate ?? this.installationDate,
      installationOdometer: installationOdometer ?? this.installationOdometer,
      installationCost: installationCost ?? this.installationCost,
      warrantyDuration: warrantyDuration ?? this.warrantyDuration,
      warrantyExpiryDate: warrantyExpiryDate ?? this.warrantyExpiryDate,
      warrantyId: warrantyId ?? this.warrantyId,
      status: status ?? this.status,
      receiptPath: receiptPath ?? this.receiptPath,
      expenseId: identical(expenseId, _unset) ? this.expenseId : expenseId as String?,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PartInstallationModel {
  final String id;
  final String vehicleId;
  final String partId;
  final String installationDate;
  final double installationOdometer;
  final String? location;
  final String? provider;
  final double installationCost;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const PartInstallationModel({
    required this.id,
    required this.vehicleId,
    required this.partId,
    required this.installationDate,
    required this.installationOdometer,
    this.location,
    this.provider,
    this.installationCost = 0.0,
    this.receiptPath,
    this.notes,
    this.expenseId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'part_id': partId,
      'installation_date': installationDate,
      'installation_odometer': installationOdometer,
      'location': location,
      'provider': provider,
      'installation_cost': installationCost,
      'receipt_path': receiptPath,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory PartInstallationModel.fromMap(Map<String, dynamic> map) {
    return PartInstallationModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      partId: map['part_id'] as String,
      installationDate: map['installation_date'] as String,
      installationOdometer: (map['installation_odometer'] as num).toDouble(),
      location: map['location'] as String?,
      provider: map['provider'] as String?,
      installationCost: (map['installation_cost'] as num?)?.toDouble() ?? 0.0,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class PartReplacementModel {
  final String id;
  final String vehicleId;
  final String? previousPartId;
  final String? newPartId;
  final String replacementDate;
  final double replacementOdometer;
  final double replacementCost;
  final double installationCost;
  final String? vendor;
  final String? warranty;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const PartReplacementModel({
    required this.id,
    required this.vehicleId,
    this.previousPartId,
    this.newPartId,
    required this.replacementDate,
    required this.replacementOdometer,
    this.replacementCost = 0.0,
    this.installationCost = 0.0,
    this.vendor,
    this.warranty,
    this.notes,
    this.expenseId,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalCost => replacementCost + installationCost;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'previous_part_id': previousPartId,
      'new_part_id': newPartId,
      'replacement_date': replacementDate,
      'replacement_odometer': replacementOdometer,
      'replacement_cost': replacementCost,
      'installation_cost': installationCost,
      'vendor': vendor,
      'warranty': warranty,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory PartReplacementModel.fromMap(Map<String, dynamic> map) {
    return PartReplacementModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      previousPartId: map['previous_part_id'] as String?,
      newPartId: map['new_part_id'] as String?,
      replacementDate: map['replacement_date'] as String,
      replacementOdometer: (map['replacement_odometer'] as num).toDouble(),
      replacementCost: (map['replacement_cost'] as num?)?.toDouble() ?? 0.0,
      installationCost: (map['installation_cost'] as num?)?.toDouble() ?? 0.0,
      vendor: map['vendor'] as String?,
      warranty: map['warranty'] as String?,
      notes: map['notes'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
