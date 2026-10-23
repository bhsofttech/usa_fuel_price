import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/services/fuel_mileage_export_service.dart';

/// GetX Controller for Multi-Vehicle Garage, Fuel Economy Tracker, and IRS Business Mileage Tracker.
/// Zero dummy data, zero prefilled values, 100% offline local storage.
class GarageController extends GetxController {
  static const String _vehiclesKey = 'user_garage_vehicles';
  static const String _activeVehicleKey = 'user_active_vehicle_id';
  static const String _fillUpsKey = 'user_garage_fillups';
  static const String _chargingLogsKey = 'user_garage_charging_logs';
  static const String _businessTripsKey = 'user_garage_business_trips';
  static const String _taxRatesKey = 'user_garage_tax_rates';

  // --- Observable State ---
  final RxList<VehicleProfile> vehicles = <VehicleProfile>[].obs;
  final RxnString activeVehicleId = RxnString();
  final RxList<FuelFillUpModel> fillUps = <FuelFillUpModel>[].obs;
  final RxList<EvChargingLogModel> chargingLogs = <EvChargingLogModel>[].obs;
  final RxList<BusinessTripModel> businessTrips = <BusinessTripModel>[].obs;
  final RxList<TaxYearRateConfig> taxRates = <TaxYearRateConfig>[].obs;

