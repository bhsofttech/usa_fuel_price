class TireReplacementModel {
  final String id;
  final String vehicleId;
  final String? oldTireSetId;
  final String? newTireSetId;
  final String replacementDate;
  final double odometer;
  final String brand;
  final String model;
  final String size;
  final int quantity;
  final double tirePrice;
  final double installationCost;
  final double totalCost;
  final String? vendor;
  final String? warranty;
  final String? notes;
  final String? receiptPath;
  final String? expenseId;
  final String createdAt;

  const TireReplacementModel({
    required this.id,
    required this.vehicleId,
    this.oldTireSetId,
    this.newTireSetId,
    required this.replacementDate,
    required this.odometer,
    required this.brand,
    required this.model,
    required this.size,
    this.quantity = 4,
    required this.tirePrice,
    this.installationCost = 0.0,
    required this.totalCost,
    this.vendor,
    this.warranty,
    this.notes,
    this.receiptPath,
    this.expenseId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'old_tire_set_id': oldTireSetId,
      'new_tire_set_id': newTireSetId,
      'replacement_date': replacementDate,
      'odometer': odometer,
      'brand': brand,
      'model': model,
      'size': size,
      'quantity': quantity,
      'tire_price': tirePrice,
      'installation_cost': installationCost,
      'total_cost': totalCost,
      'vendor': vendor,
      'warranty': warranty,
      'notes': notes,
      'receipt_path': receiptPath,
      'expense_id': expenseId,
      'created_at': createdAt,
    };
  }

  factory TireReplacementModel.fromMap(Map<String, dynamic> map) {
    return TireReplacementModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      oldTireSetId: map['old_tire_set_id'] as String?,
      newTireSetId: map['new_tire_set_id'] as String?,
      replacementDate: map['replacement_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      brand: map['brand'] as String,
      model: map['model'] as String,
      size: map['size'] as String,
      quantity: (map['quantity'] as int?) ?? 4,
      tirePrice: (map['tire_price'] as num).toDouble(),
      installationCost: (map['installation_cost'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num).toDouble(),
      vendor: map['vendor'] as String?,
      warranty: map['warranty'] as String?,
      notes: map['notes'] as String?,
      receiptPath: map['receipt_path'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  TireReplacementModel copyWith({
    String? id,
    String? vehicleId,
    String? oldTireSetId,
    String? newTireSetId,
    String? replacementDate,
    double? odometer,
    String? brand,
    String? model,
    String? size,
    int? quantity,
    double? tirePrice,
    double? installationCost,
    double? totalCost,
    String? vendor,
    String? warranty,
    String? notes,
    String? receiptPath,
    String? expenseId,
    String? createdAt,
  }) {
    return TireReplacementModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      oldTireSetId: oldTireSetId ?? this.oldTireSetId,
      newTireSetId: newTireSetId ?? this.newTireSetId,
      replacementDate: replacementDate ?? this.replacementDate,
      odometer: odometer ?? this.odometer,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
      tirePrice: tirePrice ?? this.tirePrice,
      installationCost: installationCost ?? this.installationCost,
      totalCost: totalCost ?? this.totalCost,
      vendor: vendor ?? this.vendor,
      warranty: warranty ?? this.warranty,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      expenseId: expenseId ?? this.expenseId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
