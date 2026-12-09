const _fuelSentinel = Object();

class FuelRecordModel {
  final String id;
  final String vehicleId;
  final String fuelDate;
  final double odometer;
  final String fuelType;
  final String? fuelGrade;
  final double fuelQuantity;
  final String fuelUnit;
  final double pricePerUnit;
  final double totalCost;
  final String? fuelStationName;
  final String? fuelStationLocation;
  final bool isFullTank;
  final String? paymentMethodId;
  final String? paymentMethodName;
  final String? receiptPath;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  // Runtime calculated properties (populated when analyzing history)
  final double? distanceTraveled;
  final double? fuelEconomy;

  FuelRecordModel({
    required this.id,
    required this.vehicleId,
    required this.fuelDate,
    required this.odometer,
    required this.fuelType,
    this.fuelGrade,
    required this.fuelQuantity,
    required this.fuelUnit,
    required this.pricePerUnit,
    required this.totalCost,
    this.fuelStationName,
    this.fuelStationLocation,
    this.isFullTank = true,
    this.paymentMethodId,
    this.paymentMethodName,
    this.receiptPath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.distanceTraveled,
    this.fuelEconomy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'fuel_date': fuelDate,
      'odometer': odometer,
      'fuel_type': fuelType,
      'fuel_grade': fuelGrade,
      'fuel_quantity': fuelQuantity,
      'fuel_unit': fuelUnit,
      'price_per_unit': pricePerUnit,
      'total_cost': totalCost,
      'fuel_station_name': fuelStationName,
      'fuel_station_location': fuelStationLocation,
      'is_full_tank': isFullTank ? 1 : 0,
      'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'receipt_path': receiptPath,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory FuelRecordModel.fromMap(Map<String, dynamic> map, {double? distanceTraveled, double? fuelEconomy}) {
    return FuelRecordModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      fuelDate: map['fuel_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      fuelType: map['fuel_type'] as String,
      fuelGrade: map['fuel_grade'] as String?,
      fuelQuantity: (map['fuel_quantity'] as num).toDouble(),
      fuelUnit: map['fuel_unit'] as String,
      pricePerUnit: (map['price_per_unit'] as num).toDouble(),
      totalCost: (map['total_cost'] as num).toDouble(),
      fuelStationName: map['fuel_station_name'] as String?,
      fuelStationLocation: map['fuel_station_location'] as String?,
      isFullTank: (map['is_full_tank'] as int?) == 1,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentMethodName: map['payment_method_name'] as String?,
      receiptPath: map['receipt_path'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      distanceTraveled: distanceTraveled,
      fuelEconomy: fuelEconomy,
    );
  }

  FuelRecordModel copyWith({
    String? id,
    String? vehicleId,
    String? fuelDate,
    double? odometer,
    String? fuelType,
    Object? fuelGrade = _fuelSentinel,
    double? fuelQuantity,
    String? fuelUnit,
    double? pricePerUnit,
    double? totalCost,
    Object? fuelStationName = _fuelSentinel,
    Object? fuelStationLocation = _fuelSentinel,
    bool? isFullTank,
    Object? paymentMethodId = _fuelSentinel,
    Object? paymentMethodName = _fuelSentinel,
    Object? receiptPath = _fuelSentinel,
    Object? notes = _fuelSentinel,
    String? createdAt,
    String? updatedAt,
    Object? distanceTraveled = _fuelSentinel,
    Object? fuelEconomy = _fuelSentinel,
  }) {
    return FuelRecordModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      fuelDate: fuelDate ?? this.fuelDate,
      odometer: odometer ?? this.odometer,
      fuelType: fuelType ?? this.fuelType,
      fuelGrade: identical(fuelGrade, _fuelSentinel) ? this.fuelGrade : fuelGrade as String?,
      fuelQuantity: fuelQuantity ?? this.fuelQuantity,
      fuelUnit: fuelUnit ?? this.fuelUnit,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      totalCost: totalCost ?? this.totalCost,
      fuelStationName: identical(fuelStationName, _fuelSentinel) ? this.fuelStationName : fuelStationName as String?,
      fuelStationLocation: identical(fuelStationLocation, _fuelSentinel) ? this.fuelStationLocation : fuelStationLocation as String?,
      isFullTank: isFullTank ?? this.isFullTank,
      paymentMethodId: identical(paymentMethodId, _fuelSentinel) ? this.paymentMethodId : paymentMethodId as String?,
      paymentMethodName: identical(paymentMethodName, _fuelSentinel) ? this.paymentMethodName : paymentMethodName as String?,
      receiptPath: identical(receiptPath, _fuelSentinel) ? this.receiptPath : receiptPath as String?,
      notes: identical(notes, _fuelSentinel) ? this.notes : notes as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distanceTraveled: identical(distanceTraveled, _fuelSentinel) ? this.distanceTraveled : distanceTraveled as double?,
      fuelEconomy: identical(fuelEconomy, _fuelSentinel) ? this.fuelEconomy : fuelEconomy as double?,
    );
  }
}
