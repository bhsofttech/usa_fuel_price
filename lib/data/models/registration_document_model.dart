class VehicleRegistrationModel {
  final String id;
  final String vehicleId;
  final String registrationNumber;
  final String registrationType;
  final String issueDate;
  final String expiryDate;
  final String? authority;
  final String? location;
  final double? renewalCost;
  final String? paymentDate;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? documentPath;
  final String status; // Active, Upcoming, Expired, Renewed, Cancelled
  final int reminderDaysBefore;
  final String? reminderId;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleRegistrationModel({
    required this.id,
    required this.vehicleId,
    required this.registrationNumber,
    required this.registrationType,
    required this.issueDate,
    required this.expiryDate,
    this.authority,
    this.location,
    this.renewalCost,
    this.paymentDate,
    this.paymentMethodId,
    this.paymentMethodName,
    this.documentPath,
    this.status = 'Active',
    this.reminderDaysBefore = 30,
    this.reminderId,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String evaluateStatus() {
    if (status == 'Renewed' || status == 'Cancelled') return status;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final issue = DateTime.tryParse(issueDate);
    final expiry = DateTime.tryParse(expiryDate);
    if (issue != null && issue.isAfter(today)) return 'Upcoming';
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
      'registration_number': registrationNumber,
      'registration_type': registrationType,
      'issue_date': issueDate,
      'expiry_date': expiryDate,
      'authority': authority,
      'location': location,
      'renewal_cost': renewalCost,
      'payment_date': paymentDate,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'document_path': documentPath,
      'status': status,
      'reminder_days_before': reminderDaysBefore,
      'reminder_id': reminderId,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleRegistrationModel.fromMap(Map<String, dynamic> map) {
    return VehicleRegistrationModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      registrationNumber: map['registration_number'] as String,
      registrationType: map['registration_type'] as String,
      issueDate: map['issue_date'] as String,
      expiryDate: map['expiry_date'] as String,
      authority: map['authority'] as String?,
      location: map['location'] as String?,
      renewalCost: (map['renewal_cost'] as num?)?.toDouble(),
      paymentDate: map['payment_date'] as String?,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      documentPath: map['document_path'] as String?,
      status: (map['status'] as String?) ?? 'Active',
      reminderDaysBefore: (map['reminder_days_before'] as num?)?.toInt() ?? 30,
      reminderId: map['reminder_id'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleRegistrationModel copyWith({
    String? id,
    String? vehicleId,
    String? registrationNumber,
    String? registrationType,
    String? issueDate,
    String? expiryDate,
    String? authority,
    String? location,
    double? renewalCost,
    String? paymentDate,
    String? paymentMethodId,
    String? paymentMethodName,
    String? documentPath,
    String? status,
    int? reminderDaysBefore,
    Object? reminderId = _unset,
    Object? expenseId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleRegistrationModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      registrationType: registrationType ?? this.registrationType,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      authority: authority ?? this.authority,
      location: location ?? this.location,
      renewalCost: renewalCost ?? this.renewalCost,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      documentPath: documentPath ?? this.documentPath,
      status: status ?? this.status,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      expenseId: identical(expenseId, _unset) ? this.expenseId : expenseId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class VehicleDocumentModel {
  final String id;
  final String vehicleId;
  final String title;
  final String category;
  final String? documentNumber;
  final String? issueDate;
  final String? expiryDate;
  final String? issuingAuthority;
  final String? description;
  final String? filePath;
  final String? fileType; // pdf, image, other
  final String status; // Active, Upcoming Expiry, Expired, Archived
  final bool reminderEnabled;
  final int reminderDaysBefore;
  final String? reminderId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleDocumentModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.category,
    this.documentNumber,
    this.issueDate,
    this.expiryDate,
    this.issuingAuthority,
    this.description,
    this.filePath,
    this.fileType,
    this.status = 'Active',
    this.reminderEnabled = false,
    this.reminderDaysBefore = 30,
    this.reminderId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String evaluateStatus() {
    if (status == 'Archived') return status;
    if (expiryDate == null || expiryDate!.isEmpty) return 'Active';
    final expiry = DateTime.tryParse(expiryDate!);
    if (expiry == null) return 'Active';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (expiry.isBefore(today)) return 'Expired';
    if (expiry.difference(today).inDays <= reminderDaysBefore) return 'Upcoming Expiry';
    return 'Active';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'category': category,
      'document_number': documentNumber,
      'issue_date': issueDate,
      'expiry_date': expiryDate,
      'issuing_authority': issuingAuthority,
      'description': description,
      'file_path': filePath,
      'file_type': fileType,
      'status': status,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_days_before': reminderDaysBefore,
      'reminder_id': reminderId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleDocumentModel.fromMap(Map<String, dynamic> map) {
    return VehicleDocumentModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      documentNumber: map['document_number'] as String?,
      issueDate: map['issue_date'] as String?,
      expiryDate: map['expiry_date'] as String?,
      issuingAuthority: map['issuing_authority'] as String?,
      description: map['description'] as String?,
      filePath: map['file_path'] as String?,
      fileType: map['file_type'] as String?,
      status: (map['status'] as String?) ?? 'Active',
      reminderEnabled: (map['reminder_enabled'] as int?) == 1,
      reminderDaysBefore: (map['reminder_days_before'] as num?)?.toInt() ?? 30,
      reminderId: map['reminder_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleDocumentModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? category,
    String? documentNumber,
    String? issueDate,
    String? expiryDate,
    String? issuingAuthority,
    String? description,
    String? filePath,
    String? fileType,
    String? status,
    bool? reminderEnabled,
    int? reminderDaysBefore,
    Object? reminderId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleDocumentModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      category: category ?? this.category,
      documentNumber: documentNumber ?? this.documentNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      issuingAuthority: issuingAuthority ?? this.issuingAuthority,
      description: description ?? this.description,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      status: status ?? this.status,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
