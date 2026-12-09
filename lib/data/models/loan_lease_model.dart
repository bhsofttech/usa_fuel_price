class VehicleLoanModel {
  final String id;
  final String vehicleId;
  final String lenderName;
  final String? accountReference;
  final double principalAmount;
  final double downPayment;
  final String startDate;
  final int loanTerm;
  final String loanTermUnit; // Months, Years
  final double interestRate;
  final double monthlyPayment;
  final int paymentDueDay;
  final String endDate;
  final double? manualRemainingBalance;
  final String status; // Active, Paid Off, Overdue, Cancelled, Archived
  final double? additionalFees;
  final String? documentPath;
  final String? reminderId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleLoanModel({
    required this.id,
    required this.vehicleId,
    required this.lenderName,
    this.accountReference,
    required this.principalAmount,
    this.downPayment = 0.0,
    required this.startDate,
    required this.loanTerm,
    this.loanTermUnit = 'Months',
    this.interestRate = 0.0,
    required this.monthlyPayment,
    this.paymentDueDay = 1,
    required this.endDate,
    this.manualRemainingBalance,
    this.status = 'Active',
    this.additionalFees,
    this.documentPath,
    this.reminderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get financedAmount => (principalAmount - downPayment).clamp(0.0, double.infinity);

  int get totalMonths => loanTermUnit == 'Years' ? loanTerm * 12 : loanTerm;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'lender_name': lenderName,
      'account_reference': accountReference,
      'principal_amount': principalAmount,
      'down_payment': downPayment,
      'start_date': startDate,
      'loan_term': loanTerm,
      'loan_term_unit': loanTermUnit,
      'interest_rate': interestRate,
      'monthly_payment': monthlyPayment,
      'payment_due_day': paymentDueDay,
      'end_date': endDate,
      'manual_remaining_balance': manualRemainingBalance,
      'status': status,
      'additional_fees': additionalFees,
      'document_path': documentPath,
      'reminder_id': reminderId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleLoanModel.fromMap(Map<String, dynamic> map) {
    return VehicleLoanModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      lenderName: map['lender_name'] as String,
      accountReference: map['account_reference'] as String?,
      principalAmount: (map['principal_amount'] as num).toDouble(),
      downPayment: (map['down_payment'] as num?)?.toDouble() ?? 0.0,
      startDate: map['start_date'] as String,
      loanTerm: (map['loan_term'] as num).toInt(),
      loanTermUnit: (map['loan_term_unit'] as String?) ?? 'Months',
      interestRate: (map['interest_rate'] as num?)?.toDouble() ?? 0.0,
      monthlyPayment: (map['monthly_payment'] as num).toDouble(),
      paymentDueDay: (map['payment_due_day'] as num?)?.toInt() ?? 1,
      endDate: map['end_date'] as String,
      manualRemainingBalance: (map['manual_remaining_balance'] as num?)?.toDouble(),
      status: (map['status'] as String?) ?? 'Active',
      additionalFees: (map['additional_fees'] as num?)?.toDouble(),
      documentPath: map['document_path'] as String?,
      reminderId: map['reminder_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleLoanModel copyWith({
    String? id,
    String? vehicleId,
    String? lenderName,
    String? accountReference,
    double? principalAmount,
    double? downPayment,
    String? startDate,
    int? loanTerm,
    String? loanTermUnit,
    double? interestRate,
    double? monthlyPayment,
    int? paymentDueDay,
    String? endDate,
    double? manualRemainingBalance,
    String? status,
    double? additionalFees,
    String? documentPath,
    Object? reminderId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleLoanModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      lenderName: lenderName ?? this.lenderName,
      accountReference: accountReference ?? this.accountReference,
      principalAmount: principalAmount ?? this.principalAmount,
      downPayment: downPayment ?? this.downPayment,
      startDate: startDate ?? this.startDate,
      loanTerm: loanTerm ?? this.loanTerm,
      loanTermUnit: loanTermUnit ?? this.loanTermUnit,
      interestRate: interestRate ?? this.interestRate,
      monthlyPayment: monthlyPayment ?? this.monthlyPayment,
      paymentDueDay: paymentDueDay ?? this.paymentDueDay,
      endDate: endDate ?? this.endDate,
      manualRemainingBalance: manualRemainingBalance ?? this.manualRemainingBalance,
      status: status ?? this.status,
      additionalFees: additionalFees ?? this.additionalFees,
      documentPath: documentPath ?? this.documentPath,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LoanPaymentModel {
  final String id;
  final String vehicleId;
  final String loanId;
  final String paymentDate;
  final double amount;
  final double? principalAmount;
  final double? interestAmount;
  final double? additionalFees;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? paymentReference;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const LoanPaymentModel({
    required this.id,
    required this.vehicleId,
    required this.loanId,
    required this.paymentDate,
    required this.amount,
    this.principalAmount,
    this.interestAmount,
    this.additionalFees,
    this.paymentMethodId,
    this.paymentMethodName,
    this.paymentReference,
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
      'loan_id': loanId,
      'payment_date': paymentDate,
      'amount': amount,
      'principal_amount': principalAmount,
      'interest_amount': interestAmount,
      'additional_fees': additionalFees,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'payment_reference': paymentReference,
      'receipt_path': receiptPath,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory LoanPaymentModel.fromMap(Map<String, dynamic> map) {
    return LoanPaymentModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      loanId: map['loan_id'] as String,
      paymentDate: map['payment_date'] as String,
      amount: (map['amount'] as num).toDouble(),
      principalAmount: (map['principal_amount'] as num?)?.toDouble(),
      interestAmount: (map['interest_amount'] as num?)?.toDouble(),
      additionalFees: (map['additional_fees'] as num?)?.toDouble(),
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      paymentReference: map['payment_reference'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class VehicleLeaseModel {
  final String id;
  final String vehicleId;
  final String leasingProvider;
  final String? leaseReference;
  final String startDate;
  final String endDate;
  final double monthlyPayment;
  final double downPayment;
  final int leaseTerm;
  final double mileageLimit;
  final String mileageLimitUnit; // Miles, Kilometers
  final double startOdometer;
  final double currentOdometer;
  final double? excessMileageRate;
  final double? residualValue;
  final int paymentDueDay;
  final String status; // Active, Upcoming, Expired, Completed, Cancelled, Archived
  final String? documentPath;
  final String? reminderId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleLeaseModel({
    required this.id,
    required this.vehicleId,
    required this.leasingProvider,
    this.leaseReference,
    required this.startDate,
    required this.endDate,
    required this.monthlyPayment,
    this.downPayment = 0.0,
    required this.leaseTerm,
    required this.mileageLimit,
    this.mileageLimitUnit = 'Miles',
    this.startOdometer = 0.0,
    this.currentOdometer = 0.0,
    this.excessMileageRate,
    this.residualValue,
    this.paymentDueDay = 1,
    this.status = 'Active',
    this.documentPath,
    this.reminderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get mileageUsed => (currentOdometer - startOdometer).clamp(0.0, double.infinity);
  double get remainingMileage => (mileageLimit - mileageUsed).clamp(0.0, double.infinity);
  double get excessMileage => (mileageUsed - mileageLimit).clamp(0.0, double.infinity);
  bool get isOverMileageLimit => mileageUsed > mileageLimit;
  double get estimatedExcessCost => excessMileageRate != null ? excessMileage * excessMileageRate! : 0.0;

  /// Projects total mileage used by lease end based on current daily pace.
  double? get projectedEndMileage {
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    if (start == null || end == null || !end.isAfter(start)) return null;
    final totalDays = end.difference(start).inDays;
    final elapsedDays = DateTime.now().difference(start).inDays;
    if (elapsedDays <= 0 || totalDays <= 0 || mileageUsed <= 0) return null;
    return (mileageUsed / elapsedDays) * totalDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'leasing_provider': leasingProvider,
      'lease_reference': leaseReference,
      'start_date': startDate,
      'end_date': endDate,
      'monthly_payment': monthlyPayment,
      'down_payment': downPayment,
      'lease_term': leaseTerm,
      'mileage_limit': mileageLimit,
      'mileage_limit_unit': mileageLimitUnit,
      'start_odometer': startOdometer,
      'current_odometer': currentOdometer,
      'excess_mileage_rate': excessMileageRate,
      'residual_value': residualValue,
      'payment_due_day': paymentDueDay,
      'status': status,
      'document_path': documentPath,
      'reminder_id': reminderId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleLeaseModel.fromMap(Map<String, dynamic> map) {
    return VehicleLeaseModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      leasingProvider: map['leasing_provider'] as String,
      leaseReference: map['lease_reference'] as String?,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      monthlyPayment: (map['monthly_payment'] as num).toDouble(),
      downPayment: (map['down_payment'] as num?)?.toDouble() ?? 0.0,
      leaseTerm: (map['lease_term'] as num).toInt(),
      mileageLimit: (map['mileage_limit'] as num).toDouble(),
      mileageLimitUnit: (map['mileage_limit_unit'] as String?) ?? 'Miles',
      startOdometer: (map['start_odometer'] as num?)?.toDouble() ?? 0.0,
      currentOdometer: (map['current_odometer'] as num?)?.toDouble() ?? 0.0,
      excessMileageRate: (map['excess_mileage_rate'] as num?)?.toDouble(),
      residualValue: (map['residual_value'] as num?)?.toDouble(),
      paymentDueDay: (map['payment_due_day'] as num?)?.toInt() ?? 1,
      status: (map['status'] as String?) ?? 'Active',
      documentPath: map['document_path'] as String?,
      reminderId: map['reminder_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleLeaseModel copyWith({
    String? id,
    String? vehicleId,
    String? leasingProvider,
    String? leaseReference,
    String? startDate,
    String? endDate,
    double? monthlyPayment,
    double? downPayment,
    int? leaseTerm,
    double? mileageLimit,
    String? mileageLimitUnit,
    double? startOdometer,
    double? currentOdometer,
    double? excessMileageRate,
    double? residualValue,
    int? paymentDueDay,
    String? status,
    String? documentPath,
    Object? reminderId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleLeaseModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      leasingProvider: leasingProvider ?? this.leasingProvider,
      leaseReference: leaseReference ?? this.leaseReference,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      monthlyPayment: monthlyPayment ?? this.monthlyPayment,
      downPayment: downPayment ?? this.downPayment,
      leaseTerm: leaseTerm ?? this.leaseTerm,
      mileageLimit: mileageLimit ?? this.mileageLimit,
      mileageLimitUnit: mileageLimitUnit ?? this.mileageLimitUnit,
      startOdometer: startOdometer ?? this.startOdometer,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      excessMileageRate: excessMileageRate ?? this.excessMileageRate,
      residualValue: residualValue ?? this.residualValue,
      paymentDueDay: paymentDueDay ?? this.paymentDueDay,
      status: status ?? this.status,
      documentPath: documentPath ?? this.documentPath,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LeasePaymentModel {
  final String id;
  final String vehicleId;
  final String leaseId;
  final String paymentDate;
  final double amount;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? paymentReference;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const LeasePaymentModel({
    required this.id,
    required this.vehicleId,
    required this.leaseId,
    required this.paymentDate,
    required this.amount,
    this.paymentMethodId,
    this.paymentMethodName,
    this.paymentReference,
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
      'lease_id': leaseId,
      'payment_date': paymentDate,
      'amount': amount,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'payment_reference': paymentReference,
      'receipt_path': receiptPath,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory LeasePaymentModel.fromMap(Map<String, dynamic> map) {
    return LeasePaymentModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      leaseId: map['lease_id'] as String,
      paymentDate: map['payment_date'] as String,
      amount: (map['amount'] as num).toDouble(),
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      paymentReference: map['payment_reference'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
