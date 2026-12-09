class VehicleTripModel {
  final String id;
  final String vehicleId;
  final String tripName;
  final String tripType;
  final String startDate;
  final String? startTime;
  final String? endDate;
  final String? endTime;
  final String startLocation;
  final String destination;
  final double startOdometer;
  final double? endOdometer;
  final double totalDistance;
  final String distanceUnit;
  final String? purpose;
  final double fuelCost;
  final double tollCost;
  final double parkingCost;
  final double otherCost;
  final double totalCost;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? attachmentPath;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleTripModel({
    required this.id,
    required this.vehicleId,
    required this.tripName,
    required this.tripType,
    required this.startDate,
    this.startTime,
    this.endDate,
    this.endTime,
    required this.startLocation,
    required this.destination,
    required this.startOdometer,
    this.endOdometer,
    required this.totalDistance,
    this.distanceUnit = 'Miles',
    this.purpose,
    this.fuelCost = 0.0,
    this.tollCost = 0.0,
    this.parkingCost = 0.0,
    this.otherCost = 0.0,
    this.totalCost = 0.0,
    this.paymentMethodId,
    this.paymentMethodName,
    this.attachmentPath,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'trip_name': tripName,
      'trip_type': tripType,
      'start_date': startDate,
      'start_time': startTime,
      'end_date': endDate,
      'end_time': endTime,
      'start_location': startLocation,
      'destination': destination,
      'start_odometer': startOdometer,
      'end_odometer': endOdometer,
      'total_distance': totalDistance,
      'distance_unit': distanceUnit,
      'purpose': purpose,
      'fuel_cost': fuelCost,
      'toll_cost': tollCost,
      'parking_cost': parkingCost,
      'other_cost': otherCost,
      'total_cost': totalCost,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'attachment_path': attachmentPath,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleTripModel.fromMap(Map<String, dynamic> map) {
    return VehicleTripModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      tripName: map['trip_name'] as String,
      tripType: map['trip_type'] as String,
      startDate: map['start_date'] as String,
      startTime: map['start_time'] as String?,
      endDate: map['end_date'] as String?,
      endTime: map['end_time'] as String?,
      startLocation: map['start_location'] as String,
      destination: map['destination'] as String,
      startOdometer: (map['start_odometer'] as num).toDouble(),
      endOdometer: (map['end_odometer'] as num?)?.toDouble(),
      totalDistance: (map['total_distance'] as num?)?.toDouble() ?? 0.0,
      distanceUnit: (map['distance_unit'] as String?) ?? 'Miles',
      purpose: map['purpose'] as String?,
      fuelCost: (map['fuel_cost'] as num?)?.toDouble() ?? 0.0,
      tollCost: (map['toll_cost'] as num?)?.toDouble() ?? 0.0,
      parkingCost: (map['parking_cost'] as num?)?.toDouble() ?? 0.0,
      otherCost: (map['other_cost'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num?)?.toDouble() ?? 0.0,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      attachmentPath: map['attachment_path'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const Object _unset = Object();

  VehicleTripModel copyWith({
    String? id,
    String? vehicleId,
    String? tripName,
    String? tripType,
    String? startDate,
    String? startTime,
    String? endDate,
    String? endTime,
    String? startLocation,
    String? destination,
    double? startOdometer,
    double? endOdometer,
    double? totalDistance,
    String? distanceUnit,
    String? purpose,
    double? fuelCost,
    double? tollCost,
    double? parkingCost,
    double? otherCost,
    double? totalCost,
    String? paymentMethodId,
    String? paymentMethodName,
    String? attachmentPath,
    Object? expenseId = _unset,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleTripModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      tripName: tripName ?? this.tripName,
      tripType: tripType ?? this.tripType,
      startDate: startDate ?? this.startDate,
      startTime: startTime ?? this.startTime,
      endDate: endDate ?? this.endDate,
      endTime: endTime ?? this.endTime,
      startLocation: startLocation ?? this.startLocation,
      destination: destination ?? this.destination,
      startOdometer: startOdometer ?? this.startOdometer,
      endOdometer: endOdometer ?? this.endOdometer,
      totalDistance: totalDistance ?? this.totalDistance,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      purpose: purpose ?? this.purpose,
      fuelCost: fuelCost ?? this.fuelCost,
      tollCost: tollCost ?? this.tollCost,
      parkingCost: parkingCost ?? this.parkingCost,
      otherCost: otherCost ?? this.otherCost,
      totalCost: totalCost ?? this.totalCost,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      expenseId: identical(expenseId, _unset) ? this.expenseId : expenseId as String?,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TripExpenseModel {
  final String id;
  final String vehicleId;
  final String tripId;
  final String categoryName;
  final double amount;
  final String expenseDate;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? receiptPath;
  final String? notes;
  final String? expenseId;
  final String createdAt;
  final String updatedAt;

  const TripExpenseModel({
    required this.id,
    required this.vehicleId,
    required this.tripId,
    required this.categoryName,
    required this.amount,
    required this.expenseDate,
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
      'trip_id': tripId,
      'category_name': categoryName,
      'amount': amount,
      'expense_date': expenseDate,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'receipt_path': receiptPath,
      'notes': notes,
      'expense_id': expenseId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory TripExpenseModel.fromMap(Map<String, dynamic> map) {
    return TripExpenseModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      tripId: map['trip_id'] as String,
      categoryName: map['category_name'] as String,
      amount: (map['amount'] as num).toDouble(),
      expenseDate: map['expense_date'] as String,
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
