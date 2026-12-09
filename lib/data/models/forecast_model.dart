class VehicleForecastSettingsModel {
  final String id;
  final String? vehicleId;
  final int forecastMonths;
  final double expectedMonthlyDistance;
  final double expectedFuelPrice;
  final double expectedFuelMpg;
  final double expectedMonthlyMaintenance;
  final double expectedMonthlyOther;
  final String forecastMethod; // Historical Average, User-Defined Estimate, Fixed Monthly Amount, Fixed Yearly Amount
  final String updatedAt;

  const VehicleForecastSettingsModel({
    this.id = 'default',
    this.vehicleId,
    this.forecastMonths = 12,
    this.expectedMonthlyDistance = 1000.0,
    this.expectedFuelPrice = 3.50,
    this.expectedFuelMpg = 25.0,
    this.expectedMonthlyMaintenance = 50.0,
    this.expectedMonthlyOther = 0.0,
    this.forecastMethod = 'Historical Average',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'forecast_months': forecastMonths,
      'expected_monthly_distance': expectedMonthlyDistance,
      'expected_fuel_price': expectedFuelPrice,
      'expected_fuel_mpg': expectedFuelMpg,
      'expected_monthly_maintenance': expectedMonthlyMaintenance,
      'expected_monthly_other': expectedMonthlyOther,
      'forecast_method': forecastMethod,
      'updated_at': updatedAt,
    };
  }

  factory VehicleForecastSettingsModel.fromMap(Map<String, dynamic> map) {
    return VehicleForecastSettingsModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String?,
      forecastMonths: (map['forecast_months'] as num?)?.toInt() ?? 12,
      expectedMonthlyDistance: (map['expected_monthly_distance'] as num?)?.toDouble() ?? 1000.0,
      expectedFuelPrice: (map['expected_fuel_price'] as num?)?.toDouble() ?? 3.50,
      expectedFuelMpg: (map['expected_fuel_mpg'] as num?)?.toDouble() ?? 25.0,
      expectedMonthlyMaintenance: (map['expected_monthly_maintenance'] as num?)?.toDouble() ?? 50.0,
      expectedMonthlyOther: (map['expected_monthly_other'] as num?)?.toDouble() ?? 0.0,
      forecastMethod: (map['forecast_method'] as String?) ?? 'Historical Average',
      updatedAt: map['updated_at'] as String,
    );
  }
}
