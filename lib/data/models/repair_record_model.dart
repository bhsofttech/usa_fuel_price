class RepairRecordModel {
  final String id;
  final String vehicleId;
  final String title;
  final String? categoryId;
  final String categoryName;
  final String repairDate;
  final double odometer;
  final String repairShop;
  final String? mechanicName;
  final String description;
  final String? partsReplaced;
  final double partsCost;
  final double laborCost;
  final double additionalCost;
  final double totalCost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? warrantyDetails;
  final String? receiptPath;
  final String? notes;
  final String repairStatus; // Completed, In Progress, Pending Parts, Scheduled
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const RepairRecordModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    this.categoryId,
    required this.categoryName,
    required this.repairDate,
    required this.odometer,
    required this.repairShop,
    this.mechanicName,
    required this.description,
    this.partsReplaced,
    this.partsCost = 0.0,
    this.laborCost = 0.0,
    this.additionalCost = 0.0,
    required this.totalCost,
    this.paymentMethodId,
    this.paymentMethodName,
    this.warrantyDetails,
    this.receiptPath,
    this.notes,
    this.repairStatus = 'Completed',
    this.expenseId,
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
      'repair_date': repairDate,
      'odometer': odometer,
      'repair_shop': repairShop,
      'mechanic_name': mechanicName,
      'description': description,
      'parts_replaced': partsReplaced,
      'parts_cost': partsCost,
      'labor_cost': laborCost,
      'additional_cost': additionalCost,
      'total_cost': totalCost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'warranty_details': warrantyDetails,
      'receipt_path': receiptPath,
      'notes': notes,
      'repair_status': repairStatus,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory RepairRecordModel.fromMap(Map<String, dynamic> map) {
    return RepairRecordModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      categoryId: map['category_id'] as String?,
      categoryName: map['category_name'] as String,
      repairDate: map['repair_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      repairShop: map['repair_shop'] as String,
      mechanicName: map['mechanic_name'] as String?,
      description: map['description'] as String,
      partsReplaced: map['parts_replaced'] as String?,
      partsCost: (map['parts_cost'] as num?)?.toDouble() ?? 0.0,
      laborCost: (map['labor_cost'] as num?)?.toDouble() ?? 0.0,
      additionalCost: (map['additional_cost'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num).toDouble(),
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      warrantyDetails: map['warranty_details'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      repairStatus: (map['repair_status'] as String?) ?? 'Completed',
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  RepairRecordModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? categoryId,
    String? categoryName,
    String? repairDate,
    double? odometer,
    String? repairShop,
    String? mechanicName,
    String? description,
    String? partsReplaced,
    double? partsCost,
    double? laborCost,
    double? additionalCost,
    double? totalCost,
    String? paymentMethodId,
    String? paymentMethodName,
    String? warrantyDetails,
    String? receiptPath,
    String? notes,
    String? repairStatus,
    String? expenseId,
    String? createdAt,
    String? updatedAt,
  }) {
    return RepairRecordModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      repairDate: repairDate ?? this.repairDate,
      odometer: odometer ?? this.odometer,
      repairShop: repairShop ?? this.repairShop,
      mechanicName: mechanicName ?? this.mechanicName,
      description: description ?? this.description,
      partsReplaced: partsReplaced ?? this.partsReplaced,
      partsCost: partsCost ?? this.partsCost,
      laborCost: laborCost ?? this.laborCost,
      additionalCost: additionalCost ?? this.additionalCost,
      totalCost: totalCost ?? this.totalCost,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      warrantyDetails: warrantyDetails ?? this.warrantyDetails,
      receiptPath: receiptPath ?? this.receiptPath,
      notes: notes ?? this.notes,
      repairStatus: repairStatus ?? this.repairStatus,
      expenseId: expenseId ?? this.expenseId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
