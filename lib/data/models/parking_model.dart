class ParkingLocationModel {
  final String id;
  final String? vehicleId;
  final String locationName;
  final String? address;
  final String parkingType;
  final bool isFavorite;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const ParkingLocationModel({
    required this.id,
    this.vehicleId,
    required this.locationName,
    this.address,
    required this.parkingType,
    this.isFavorite = true,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'location_name': locationName,
      'address': address,
      'parking_type': parkingType,
      'is_favorite': isFavorite ? 1 : 0,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory ParkingLocationModel.fromMap(Map<String, dynamic> map) {
    return ParkingLocationModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String?,
      locationName: map['location_name'] as String,
      address: map['address'] as String?,
      parkingType: map['parking_type'] as String,
      isFavorite: (map['is_favorite'] as int?) == 1,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class ParkingSessionModel {
  final String id;
  final String vehicleId;
  final String locationName;
  final String? address;
  final String parkingType;
  final String startDate;
  final String startTime;
  final String? endDate;
  final String? endTime;
  final int durationMinutes;
  final double cost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? referenceNumber;
  final String? receiptPath;
  final String status; // Active, Completed
  final String? reminderId;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const ParkingSessionModel({
    required this.id,
    required this.vehicleId,
    required this.locationName,
    this.address,
    required this.parkingType,
    required this.startDate,
    required this.startTime,
    this.endDate,
    this.endTime,
    this.durationMinutes = 0,
    this.cost = 0.0,
    this.paymentMethodId,
    this.paymentMethodName,
    this.referenceNumber,
    this.receiptPath,
    this.status = 'Completed',
    this.reminderId,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String get durationFormatted {
    final hrs = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (hrs > 0) return '${hrs}h ${mins}m';
    return '${mins}m';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'location_name': locationName,
      'address': address,
      'parking_type': parkingType,
      'start_date': startDate,
      'start_time': startTime,
      'end_date': endDate,
      'end_time': endTime,
      'duration_minutes': durationMinutes,
      'cost': cost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'reference_number': referenceNumber,
      'receipt_path': receiptPath,
      'status': status,
      'reminder_id': reminderId,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory ParkingSessionModel.fromMap(Map<String, dynamic> map) {
    return ParkingSessionModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      locationName: map['location_name'] as String,
      address: map['address'] as String?,
      parkingType: map['parking_type'] as String,
      startDate: map['start_date'] as String,
      startTime: map['start_time'] as String,
      endDate: map['end_date'] as String?,
      endTime: map['end_time'] as String?,
      durationMinutes: (map['duration_minutes'] as num?)?.toInt() ?? 0,
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      referenceNumber: map['reference_number'] as String?,
      receiptPath: map['receipt_path'] as String?,
      status: (map['status'] as String?) ?? 'Completed',
      reminderId: map['reminder_id'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  ParkingSessionModel copyWith({
    String? id,
    String? vehicleId,
    String? locationName,
    String? address,
    String? parkingType,
    String? startDate,
    String? startTime,
    String? endDate,
    String? endTime,
    int? durationMinutes,
    double? cost,
    String? paymentMethodId,
    String? paymentMethodName,
    String? referenceNumber,
    String? receiptPath,
    String? status,
    Object? reminderId = _unset,
    Object? expenseId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return ParkingSessionModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      locationName: locationName ?? this.locationName,
      address: address ?? this.address,
      parkingType: parkingType ?? this.parkingType,
      startDate: startDate ?? this.startDate,
      startTime: startTime ?? this.startTime,
      endDate: endDate ?? this.endDate,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      cost: cost ?? this.cost,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      receiptPath: receiptPath ?? this.receiptPath,
      status: status ?? this.status,
      reminderId: identical(reminderId, _unset) ? this.reminderId : reminderId as String?,
      expenseId: identical(expenseId, _unset) ? this.expenseId : expenseId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
