class InsurancePolicyModel {
  final String id;
  final String vehicleId;
  final String providerName;
  final String policyName;
  final String policyNumber;
  final String insuranceType;
  final String policyholderName;
  final String startDate;
  final String expiryDate;
  final double premiumAmount;
  final String paymentFrequency;
  final double? deductibleAmount;
  final double? comprehensiveDeductible;
  final String? liabilityLimits;
  final String? coverageDetails;
  final String? agentName;
  final String? agentPhone;
  final String? agentEmail;
  final String? providerPhone;
  final String? providerAddress;
  final String? policyDocumentPath;
  final String? insuranceCardPath;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String status; // Active, Upcoming, Expired, Cancelled, Archived
  final int reminderDaysBefore;
  final String? reminderId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const InsurancePolicyModel({
    required this.id,
    required this.vehicleId,
    required this.providerName,
    required this.policyName,
    required this.policyNumber,
    required this.insuranceType,
    required this.policyholderName,
    required this.startDate,
    required this.expiryDate,
    required this.premiumAmount,
    required this.paymentFrequency,
    this.deductibleAmount,
    this.comprehensiveDeductible,
    this.liabilityLimits,
    this.coverageDetails,
    this.agentName,
    this.agentPhone,
    this.agentEmail,
    this.providerPhone,
    this.providerAddress,
    this.policyDocumentPath,
    this.insuranceCardPath,
    this.paymentMethodId,
    this.paymentMethodName,
    this.status = 'Active',
    this.reminderDaysBefore = 30,
    this.reminderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String evaluateStatus() {
    if (status == 'Cancelled' || status == 'Archived') return status;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime.tryParse(startDate);
    final expiry = DateTime.tryParse(expiryDate);
    if (start != null && start.isAfter(today)) return 'Upcoming';
    if (expiry != null && expiry.isBefore(today)) return 'Expired';
    return 'Active';
  }

  int get daysUntilExpiry {
    final expiry = DateTime.tryParse(expiryDate);
    if (expiry == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return expiry.difference(today).inDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'provider_name': providerName,
      'policy_name': policyName,
      'policy_number': policyNumber,
      'insurance_type': insuranceType,
      'policyholder_name': policyholderName,
      'start_date': startDate,
      'expiry_date': expiryDate,
      'premium_amount': premiumAmount,
      'payment_frequency': paymentFrequency,
      'deductible_amount': deductibleAmount,
      'comprehensive_deductible': comprehensiveDeductible,
      'liability_limits': liabilityLimits,
      'coverage_details': coverageDetails,
      'agent_name': agentName,
      'agent_phone': agentPhone,
      'agent_email': agentEmail,
      'provider_phone': providerPhone,
      'provider_address': providerAddress,
      'policy_document_path': policyDocumentPath,
      'insurance_card_path': insuranceCardPath,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'status': status,
      'reminder_days_before': reminderDaysBefore,
      'reminder_id': reminderId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory InsurancePolicyModel.fromMap(Map<String, dynamic> map) {
    return InsurancePolicyModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      providerName: map['provider_name'] as String,
      policyName: map['policy_name'] as String,
      policyNumber: map['policy_number'] as String,
      insuranceType: map['insurance_type'] as String,
      policyholderName: map['policyholder_name'] as String,
      startDate: map['start_date'] as String,
      expiryDate: map['expiry_date'] as String,
      premiumAmount: (map['premium_amount'] as num).toDouble(),
      paymentFrequency: map['payment_frequency'] as String,
      deductibleAmount: (map['deductible_amount'] as num?)?.toDouble(),
      comprehensiveDeductible: (map['comprehensive_deductible'] as num?)?.toDouble(),
      liabilityLimits: map['liability_limits'] as String?,
      coverageDetails: map['coverage_details'] as String?,
      agentName: map['agent_name'] as String?,
      agentPhone: map['agent_phone'] as String?,
      agentEmail: map['agent_email'] as String?,
      providerPhone: map['provider_phone'] as String?,
      providerAddress: map['provider_address'] as String?,
      policyDocumentPath: map['policy_document_path'] as String?,
      insuranceCardPath: map['insurance_card_path'] as String?,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      status: (map['status'] as String?) ?? 'Active',
      reminderDaysBefore: (map['reminder_days_before'] as num?)?.toInt() ?? 30,
      reminderId: map['reminder_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  InsurancePolicyModel copyWith({
    String? id,
    String? vehicleId,
    String? providerName,
    String? policyName,
    String? policyNumber,
    String? insuranceType,
    String? policyholderName,
    String? startDate,
    String? expiryDate,
    double? premiumAmount,
    String? paymentFrequency,
    double? deductibleAmount,
    double? comprehensiveDeductible,
    String? liabilityLimits,
    String? coverageDetails,
    String? agentName,
    String? agentPhone,
    String? agentEmail,
    String? providerPhone,
    String? providerAddress,
    String? policyDocumentPath,
    String? insuranceCardPath,
    String? paymentMethodId,
    String? paymentMethodName,
    String? status,
    int? reminderDaysBefore,
    Object? reminderId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return InsurancePolicyModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      providerName: providerName ?? this.providerName,
      policyName: policyName ?? this.policyName,
      policyNumber: policyNumber ?? this.policyNumber,
      insuranceType: insuranceType ?? this.insuranceType,
      policyholderName: policyholderName ?? this.policyholderName,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      premiumAmount: premiumAmount ?? this.premiumAmount,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      deductibleAmount: deductibleAmount ?? this.deductibleAmount,
      comprehensiveDeductible: comprehensiveDeductible ?? this.comprehensiveDeductible,
      liabilityLimits: liabilityLimits ?? this.liabilityLimits,
      coverageDetails: coverageDetails ?? this.coverageDetails,
      agentName: agentName ?? this.agentName,
      agentPhone: agentPhone ?? this.agentPhone,
      agentEmail: agentEmail ?? this.agentEmail,
      providerPhone: providerPhone ?? this.providerPhone,
      providerAddress: providerAddress ?? this.providerAddress,
      policyDocumentPath: policyDocumentPath ?? this.policyDocumentPath,
      insuranceCardPath: insuranceCardPath ?? this.insuranceCardPath,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      status: status ?? this.status,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class InsurancePaymentModel {
  final String id;
  final String vehicleId;
  final String policyId;
  final String paymentDate;
  final double amount;
  final String paymentFrequency;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? paymentReference;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const InsurancePaymentModel({
    required this.id,
    required this.vehicleId,
    required this.policyId,
    required this.paymentDate,
    required this.amount,
    required this.paymentFrequency,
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
      'policy_id': policyId,
      'payment_date': paymentDate,
      'amount': amount,
      'payment_frequency': paymentFrequency,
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

  factory InsurancePaymentModel.fromMap(Map<String, dynamic> map) {
    return InsurancePaymentModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      policyId: map['policy_id'] as String,
      paymentDate: map['payment_date'] as String,
      amount: (map['amount'] as num).toDouble(),
      paymentFrequency: map['payment_frequency'] as String,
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

  InsurancePaymentModel copyWith({
    String? id,
    String? vehicleId,
    String? policyId,
    String? paymentDate,
    double? amount,
    String? paymentFrequency,
    String? paymentMethodId,
    String? paymentMethodName,
    String? paymentReference,
    String? receiptPath,
    String? notes,
    String? expenseId,
    String? createdAt,
    String? updatedAt,
  }) {
    return InsurancePaymentModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      policyId: policyId ?? this.policyId,
      paymentDate: paymentDate ?? this.paymentDate,
      amount: amount ?? this.amount,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      paymentReference: paymentReference ?? this.paymentReference,
      receiptPath: receiptPath ?? this.receiptPath,
      notes: notes ?? this.notes,
      expenseId: expenseId ?? this.expenseId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