  // Selected filters
  final RxnString filterVehicleId = RxnString(); // null means All Vehicles
  final RxInt selectedTaxYear = DateTime.now().year.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAllData();
  }

  // ==========================================
  // PERSISTENCE & INITIALIZATION
  // ==========================================

  Future<void> loadAllData() async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();

      // 1. Vehicles
      final vehiclesJson = prefs.getString(_vehiclesKey);
      if (vehiclesJson != null && vehiclesJson.isNotEmpty) {
        vehicles.value = vehiclesFromJson(vehiclesJson);
      } else {
        vehicles.clear();
      }

      // 2. Active Vehicle
      activeVehicleId.value = prefs.getString(_activeVehicleKey);
      if (activeVehicleId.value == null && vehicles.isNotEmpty) {
        final nonArchived = vehicles.where((v) => !v.isArchived).toList();
        if (nonArchived.isNotEmpty) {
          activeVehicleId.value = nonArchived.first.id;
        }
      }

      // 3. Fill-Ups
      final fillUpsJson = prefs.getString(_fillUpsKey);
      if (fillUpsJson != null && fillUpsJson.isNotEmpty) {
        final raw = fillUpsFromJson(fillUpsJson);
        fillUps.value = _recomputeAllFillUps(raw);
      } else {
        fillUps.clear();
      }

      // 4. EV Charging Logs
      final chargingJson = prefs.getString(_chargingLogsKey);
      if (chargingJson != null && chargingJson.isNotEmpty) {
        final raw = chargingLogsFromJson(chargingJson);
        chargingLogs.value = _recomputeAllChargingLogs(raw);
      } else {
        chargingLogs.clear();
      }

      // 5. Tax Rates
      final taxRatesJson = prefs.getString(_taxRatesKey);
      if (taxRatesJson != null && taxRatesJson.isNotEmpty) {
        taxRates.value = taxRatesFromJson(taxRatesJson);
      } else {
        taxRates.clear();
      }

      // 6. Business Trips
      final tripsJson = prefs.getString(_businessTripsKey);
      if (tripsJson != null && tripsJson.isNotEmpty) {
        final raw = businessTripsFromJson(tripsJson);
        businessTrips.value = _recomputeAllTripsWithRates(raw);
      } else {
        businessTrips.clear();
      }
    } catch (e) {
      debugPrint('Error loading garage data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ==========================================
  // VEHICLE MANAGEMENT
  // ==========================================

  VehicleProfile? get activeVehicle {
    if (activeVehicleId.value == null) return null;
    return vehicles.firstWhereOrNull((v) => v.id == activeVehicleId.value);
  }

  List<VehicleProfile> get activeVehicles =>
      vehicles.where((v) => !v.isArchived).toList();

  Map<String, VehicleProfile> get vehicleMap =>
      {for (var v in vehicles) v.id: v};

  Future<void> setActiveVehicle(String id) async {
    activeVehicleId.value = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeVehicleKey, id);
  }

  Future<VehicleProfile> addVehicle({
    required String nickname,
    required VehicleCategory category,
    required VehicleFuelTypeConfig fuelType,
    required double currentOdometer,
    String? year,
    String? customDescription,
    double? baselineMpg,
    double? evKwhPer100Miles,
    double? fuelTankCapacityGallons,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? notes,
  }) async {
    final now = DateTime.now();
    final newVehicle = VehicleProfile(
      id: 'veh_${now.millisecondsSinceEpoch}',
      nickname: nickname.trim(),
      category: category,
      fuelType: fuelType,
      currentOdometer: currentOdometer >= 0 ? currentOdometer : 0.0,
      year: year?.trim(),
      customDescription: customDescription?.trim(),
      baselineMpg: baselineMpg,
      evKwhPer100Miles: evKwhPer100Miles,
      fuelTankCapacityGallons: fuelTankCapacityGallons,
      purchaseDate: purchaseDate,
      purchasePrice: purchasePrice,
      notes: notes?.trim(),
      createdAt: now,
      updatedAt: now,
    );

    vehicles.add(newVehicle);
    if (activeVehicleId.value == null) {
      await setActiveVehicle(newVehicle.id);
    }
    await _persistVehicles();
    return newVehicle;
  }

  Future<void> updateVehicle(VehicleProfile updated) async {
    final index = vehicles.indexWhere((v) => v.id == updated.id);
    if (index != -1) {
      vehicles[index] = updated.copyWith(updatedAt: DateTime.now());
      await _persistVehicles();
    }
  }

  Future<void> toggleArchiveVehicle(String id) async {
    final index = vehicles.indexWhere((v) => v.id == id);
    if (index != -1) {
      final current = vehicles[index];
      final newArchived = !current.isArchived;
      vehicles[index] = current.copyWith(
        isArchived: newArchived,
        updatedAt: DateTime.now(),
      );

      // If active vehicle was archived, select another active vehicle
      if (activeVehicleId.value == id && newArchived) {
        final nextActive = activeVehicles.firstWhereOrNull((v) => v.id != id);
        if (nextActive != null) {
          await setActiveVehicle(nextActive.id);
        } else {
          activeVehicleId.value = null;
        }
      }
      await _persistVehicles();
    }
  }

  Future<void> deleteVehicle(String id) async {
    vehicles.removeWhere((v) => v.id == id);
    if (activeVehicleId.value == id) {
      activeVehicleId.value =
          activeVehicles.isNotEmpty ? activeVehicles.first.id : null;
    }
    if (filterVehicleId.value == id) {
      filterVehicleId.value = null;
    }
    await _persistVehicles();
  }

  Future<void> _persistVehicles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_vehiclesKey, vehiclesToJson(vehicles));
    } catch (e) {
      debugPrint('Error persisting vehicles: $e');
    }
  }

  // ==========================================
  // FUEL FILL-UP MANAGEMENT
  // ==========================================

  List<FuelFillUpModel> get filteredFillUps {
    final vId = filterVehicleId.value;
    if (vId == null) {
      // Sort most recent first for display
      return List<FuelFillUpModel>.from(fillUps)
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    }
    return fillUps.where((f) => f.vehicleId == vId).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  Future<FuelFillUpModel> recordFillUp({
    required String vehicleId,
    required DateTime dateTime,
    required double odometer,
    required double gallons,
    required double totalCost,
    required bool isFullTank,
    String? stationName,
    String? notes,
    String? receiptPath,
  }) async {
    final pricePerGal = gallons > 0 ? (totalCost / gallons) : 0.0;
    final now = DateTime.now();

    final newFillUp = FuelFillUpModel(
      id: 'fill_${now.millisecondsSinceEpoch}',
      vehicleId: vehicleId,
      dateTime: dateTime,
      odometer: odometer,
      gallons: gallons,
      totalCost: totalCost,
      pricePerGallon: pricePerGal,
      isFullTank: isFullTank,
      stationName: stationName?.trim(),
      notes: notes?.trim(),
      receiptPath: receiptPath,
    );

    // Update vehicle's current odometer if new fill-up has higher reading
    _updateVehicleOdometerIfHigher(vehicleId, odometer);

    // Add and recompute MPG intervals
    final updatedList = List<FuelFillUpModel>.from(fillUps)..add(newFillUp);
    fillUps.value = _recomputeAllFillUps(updatedList);
    await _persistFillUps();

    return newFillUp;
  }

  Future<void> updateFillUp(FuelFillUpModel updated) async {
    final index = fillUps.indexWhere((f) => f.id == updated.id);
    if (index != -1) {
      fillUps[index] = updated;
      fillUps.value = _recomputeAllFillUps(fillUps);
      _updateVehicleOdometerIfHigher(updated.vehicleId, updated.odometer);
      await _persistFillUps();
    }
  }

  Future<void> deleteFillUp(String id) async {
    fillUps.removeWhere((f) => f.id == id);
    fillUps.value = _recomputeAllFillUps(fillUps);
    await _persistFillUps();
  }

  List<FuelFillUpModel> _recomputeAllFillUps(List<FuelFillUpModel> raw) {
    // Group by vehicleId and compute true MPG sequences per vehicle
    final Map<String, List<FuelFillUpModel>> byVehicle = {};
    for (final f in raw) {
      byVehicle.putIfAbsent(f.vehicleId, () => []).add(f);
    }

    final List<FuelFillUpModel> computed = [];
    byVehicle.forEach((vId, list) {
      computed.addAll(FuelAndMileageCalculatorService.computeFillUpsWithMpg(list));
    });

    return computed;
  }

  Future<void> _persistFillUps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_fillUpsKey, fillUpsToJson(fillUps));
    } catch (e) {
      debugPrint('Error persisting fill-ups: $e');
    }
  }

  // ==========================================
  // EV CHARGING LOG MANAGEMENT
  // ==========================================

  List<EvChargingLogModel> get filteredChargingLogs {
    final vId = filterVehicleId.value;
    if (vId == null) {
      return List<EvChargingLogModel>.from(chargingLogs)
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    }
    return chargingLogs.where((l) => l.vehicleId == vId).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  Future<EvChargingLogModel> recordChargingLog({
    required String vehicleId,
    required DateTime dateTime,
    required double odometer,
    required double kwhAdded,
    required double totalCost,
    required EvChargingType chargingType,
    double? chargingFee,
    String? notes,
  }) async {
    final pricePerKwh = kwhAdded > 0 ? (totalCost / kwhAdded) : 0.0;
    final now = DateTime.now();

    final newLog = EvChargingLogModel(
      id: 'chg_${now.millisecondsSinceEpoch}',
      vehicleId: vehicleId,
      dateTime: dateTime,
      odometer: odometer,
      kwhAdded: kwhAdded,
      totalCost: totalCost,
      pricePerKwh: pricePerKwh,
      chargingType: chargingType,
      chargingFee: chargingFee,
      notes: notes?.trim(),
    );

    _updateVehicleOdometerIfHigher(vehicleId, odometer);

    final updated = List<EvChargingLogModel>.from(chargingLogs)..add(newLog);
    chargingLogs.value = _recomputeAllChargingLogs(updated);
    await _persistChargingLogs();
    return newLog;
  }

  Future<void> updateChargingLog(EvChargingLogModel updated) async {
    final index = chargingLogs.indexWhere((l) => l.id == updated.id);
    if (index != -1) {
      chargingLogs[index] = updated;
      chargingLogs.value = _recomputeAllChargingLogs(chargingLogs);
      _updateVehicleOdometerIfHigher(updated.vehicleId, updated.odometer);
      await _persistChargingLogs();
    }
  }

  Future<void> deleteChargingLog(String id) async {
    chargingLogs.removeWhere((l) => l.id == id);
    chargingLogs.value = _recomputeAllChargingLogs(chargingLogs);
    await _persistChargingLogs();
  }

  List<EvChargingLogModel> _recomputeAllChargingLogs(
      List<EvChargingLogModel> raw) {
    final Map<String, List<EvChargingLogModel>> byVehicle = {};
    for (final l in raw) {
      byVehicle.putIfAbsent(l.vehicleId, () => []).add(l);
    }

    final List<EvChargingLogModel> computed = [];
    byVehicle.forEach((vId, list) {
      computed.addAll(
          FuelAndMileageCalculatorService.computeChargingLogsWithEfficiency(list));
    });

    return computed;
  }

  Future<void> _persistChargingLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chargingLogsKey, chargingLogsToJson(chargingLogs));
    } catch (e) {
      debugPrint('Error persisting charging logs: $e');
    }
  }

  // ==========================================
  // BUSINESS MILEAGE & TAX RATES
  // ==========================================

  TaxYearRateConfig? getRateConfigForYear(int year) {
    return taxRates.firstWhereOrNull((r) => r.taxYear == year);
  }

  Future<void> setTaxRateForYear({
    required int taxYear,
    required double ratePerMile,
    String? sourceNote,
    DateTime? effectiveDate,
  }) async {
    final now = DateTime.now();
    final index = taxRates.indexWhere((r) => r.taxYear == taxYear);

    final config = TaxYearRateConfig(
      taxYear: taxYear,
      ratePerMile: ratePerMile,
      sourceNote: sourceNote?.trim(),
      effectiveDate: effectiveDate,
      createdAt: index != -1 ? taxRates[index].createdAt : now,
      updatedAt: now,
    );

    if (index != -1) {
      taxRates[index] = config;
    } else {
      taxRates.add(config);
    }

    await _persistTaxRates();
    // Recompute deductions on existing trips
    businessTrips.value = _recomputeAllTripsWithRates(businessTrips);
    await _persistBusinessTrips();
  }

  Future<void> deleteTaxRate(int taxYear) async {
    taxRates.removeWhere((r) => r.taxYear == taxYear);
    await _persistTaxRates();
    businessTrips.value = _recomputeAllTripsWithRates(businessTrips);
    await _persistBusinessTrips();
  }

  Future<void> _persistTaxRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_taxRatesKey, taxRatesToJson(taxRates));
    } catch (e) {
      debugPrint('Error persisting tax rates: $e');
    }
  }

  List<BusinessTripModel> get filteredBusinessTrips {
    final vId = filterVehicleId.value;
    final year = selectedTaxYear.value;

    return businessTrips.where((t) {
      final matchesYear = t.dateTime.year == year;
      final matchesVehicle = vId == null || t.vehicleId == vId;
      return matchesYear && matchesVehicle;
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  Future<BusinessTripModel> recordBusinessTrip({
    required String vehicleId,
    required DateTime dateTime,
    required double startOdometer,
    required double endOdometer,
    required BusinessTripPurpose purpose,
    MileageCategory category = MileageCategory.business,
    String? clientOrBusinessName,
    String? startLocation,
    String? destination,
    String? notes,
    double businessUsePercentage = 100.0,
  }) async {
    final now = DateTime.now();
    final rateConfig = getRateConfigForYear(dateTime.year);

    final newTrip = FuelAndMileageCalculatorService.calculateBusinessTrip(
      trip: BusinessTripModel(
        id: 'trip_${now.millisecondsSinceEpoch}',
        vehicleId: vehicleId,
        dateTime: dateTime,
        startOdometer: startOdometer,
        endOdometer: endOdometer,
        businessMiles: endOdometer >= startOdometer ? (endOdometer - startOdometer) : 0.0,
        purpose: purpose,
        category: category,
        clientOrBusinessName: clientOrBusinessName?.trim(),
        startLocation: startLocation?.trim(),
        destination: destination?.trim(),
        notes: notes?.trim(),
        businessUsePercentage: businessUsePercentage,
        createdAt: now,
        updatedAt: now,
      ),
      taxRatePerMile: rateConfig?.ratePerMile,
    );

    _updateVehicleOdometerIfHigher(vehicleId, endOdometer);

    businessTrips.add(newTrip);
    await _persistBusinessTrips();
    return newTrip;
  }

  Future<void> updateBusinessTrip(BusinessTripModel updated) async {
    final index = businessTrips.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      final rateConfig = getRateConfigForYear(updated.dateTime.year);
      businessTrips[index] = FuelAndMileageCalculatorService.calculateBusinessTrip(
        trip: updated.copyWith(updatedAt: DateTime.now()),
        taxRatePerMile: rateConfig?.ratePerMile,
      );
      _updateVehicleOdometerIfHigher(updated.vehicleId, updated.endOdometer);
      await _persistBusinessTrips();
    }
  }

  Future<void> deleteBusinessTrip(String id) async {
    businessTrips.removeWhere((t) => t.id == id);
    await _persistBusinessTrips();
  }

  List<BusinessTripModel> _recomputeAllTripsWithRates(
      List<BusinessTripModel> raw) {
    return raw.map((t) {
      final rate = getRateConfigForYear(t.dateTime.year);
      return FuelAndMileageCalculatorService.calculateBusinessTrip(
        trip: t,
        taxRatePerMile: rate?.ratePerMile,
      );
    }).toList();
  }

  Future<void> _persistBusinessTrips() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_businessTripsKey, businessTripsToJson(businessTrips));
    } catch (e) {
      debugPrint('Error persisting business trips: $e');
    }
  }

  void _updateVehicleOdometerIfHigher(String vehicleId, double newOdometer) {
    final index = vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      final v = vehicles[index];
      if (newOdometer > v.currentOdometer) {
        vehicles[index] = v.copyWith(
          currentOdometer: newOdometer,
          updatedAt: DateTime.now(),
        );
        _persistVehicles();
      }
    }
  }

  // ==========================================
  // EXPORTS INTEGRATION
  // ==========================================

  Future<void> exportBusinessMileageCsv() async {
    final year = selectedTaxYear.value;
    final tripsToExport = filteredBusinessTrips;
    final rateConfig = getRateConfigForYear(year);

    final csv = FuelMileageExportService.generateBusinessMileageCsv(
      trips: tripsToExport,
      vehicleMap: vehicleMap,
      taxYear: year,
      rateConfig: rateConfig,
    );

    await FuelMileageExportService.shareCsvFile(
      csvContent: csv,
      filename: 'business_mileage_${year}_report.csv',
    );
  }

  Future<void> exportBusinessMileagePdf() async {
    final year = selectedTaxYear.value;
    final tripsToExport = filteredBusinessTrips;
    final rateConfig = getRateConfigForYear(year);

    final pdf = await FuelMileageExportService.generateBusinessMileagePdf(
      trips: tripsToExport,
      vehicleMap: vehicleMap,
      taxYear: year,
      rateConfig: rateConfig,
      vehicleId: filterVehicleId.value,
    );

    await FuelMileageExportService.sharePdfDocument(
      pdf: pdf,
      filename: 'business_mileage_${year}_tax_report.pdf',
    );
  }

  Future<void> exportFuelFillUpCsv() async {
    final list = filteredFillUps;
    final csv = FuelMileageExportService.generateFuelFillUpCsv(
      fillUps: list,
      vehicleMap: vehicleMap,
    );

    await FuelMileageExportService.shareCsvFile(
      csvContent: csv,
      filename: 'fuel_fillup_history.csv',
    );
  }

  Future<void> exportFuelFillUpPdf() async {
    final list = filteredFillUps;
    final pdf = await FuelMileageExportService.generateFuelFillUpPdf(
      fillUps: list,
      vehicleMap: vehicleMap,
      vehicleId: filterVehicleId.value,
    );

    await FuelMileageExportService.sharePdfDocument(
      pdf: pdf,
      filename: 'fuel_economy_fillup_report.pdf',
    );
  }

  Future<void> exportEvChargingCsv() async {
    final list = filteredChargingLogs;
    final csv = FuelMileageExportService.generateEvChargingCsv(
      logs: list,
      vehicleMap: vehicleMap,
    );

    await FuelMileageExportService.shareCsvFile(
      csvContent: csv,
      filename: 'ev_charging_sessions.csv',
    );
  }
}
