class EmergencyContactModel {
  final String id;
  final String? vehicleId;
  final String contactName;
  final String contactType;
  final String phoneNumber;
  final String? alternatePhone;
  final String? email;
  final String? address;
  final String? relationship;
  final bool isFavorite;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const EmergencyContactModel({
    required this.id,
    this.vehicleId,
    required this.contactName,
    required this.contactType,
    required this.phoneNumber,
    this.alternatePhone,
    this.email,
    this.address,
    this.relationship,
    this.isFavorite = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'contact_name': contactName,
      'contact_type': contactType,
      'phone_number': phoneNumber,
      'alternate_phone': alternatePhone,
      'email': email,
      'address': address,
      'relationship': relationship,
      'is_favorite': isFavorite ? 1 : 0,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory EmergencyContactModel.fromMap(Map<String, dynamic> map) {
    return EmergencyContactModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String?,
      contactName: map['contact_name'] as String,
      contactType: map['contact_type'] as String,
      phoneNumber: map['phone_number'] as String,
      alternatePhone: map['alternate_phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      relationship: map['relationship'] as String?,
      isFavorite: (map['is_favorite'] as int?) == 1,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  EmergencyContactModel copyWith({
    String? id,
    String? vehicleId,
    String? contactName,
    String? contactType,
    String? phoneNumber,
    String? alternatePhone,
    String? email,
    String? address,
    String? relationship,
    bool? isFavorite,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return EmergencyContactModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      contactName: contactName ?? this.contactName,
      contactType: contactType ?? this.contactType,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      email: email ?? this.email,
      address: address ?? this.address,
      relationship: relationship ?? this.relationship,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class RoadsideAssistancePlanModel {
  final String id;
  final String vehicleId;
  final String providerName;
  final String? membershipNumber;
  final String? planName;
  final String? startDate;
  final String? expiryDate;
  final String phoneNumber;
  final String? alternatePhone;
  final String? email;
  final String? address;
  final String coverageDetails;
  final double? towingLimit;
  final String? distanceUnit;
  final double? planCost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? documentPath;
  final String status; // Active, Upcoming, Expired, Cancelled, Archived
  final bool reminderEnabled;
  final String? reminderId;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const RoadsideAssistancePlanModel({
    required this.id,
    required this.vehicleId,
    required this.providerName,
    this.membershipNumber,
    this.planName,
    this.startDate,
    this.expiryDate,
    required this.phoneNumber,
    this.alternatePhone,
    this.email,
    this.address,
    required this.coverageDetails,
    this.towingLimit,
    this.distanceUnit,
    this.planCost,
    this.paymentMethodId,
    this.paymentMethodName,
    this.documentPath,
    this.status = 'Active',
    this.reminderEnabled = false,
    this.reminderId,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String evaluateStatus() {
    if (status == 'Cancelled' || status == 'Archived') return status;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (startDate != null && startDate!.isNotEmpty) {
      final start = DateTime.tryParse(startDate!);
      if (start != null && start.isAfter(today)) return 'Upcoming';
    }
    if (expiryDate != null && expiryDate!.isNotEmpty) {
      final expiry = DateTime.tryParse(expiryDate!);
      if (expiry != null && expiry.isBefore(today)) return 'Expired';
    }
    return 'Active';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'provider_name': providerName,
      'membership_number': membershipNumber,
      'plan_name': planName,
      'start_date': startDate,
      'expiry_date': expiryDate,
      'phone_number': phoneNumber,
      'alternate_phone': alternatePhone,
      'email': email,
      'address': address,
      'coverage_details': coverageDetails,
      'towing_limit': towingLimit,
      'distance_unit': distanceUnit,
      'plan_cost': planCost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'document_path': documentPath,
      'status': status,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_id': reminderId,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory RoadsideAssistancePlanModel.fromMap(Map<String, dynamic> map) {
    return RoadsideAssistancePlanModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      providerName: map['provider_name'] as String,
      membershipNumber: map['membership_number'] as String?,
      planName: map['plan_name'] as String?,
      startDate: map['start_date'] as String?,
      expiryDate: map['expiry_date'] as String?,
      phoneNumber: map['phone_number'] as String,
      alternatePhone: map['alternate_phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      coverageDetails: map['coverage_details'] as String,
      towingLimit: (map['towing_limit'] as num?)?.toDouble(),
      distanceUnit: map['distance_unit'] as String?,
      planCost: (map['plan_cost'] as num?)?.toDouble(),
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      documentPath: map['document_path'] as String?,
      status: (map['status'] as String?) ?? 'Active',
      reminderEnabled: (map['reminder_enabled'] as int?) == 1,
      reminderId: map['reminder_id'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class RoadsideAssistanceEventModel {
  final String id;
  final String vehicleId;
  final String? planId;
  final String providerName;
  final String assistanceDate;
  final double? odometer;
  final String assistanceType;
  final String location;
  final String description;
  final double serviceCost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? referenceNumber;
  final String? receiptPath;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const RoadsideAssistanceEventModel({
    required this.id,
    required this.vehicleId,
    this.planId,
    required this.providerName,
    required this.assistanceDate,
    this.odometer,
    required this.assistanceType,
    required this.location,
    required this.description,
    this.serviceCost = 0.0,
    this.paymentMethodId,
    this.paymentMethodName,
    this.referenceNumber,
    this.receiptPath,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'plan_id': planId,
      'provider_name': providerName,
      'assistance_date': assistanceDate,
      'odometer': odometer,
      'assistance_type': assistanceType,
      'location': location,
      'description': description,
      'service_cost': serviceCost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'reference_number': referenceNumber,
      'receipt_path': receiptPath,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory RoadsideAssistanceEventModel.fromMap(Map<String, dynamic> map) {
    return RoadsideAssistanceEventModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      planId: map['plan_id'] as String?,
      providerName: map['provider_name'] as String,
      assistanceDate: map['assistance_date'] as String,
      odometer: (map['odometer'] as num?)?.toDouble(),
      assistanceType: map['assistance_type'] as String,
      location: map['location'] as String,
      description: map['description'] as String,
      serviceCost: (map['service_cost'] as num?)?.toDouble() ?? 0.0,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      referenceNumber: map['reference_number'] as String?,
      receiptPath: map['receipt_path'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class AccidentRecordModel {
  final String id;
  final String vehicleId;
  final String accidentDate;
  final String? accidentTime;
  final String location;
  final double odometer;
  final String accidentType;
  final String description;
  final String damageDescription;
  final String? otherPartyInfo;
  final String? otherPartyContact;
  final String insuranceProvider;
  final String? claimReference;
  final String? policeReportReference;
  final String? policeReportPath;
  final List<String> photoPaths;
  final List<String> documentPaths;
  final String status; // Recorded, Insurance Claim Pending, Under Review, Repair Pending, Repaired, Closed
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const AccidentRecordModel({
    required this.id,
    required this.vehicleId,
    required this.accidentDate,
    this.accidentTime,
    required this.location,
    required this.odometer,
    required this.accidentType,
    required this.description,
    required this.damageDescription,
    this.otherPartyInfo,
    this.otherPartyContact,
    required this.insuranceProvider,
    this.claimReference,
    this.policeReportReference,
    this.policeReportPath,
    this.photoPaths = const [],
    this.documentPaths = const [],
    this.status = 'Recorded',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'accident_date': accidentDate,
      'accident_time': accidentTime,
      'location': location,
      'odometer': odometer,
      'accident_type': accidentType,
      'description': description,
      'damage_description': damageDescription,
      'other_party_info': otherPartyInfo,
      'other_party_contact': otherPartyContact,
      'insurance_provider': insuranceProvider,
      'claim_reference': claimReference,
      'police_report_reference': policeReportReference,
      'police_report_path': policeReportPath,
      'photo_paths': photoPaths.isEmpty ? null : photoPaths.join('||'),
      'document_paths': documentPaths.isEmpty ? null : documentPaths.join('||'),
      'status': status,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory AccidentRecordModel.fromMap(Map<String, dynamic> map) {
    final pRaw = map['photo_paths'] as String?;
    final dRaw = map['document_paths'] as String?;
    return AccidentRecordModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      accidentDate: map['accident_date'] as String,
      accidentTime: map['accident_time'] as String?,
      location: map['location'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      accidentType: map['accident_type'] as String,
      description: map['description'] as String,
      damageDescription: map['damage_description'] as String,
      otherPartyInfo: map['other_party_info'] as String?,
      otherPartyContact: map['other_party_contact'] as String?,
      insuranceProvider: map['insurance_provider'] as String,
      claimReference: map['claim_reference'] as String?,
      policeReportReference: map['police_report_reference'] as String?,
      policeReportPath: map['police_report_path'] as String?,
      photoPaths: pRaw != null && pRaw.isNotEmpty ? pRaw.split('||') : const [],
      documentPaths: dRaw != null && dRaw.isNotEmpty ? dRaw.split('||') : const [],
      status: (map['status'] as String?) ?? 'Recorded',
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class AccidentExpenseModel {
  final String id;
  final String vehicleId;
  final String accidentId;
  final String title;
  final String expenseDate;
  final double amount;
  final String categoryName;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const AccidentExpenseModel({
    required this.id,
    required this.vehicleId,
    required this.accidentId,
    required this.title,
    required this.expenseDate,
    required this.amount,
    required this.categoryName,
    this.paymentMethodId,
    this.paymentMethodName,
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
      'accident_id': accidentId,
      'title': title,
      'expense_date': expenseDate,
      'amount': amount,
      'category_name': categoryName,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'receipt_path': receiptPath,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory AccidentExpenseModel.fromMap(Map<String, dynamic> map) {
    return AccidentExpenseModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      accidentId: map['accident_id'] as String,
      title: map['title'] as String,
      expenseDate: map['expense_date'] as String,
      amount: (map['amount'] as num).toDouble(),
      categoryName: map['category_name'] as String,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      expenseId: map['expense_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
