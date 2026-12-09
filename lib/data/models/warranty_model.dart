class VehicleWarrantyModel {
  final String id;
  final String vehicleId;
  final String warrantyName;
  final String provider;
  final String warrantyType;
  final String? referenceNumber;
  final String startDate;
  final String expiryDate;
  final String duration;
  final double? mileageLimit;
  final String? mileageLimitUnit;
  final double currentOdometer;
  final String coverageDescription;
  final double? cost;
  final String? documentPath;
  final String status; // Active, Upcoming, Expired, Cancelled, Archived
  final int reminderDaysBefore;
  final String? reminderId;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleWarrantyModel({
    required this.id,
    required this.vehicleId,
    required this.warrantyName,
    required this.provider,
    required this.warrantyType,
    this.referenceNumber,
    required this.startDate,
    required this.expiryDate,
    required this.duration,
    this.mileageLimit,
    this.mileageLimitUnit,
    this.currentOdometer = 0.0,
    required this.coverageDescription,
    this.cost,
    this.documentPath,
    this.status = 'Active',
    this.reminderDaysBefore = 30,
    this.reminderId,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String evaluateStatus({double? latestOdometer}) {
    if (status == 'Cancelled' || status == 'Archived') return status;
    final odo = latestOdometer ?? currentOdometer;
    if (mileageLimit != null && mileageLimit! > 0 && odo >= mileageLimit!) {
      return 'Expired';
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime.tryParse(startDate);
    final expiry = DateTime.tryParse(expiryDate);
    if (start != null && start.isAfter(today)) return 'Upcoming';
    if (expiry != null && expiry.isBefore(today)) return 'Expired';
    return 'Active';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'warranty_name': warrantyName,
      'provider': provider,
      'warranty_type': warrantyType,
      'reference_number': referenceNumber,
      'start_date': startDate,
      'expiry_date': expiryDate,
      'duration': duration,
      'mileage_limit': mileageLimit,
      'mileage_limit_unit': mileageLimitUnit,
      'current_odometer': currentOdometer,
      'coverage_description': coverageDescription,
      'cost': cost,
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

  factory VehicleWarrantyModel.fromMap(Map<String, dynamic> map) {
    return VehicleWarrantyModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      warrantyName: map['warranty_name'] as String,
      provider: map['provider'] as String,
      warrantyType: map['warranty_type'] as String,
      referenceNumber: map['reference_number'] as String?,
      startDate: map['start_date'] as String,
      expiryDate: map['expiry_date'] as String,
      duration: map['duration'] as String,
      mileageLimit: (map['mileage_limit'] as num?)?.toDouble(),
      mileageLimitUnit: map['mileage_limit_unit'] as String?,
      currentOdometer: (map['current_odometer'] as num?)?.toDouble() ?? 0.0,
      coverageDescription: map['coverage_description'] as String,
      cost: (map['cost'] as num?)?.toDouble(),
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

  VehicleWarrantyModel copyWith({
    String? id,
    String? vehicleId,
    String? warrantyName,
    String? provider,
    String? warrantyType,
    String? referenceNumber,
    String? startDate,
    String? expiryDate,
    String? duration,
    double? mileageLimit,
    String? mileageLimitUnit,
    double? currentOdometer,
    String? coverageDescription,
    double? cost,
    String? documentPath,
    String? status,
    int? reminderDaysBefore,
    Object? reminderId = _unset,
    Object? expenseId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleWarrantyModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      warrantyName: warrantyName ?? this.warrantyName,
      provider: provider ?? this.provider,
      warrantyType: warrantyType ?? this.warrantyType,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      duration: duration ?? this.duration,
      mileageLimit: mileageLimit ?? this.mileageLimit,
      mileageLimitUnit: mileageLimitUnit ?? this.mileageLimitUnit,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      coverageDescription: coverageDescription ?? this.coverageDescription,
      cost: cost ?? this.cost,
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

class WarrantyClaimModel {
  final String id;
  final String vehicleId;
  final String warrantyId;
  final String claimTitle;
  final String claimDate;
  final String? referenceNumber;
  final String description;
  final String provider;
  final String status; // Submitted, Under Review, Approved, Rejected, Completed, Cancelled
  final double? claimAmount;
  final double? approvedAmount;
  final String? resolutionDate;
  final String? documentPath;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const WarrantyClaimModel({
    required this.id,
    required this.vehicleId,
    required this.warrantyId,
    required this.claimTitle,
    required this.claimDate,
    this.referenceNumber,
    required this.description,
    required this.provider,
    this.status = 'Submitted',
    this.claimAmount,
    this.approvedAmount,
    this.resolutionDate,
    this.documentPath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'warranty_id': warrantyId,
      'claim_title': claimTitle,
      'claim_date': claimDate,
      'reference_number': referenceNumber,
      'description': description,
      'provider': provider,
      'status': status,
      'claim_amount': claimAmount,
      'approved_amount': approvedAmount,
      'resolution_date': resolutionDate,
      'document_path': documentPath,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory WarrantyClaimModel.fromMap(Map<String, dynamic> map) {
    return WarrantyClaimModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      warrantyId: map['warranty_id'] as String,
      claimTitle: map['claim_title'] as String,
      claimDate: map['claim_date'] as String,
      referenceNumber: map['reference_number'] as String?,
      description: map['description'] as String,
      provider: map['provider'] as String,
      status: (map['status'] as String?) ?? 'Submitted',
      claimAmount: (map['claim_amount'] as num?)?.toDouble(),
      approvedAmount: (map['approved_amount'] as num?)?.toDouble(),
      resolutionDate: map['resolution_date'] as String?,
      documentPath: map['document_path'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
