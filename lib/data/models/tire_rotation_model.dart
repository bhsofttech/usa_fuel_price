class TireRotationModel {
  final String id;
  final String vehicleId;
  final String? tireSetId;
  final String rotationDate;
  final double odometer;
  final String rotationType; // Forward Cross, X-Pattern, Rearward Cross, Front-to-Back, Side-to-Side, 5-Tire, Custom
  final String? serviceProvider;
  final double rotationCost;
  final String? notes;
  final String? receiptPath;
  final String? expenseId;
  final String createdAt;

  const TireRotationModel({
    required this.id,
    required this.vehicleId,
    this.tireSetId,
    required this.rotationDate,
    required this.odometer,
    required this.rotationType,
    this.serviceProvider,
    this.rotationCost = 0.0,
    this.notes,
    this.receiptPath,
    this.expenseId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'tire_set_id': tireSetId,
      'rotation_date': rotationDate,
      'odometer': odometer,
      'rotation_type': rotationType,
      'service_provider': serviceProvider,
      'rotation_cost': rotationCost,
      'notes': notes,
      'receipt_path': receiptPath,
      'expense_id': expenseId,
      'created_at': createdAt,
    };
  }

  factory TireRotationModel.fromMap(Map<String, dynamic> map) {
    return TireRotationModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      tireSetId: map['tire_set_id'] as String?,
      rotationDate: map['rotation_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      rotationType: map['rotation_type'] as String,
      serviceProvider: map['service_provider'] as String?,
      rotationCost: (map['rotation_cost'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] as String?,
      receiptPath: map['receipt_path'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  TireRotationModel copyWith({
    String? id,
    String? vehicleId,
    String? tireSetId,
    String? rotationDate,
    double? odometer,
    String? rotationType,
    String? serviceProvider,
    double? rotationCost,
    String? notes,
    String? receiptPath,
    String? expenseId,
    String? createdAt,
  }) {
    return TireRotationModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      tireSetId: tireSetId ?? this.tireSetId,
      rotationDate: rotationDate ?? this.rotationDate,
      odometer: odometer ?? this.odometer,
      rotationType: rotationType ?? this.rotationType,
      serviceProvider: serviceProvider ?? this.serviceProvider,
      rotationCost: rotationCost ?? this.rotationCost,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      expenseId: expenseId ?? this.expenseId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
