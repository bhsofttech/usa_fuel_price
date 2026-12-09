class MaintenanceRecordModel {
  final String id;
  final String vehicleId;
  final String title;
  final String? categoryId;
  final String categoryName;
  final String serviceDate;
  final double odometer;
  final String providerName;
  final String? garageName;
  final String? location;
  final double laborCost;
  final double partsCost;
  final double additionalCost;
  final double totalCost;
  final String? partsReplaced;
  final String description;
  final String? notes;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? receiptPath;
  final String serviceStatus;
  final String? expenseId;
  final String? reminderId;
  final String createdAt;
  final String updatedAt;

  MaintenanceRecordModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    this.categoryId,
    required this.categoryName,
    required this.serviceDate,
    required this.odometer,
    required this.providerName,
    this.garageName,
    this.location,
    this.laborCost = 0.0,
    this.partsCost = 0.0,
    this.additionalCost = 0.0,
    required this.totalCost,
    this.partsReplaced,
    required this.description,
    this.notes,
    this.paymentMethodId,
    this.paymentMethodName,
    this.receiptPath,
    this.serviceStatus = 'Completed',
    this.expenseId,
    this.reminderId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'category_id': categoryId,
      'category_name': categoryName,
      'service_date': serviceDate,
      'odometer': odometer,
      'provider_name': providerName,
      'garage_name': garageName,
      'location': location,
      'labor_cost': laborCost,
      'parts_cost': partsCost,
      'additional_cost': additionalCost,
      'total_cost': totalCost,
      'parts_replaced': partsReplaced,
      'description': description,
      'notes': notes,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'receipt_path': receiptPath,
      'service_status': serviceStatus,
      'expense_id': expenseId,
      'reminder_id': reminderId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory MaintenanceRecordModel.fromMap(Map<String, dynamic> map) {
    return MaintenanceRecordModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      categoryId: map['category_id'] as String?,
      categoryName: (map['category_name'] as String?) ?? 'General Service',
      serviceDate: map['service_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      providerName: map['provider_name'] as String,
      garageName: map['garage_name'] as String?,
      location: map['location'] as String?,
      laborCost: (map['labor_cost'] as num?)?.toDouble() ?? 0.0,
      partsCost: (map['parts_cost'] as num?)?.toDouble() ?? 0.0,
      additionalCost: (map['additional_cost'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num).toDouble(),
      partsReplaced: map['parts_replaced'] as String?,
      description: (map['description'] as String?) ?? '',
      notes: map['notes'] as String?,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      receiptPath: map['receipt_path'] as String?,
      serviceStatus: (map['service_status'] as String?) ?? 'Completed',
      expenseId: map['expense_id'] as String?,
      reminderId: map['reminder_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  MaintenanceRecordModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? categoryId,
    String? categoryName,
    String? serviceDate,
    double? odometer,
    String? providerName,
    String? garageName,
    String? location,
    double? laborCost,
    double? partsCost,
    double? additionalCost,
    double? totalCost,
    String? partsReplaced,
    String? description,
    String? notes,
    String? paymentMethodId,
    String? paymentMethodName,
    String? receiptPath,
    String? serviceStatus,
    String? expenseId,
    String? reminderId,
    String? createdAt,
    String? updatedAt,
  }) {
    return MaintenanceRecordModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      serviceDate: serviceDate ?? this.serviceDate,
      odometer: odometer ?? this.odometer,
      providerName: providerName ?? this.providerName,
      garageName: garageName ?? this.garageName,
      location: location ?? this.location,
      laborCost: laborCost ?? this.laborCost,
      partsCost: partsCost ?? this.partsCost,
      additionalCost: additionalCost ?? this.additionalCost,
      totalCost: totalCost ?? this.totalCost,
      partsReplaced: partsReplaced ?? this.partsReplaced,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      receiptPath: receiptPath ?? this.receiptPath,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      expenseId: expenseId ?? this.expenseId,
      reminderId: reminderId ?? this.reminderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
