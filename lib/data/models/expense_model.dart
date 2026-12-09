const _expenseSentinel = Object();

class ExpenseModel {
  final String id;
  final String vehicleId;
  final String title;
  final String? categoryId;
  final String categoryName;
  final String expenseDate;
  final double amount;
  final double? odometer;
  final String? vendor;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? receiptPath;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  ExpenseModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    this.categoryId,
    required this.categoryName,
    required this.expenseDate,
    required this.amount,
    this.odometer,
    this.vendor,
    this.paymentMethodId,
    this.paymentMethodName,
    this.receiptPath,
    this.notes,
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
      'expense_date': expenseDate,
      'amount': amount,
      'odometer': odometer,
      'vendor': vendor,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'receipt_path': receiptPath,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      categoryId: map['category_id'] as String?,
      categoryName: (map['category_name'] as String?) ?? 'Other',
      expenseDate: map['expense_date'] as String,
      amount: (map['amount'] as num).toDouble(),
      odometer: (map['odometer'] as num?)?.toDouble(),
      vendor: map['vendor'] as String?,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  ExpenseModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    Object? categoryId = _expenseSentinel,
    String? categoryName,
    String? expenseDate,
    double? amount,
    Object? odometer = _expenseSentinel,
    Object? vendor = _expenseSentinel,
    Object? paymentMethodId = _expenseSentinel,
    Object? paymentMethodName = _expenseSentinel,
    Object? receiptPath = _expenseSentinel,
    Object? notes = _expenseSentinel,
    String? createdAt,
    String? updatedAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      categoryId: identical(categoryId, _expenseSentinel) ? this.categoryId : categoryId as String?,
      categoryName: categoryName ?? this.categoryName,
      expenseDate: expenseDate ?? this.expenseDate,
      amount: amount ?? this.amount,
      odometer: identical(odometer, _expenseSentinel) ? this.odometer : odometer as double?,
      vendor: identical(vendor, _expenseSentinel) ? this.vendor : vendor as String?,
      paymentMethodId: identical(paymentMethodId, _expenseSentinel) ? this.paymentMethodId : paymentMethodId as String?,
      paymentMethodName: identical(paymentMethodName, _expenseSentinel) ? this.paymentMethodName : paymentMethodName as String?,
      receiptPath: identical(receiptPath, _expenseSentinel) ? this.receiptPath : receiptPath as String?,
      notes: identical(notes, _expenseSentinel) ? this.notes : notes as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
