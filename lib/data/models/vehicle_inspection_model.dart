class VehicleInspectionModel {
  final String id;
  final String vehicleId;
  final String title;
  final String inspectionType;
  final String inspectionDate;
  final double odometer;
  final String provider;
  final String? location;
  final String result; // Passed, Failed, Conditional Pass, Pending, Not Completed
  final double cost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? certificateNumber;
  final String? certificateIssueDate;
  final String? certificateExpiryDate;
  final String? documentPath;
  final String status; // Upcoming, Completed, Failed, Overdue, Cancelled
  final int reminderDaysBefore;
  final String? reminderId;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleInspectionModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.inspectionType,
    required this.inspectionDate,
    required this.odometer,
    required this.provider,
    this.location,
    this.result = 'Passed',
    this.cost = 0.0,
    this.paymentMethodId,
    this.paymentMethodName,
    this.certificateNumber,
    this.certificateIssueDate,
    this.certificateExpiryDate,
    this.documentPath,
    this.status = 'Completed',
    this.reminderDaysBefore = 30,
    this.reminderId,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasCertificate => certificateNumber != null && certificateNumber!.isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'inspection_type': inspectionType,
      'inspection_date': inspectionDate,
      'odometer': odometer,
      'provider': provider,
      'location': location,
      'result': result,
      'cost': cost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'certificate_number': certificateNumber,
      'certificate_issue_date': certificateIssueDate,
      'certificate_expiry_date': certificateExpiryDate,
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

  factory VehicleInspectionModel.fromMap(Map<String, dynamic> map) {
    return VehicleInspectionModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      inspectionType: map['inspection_type'] as String,
      inspectionDate: map['inspection_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      provider: map['provider'] as String,
      location: map['location'] as String?,
      result: (map['result'] as String?) ?? 'Passed',
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      certificateNumber: map['certificate_number'] as String?,
      certificateIssueDate: map['certificate_issue_date'] as String?,
      certificateExpiryDate: map['certificate_expiry_date'] as String?,
      documentPath: map['document_path'] as String?,
      status: (map['status'] as String?) ?? 'Completed',
      reminderDaysBefore: (map['reminder_days_before'] as num?)?.toInt() ?? 30,
      reminderId: map['reminder_id'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleInspectionModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? inspectionType,
    String? inspectionDate,
    double? odometer,
    String? provider,
    String? location,
    String? result,
    double? cost,
    String? paymentMethodId,
    String? paymentMethodName,
    String? certificateNumber,
    String? certificateIssueDate,
    String? certificateExpiryDate,
    String? documentPath,
    String? status,
    int? reminderDaysBefore,
    Object? reminderId = _unset,
    Object? expenseId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleInspectionModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      inspectionType: inspectionType ?? this.inspectionType,
      inspectionDate: inspectionDate ?? this.inspectionDate,
      odometer: odometer ?? this.odometer,
      provider: provider ?? this.provider,
      location: location ?? this.location,
      result: result ?? this.result,
      cost: cost ?? this.cost,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      certificateNumber: certificateNumber ?? this.certificateNumber,
      certificateIssueDate: certificateIssueDate ?? this.certificateIssueDate,
      certificateExpiryDate: certificateExpiryDate ?? this.certificateExpiryDate,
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
