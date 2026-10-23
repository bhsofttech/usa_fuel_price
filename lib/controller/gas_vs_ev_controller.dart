import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/model/gas_vs_ev_models.dart';
import 'package:usa_gas_price/services/gas_vs_ev_calculator_service.dart';

/// Manages controllers and reactive state for a single vehicle comparison slot
class SlotControllers {
  final String id;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController efficiencyController = TextEditingController();

  // Plug-in Hybrid (PHEV) secondary inputs:
  final TextEditingController secondaryPriceController = TextEditingController();
  final TextEditingController secondaryEfficiencyController = TextEditingController();
  final TextEditingController electricShareController = TextEditingController();
  final TextEditingController gasShareController = TextEditingController();

  // Custom fuel inputs:
  final TextEditingController customFuelUnitController = TextEditingController();
  final TextEditingController customEfficiencyUnitController = TextEditingController();

  // Advanced optional inputs:
  final TextEditingController purchasePriceController = TextEditingController();
  final TextEditingController downPaymentController = TextEditingController();
  final TextEditingController loanAprController = TextEditingController();
  final TextEditingController loanTermController = TextEditingController();
  final TextEditingController annualMaintenanceController = TextEditingController();
  final TextEditingController annualInsuranceController = TextEditingController();
  final TextEditingController annualRegistrationController = TextEditingController();
  final TextEditingController otherAnnualCostsController = TextEditingController();
  final TextEditingController chargingEquipmentCostController = TextEditingController();
  final TextEditingController chargingLossPercentController = TextEditingController();
  final TextEditingController resaleValueController = TextEditingController();
  final TextEditingController verifiedEmissionsController = TextEditingController();

  final Rxn<FuelTypeCategory> fuelType = Rxn<FuelTypeCategory>();
  final RxBool showAdvanced = false.obs;
  final RxBool isCustomConsumptionInverted = false.obs;

  SlotControllers({required this.id, FuelTypeCategory? initialFuelType}) {
    if (initialFuelType != null) {
      fuelType.value = initialFuelType;
    }
  }

  List<TextEditingController> get allControllers => [
        nameController,
        priceController,
        efficiencyController,
        secondaryPriceController,
        secondaryEfficiencyController,
        electricShareController,
        gasShareController,
        customFuelUnitController,
        customEfficiencyUnitController,
        purchasePriceController,
        downPaymentController,
        loanAprController,
        loanTermController,
        annualMaintenanceController,
        annualInsuranceController,
        annualRegistrationController,
        otherAnnualCostsController,
        chargingEquipmentCostController,
        chargingLossPercentController,
        resaleValueController,
        verifiedEmissionsController,
      ];

  void dispose() {
    for (final c in allControllers) {
      c.dispose();
    }
  }

  void clear() {
    for (final c in allControllers) {
      c.clear();
    }
    fuelType.value = null;
    showAdvanced.value = false;
    isCustomConsumptionInverted.value = false;
  }

  VehicleComparisonEntry toEntry() {
    return VehicleComparisonEntry(
      id: id,
      name: nameController.text.trim(),
      fuelType: fuelType.value,
      pricePerUnit: double.tryParse(priceController.text.trim()),
      efficiency: double.tryParse(efficiencyController.text.trim()),
      secondaryPricePerUnit: double.tryParse(secondaryPriceController.text.trim()),
      secondaryEfficiency: double.tryParse(secondaryEfficiencyController.text.trim()),
      electricDrivingSharePercent: double.tryParse(electricShareController.text.trim()),
      gasDrivingSharePercent: double.tryParse(gasShareController.text.trim()),
      customFuelUnit: customFuelUnitController.text.trim(),
      customEfficiencyUnit: customEfficiencyUnitController.text.trim(),
      isCustomConsumptionInverted: isCustomConsumptionInverted.value,
      purchasePrice: double.tryParse(purchasePriceController.text.trim()),
      downPayment: double.tryParse(downPaymentController.text.trim()),
      loanAprPercent: double.tryParse(loanAprController.text.trim()),
      loanTermMonths: int.tryParse(loanTermController.text.trim()),
      annualMaintenance: double.tryParse(annualMaintenanceController.text.trim()),
      annualInsurance: double.tryParse(annualInsuranceController.text.trim()),
      annualRegistration: double.tryParse(annualRegistrationController.text.trim()),
      otherAnnualCosts: double.tryParse(otherAnnualCostsController.text.trim()),
      chargingEquipmentCost: double.tryParse(chargingEquipmentCostController.text.trim()),
      chargingLossPercent: double.tryParse(chargingLossPercentController.text.trim()),
      estimatedResaleValue: double.tryParse(resaleValueController.text.trim()),
      verifiedEmissionsFactor: double.tryParse(verifiedEmissionsController.text.trim()),
    );
  }

  void populateFromEntry(VehicleComparisonEntry entry) {
    fuelType.value = entry.fuelType;
    nameController.text = entry.name;
    priceController.text = entry.pricePerUnit?.toString() ?? '';
    efficiencyController.text = entry.efficiency?.toString() ?? '';
    secondaryPriceController.text = entry.secondaryPricePerUnit?.toString() ?? '';
    secondaryEfficiencyController.text = entry.secondaryEfficiency?.toString() ?? '';
    electricShareController.text = entry.electricDrivingSharePercent?.toString() ?? '';
    gasShareController.text = entry.gasDrivingSharePercent?.toString() ?? '';
    customFuelUnitController.text = entry.customFuelUnit ?? '';
    customEfficiencyUnitController.text = entry.customEfficiencyUnit ?? '';
    isCustomConsumptionInverted.value = entry.isCustomConsumptionInverted;
    purchasePriceController.text = entry.purchasePrice?.toString() ?? '';
    downPaymentController.text = entry.downPayment?.toString() ?? '';
    loanAprController.text = entry.loanAprPercent?.toString() ?? '';
    loanTermController.text = entry.loanTermMonths?.toString() ?? '';
    annualMaintenanceController.text = entry.annualMaintenance?.toString() ?? '';
    annualInsuranceController.text = entry.annualInsurance?.toString() ?? '';
    annualRegistrationController.text = entry.annualRegistration?.toString() ?? '';
    otherAnnualCostsController.text = entry.otherAnnualCosts?.toString() ?? '';
    chargingEquipmentCostController.text = entry.chargingEquipmentCost?.toString() ?? '';
    chargingLossPercentController.text = entry.chargingLossPercent?.toString() ?? '';
    resaleValueController.text = entry.estimatedResaleValue?.toString() ?? '';
    verifiedEmissionsController.text = entry.verifiedEmissionsFactor?.toString() ?? '';
    showAdvanced.value = entry.hasAdvancedExpenses || entry.hasTcoData;
  }
}

/// GetX Controller for the USA Multi-Fuel Vehicle Ownership Cost Calculator.
/// Strictly follows ZERO dummy data, ZERO prefilled values, and deterministic calculations.
class GasVsEvController extends GetxController {
  static const String _prefsKey = 'user_saved_gas_vs_ev_comparisons';
  static const String _multiFuelPrefsKey = 'user_saved_multi_fuel_comparisons';

  // --- Observables & Modes ---
  final Rx<ComparisonMode> comparisonMode = ComparisonMode.annual.obs;
  final Rx<ChargingMixMode> chargingMixMode = ChargingMixMode.blended.obs;
  final RxBool isRoundTrip = false.obs;
  final RxInt tripCount = 1.obs;

  // UI Section Expanders
  final RxBool showOperatingCosts = false.obs;
  final RxBool showTcoInputs = false.obs;
  final RxBool showEnvironmentalInputs = false.obs;
  final RxBool includeChargingLoss = false.obs;

  // Active saved comparison tracking
  final RxnString currentSavedId = RxnString();
  final RxString currentSavedName = ''.obs;

  // Sensitivity Analysis / What-If Scenarios (Delta adjustments)
  final RxDouble gasPriceDelta = 0.0.obs; // +/- $/gal
  final RxDouble electricityPriceDelta = 0.0.obs; // +/- $/kWh
  final RxDouble annualMilesDelta = 0.0.obs; // +/- miles

  // Calculation Results
  final Rx<ComparisonCalculationResult> calculationResult =
      ComparisonCalculationResult.incomplete(
    missingFields: const [],
    mode: ComparisonMode.annual,
  ).obs;

  final Rx<MultiFuelComparisonSummary> multiFuelSummary =
      const MultiFuelComparisonSummary.empty().obs;

  // Multi-fuel comparison slots (dynamic, starts with 2 empty slots)
  final RxList<SlotControllers> comparisonSlots = <SlotControllers>[].obs;

  // Saved comparisons lists
  final RxList<SavedComparisonModel> savedComparisons = <SavedComparisonModel>[].obs;
  final RxList<SavedMultiFuelComparisonModel> savedMultiFuelComparisons =
      <SavedMultiFuelComparisonModel>[].obs;
  final RxBool isLoadingSaved = false.obs;

  // Guard flag to prevent redundant calculations during bulk updates
  bool _isUpdatingProgrammatically = false;

  // --- Text Controllers (Strictly initialized with empty strings - NO dummy data) ---
  // Distance / Scope
  final TextEditingController annualMilesController = TextEditingController();
  final TextEditingController ownershipYearsController = TextEditingController();
  final TextEditingController tripMilesController = TextEditingController();
  final TextEditingController additionalMilesController = TextEditingController();

  // Legacy Gasoline Vehicle Controllers (maintained for backward-compatibility & testing)
  final TextEditingController gasNameController = TextEditingController();
  final TextEditingController gasYearController = TextEditingController();
  final TextEditingController gasMpgController = TextEditingController();
  final TextEditingController gasPriceController = TextEditingController();
  final TextEditingController gasAnnualMaintenanceController = TextEditingController();
  final TextEditingController gasAnnualInsuranceController = TextEditingController();
  final TextEditingController gasAnnualRegistrationController = TextEditingController();
  final TextEditingController gasAnnualInspectionController = TextEditingController();
  final TextEditingController gasOtherAnnualCostsController = TextEditingController();
  final TextEditingController gasPurchasePriceController = TextEditingController();
  final TextEditingController gasDownPaymentController = TextEditingController();
  final TextEditingController gasLoanAprController = TextEditingController();
  final TextEditingController gasLoanTermController = TextEditingController();
  final TextEditingController gasResaleValueController = TextEditingController();

  // Legacy Electric Vehicle Controllers
  final TextEditingController evNameController = TextEditingController();
  final TextEditingController evYearController = TextEditingController();
  final TextEditingController evKwhPer100Controller = TextEditingController();
  final TextEditingController evChargingLossPercentController = TextEditingController();
  final TextEditingController evBlendedRateController = TextEditingController();
  final TextEditingController evHomePercentController = TextEditingController();
  final TextEditingController evHomeRateController = TextEditingController();
  final TextEditingController evPublicAcPercentController = TextEditingController();
  final TextEditingController evPublicAcRateController = TextEditingController();
  final TextEditingController evDcFastPercentController = TextEditingController();
  final TextEditingController evDcFastRateController = TextEditingController();
  final TextEditingController evChargerEquipCostController = TextEditingController();
  final TextEditingController evChargerInstallCostController = TextEditingController();
  final TextEditingController evAnnualMaintenanceController = TextEditingController();
  final TextEditingController evAnnualInsuranceController = TextEditingController();
  final TextEditingController evAnnualRegistrationController = TextEditingController();
  final TextEditingController evAnnualInspectionController = TextEditingController();
  final TextEditingController evOtherAnnualCostsController = TextEditingController();
  final TextEditingController evPurchasePriceController = TextEditingController();
  final TextEditingController evDownPaymentController = TextEditingController();
  final TextEditingController evLoanAprController = TextEditingController();
  final TextEditingController evLoanTermController = TextEditingController();
  final TextEditingController evIncentivesController = TextEditingController();
  final TextEditingController evResaleValueController = TextEditingController();

  // Environmental Factor
  final TextEditingController gridEmissionsController = TextEditingController();

  late final List<TextEditingController> _allLegacyControllers;

  @override
  void onInit() {
    super.onInit();
    _allLegacyControllers = [
      annualMilesController,
      ownershipYearsController,
      tripMilesController,
      additionalMilesController,
      gasNameController,
      gasYearController,
      gasMpgController,
      gasPriceController,
      gasAnnualMaintenanceController,
      gasAnnualInsuranceController,
      gasAnnualRegistrationController,
      gasAnnualInspectionController,
      gasOtherAnnualCostsController,
      gasPurchasePriceController,
      gasDownPaymentController,
      gasLoanAprController,
      gasLoanTermController,
      gasResaleValueController,
      evNameController,
      evYearController,
      evKwhPer100Controller,
      evChargingLossPercentController,
      evBlendedRateController,
      evHomePercentController,
      evHomeRateController,
      evPublicAcPercentController,
      evPublicAcRateController,
      evDcFastPercentController,
      evDcFastRateController,
      evChargerEquipCostController,
      evChargerInstallCostController,
      evAnnualMaintenanceController,
      evAnnualInsuranceController,
      evAnnualRegistrationController,
      evAnnualInspectionController,
      evOtherAnnualCostsController,
      evPurchasePriceController,
      evDownPaymentController,
      evLoanAprController,
      evLoanTermController,
      evIncentivesController,
      evResaleValueController,
      gridEmissionsController,
    ];

    for (final controller in _allLegacyControllers) {
      controller.addListener(_onFieldChanged);
    }

    // Initialize with 2 empty comparison slots (zero dummy data, zero prefilled fuel types)
    final slot1 = SlotControllers(id: 'slot_1');
    final slot2 = SlotControllers(id: 'slot_2');
    _attachSlotListeners(slot1);
    _attachSlotListeners(slot2);
    comparisonSlots.addAll([slot1, slot2]);

    loadSavedComparisons();
    loadSavedMultiFuelComparisons();
    recalculate();
  }

  @override
  void onClose() {
    for (final controller in _allLegacyControllers) {
      controller.removeListener(_onFieldChanged);
      controller.dispose();
    }
    for (final slot in comparisonSlots) {
      _detachSlotListeners(slot);
      slot.dispose();
    }
    super.onClose();
  }

  void _attachSlotListeners(SlotControllers slot) {
    for (final controller in slot.allControllers) {
      controller.addListener(_onFieldChanged);
    }
    slot.fuelType.listen((_) => _onFieldChanged());
    slot.isCustomConsumptionInverted.listen((_) => _onFieldChanged());
  }

  void _detachSlotListeners(SlotControllers slot) {
    for (final controller in slot.allControllers) {
      controller.removeListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (!_isUpdatingProgrammatically) {
      _syncControllers();
      recalculate();
    }
  }

  void _syncControllers() {
    _isUpdatingProgrammatically = true;
    try {
      // Sync Slot 1 with Gas controllers when Slot 1 is Gasoline
      if (gasMpgController.text.isNotEmpty && comparisonSlots.isNotEmpty) {
        final slot1 = comparisonSlots[0];
        if (slot1.fuelType.value == null) {
          slot1.fuelType.value = FuelTypeCategory.gasoline;
        }
        if (slot1.fuelType.value == FuelTypeCategory.gasoline) {
          if (slot1.efficiencyController.text != gasMpgController.text) {
            slot1.efficiencyController.text = gasMpgController.text;
          }
          if (slot1.priceController.text != gasPriceController.text) {
            slot1.priceController.text = gasPriceController.text;
          }
          if (slot1.nameController.text != gasNameController.text) {
            slot1.nameController.text = gasNameController.text;
          }
        }
      } else if (comparisonSlots.isNotEmpty &&
          comparisonSlots[0].fuelType.value == FuelTypeCategory.gasoline) {
        final slot1 = comparisonSlots[0];
        if (gasMpgController.text != slot1.efficiencyController.text) {
          gasMpgController.text = slot1.efficiencyController.text;
        }
        if (gasPriceController.text != slot1.priceController.text) {
          gasPriceController.text = slot1.priceController.text;
        }
        if (gasNameController.text != slot1.nameController.text) {
          gasNameController.text = slot1.nameController.text;
        }
      }

      // Sync Slot 2 with EV controllers when Slot 2 is Electric
      if (evKwhPer100Controller.text.isNotEmpty && comparisonSlots.length > 1) {
        final slot2 = comparisonSlots[1];
        if (slot2.fuelType.value == null) {
          slot2.fuelType.value = FuelTypeCategory.electric;
        }
        if (slot2.fuelType.value == FuelTypeCategory.electric) {
          if (slot2.efficiencyController.text != evKwhPer100Controller.text) {
            slot2.efficiencyController.text = evKwhPer100Controller.text;
          }
          if (slot2.priceController.text != evBlendedRateController.text) {
            slot2.priceController.text = evBlendedRateController.text;
          }
          if (slot2.nameController.text != evNameController.text) {
            slot2.nameController.text = evNameController.text;
          }
        }
      } else if (comparisonSlots.length > 1 &&
          comparisonSlots[1].fuelType.value == FuelTypeCategory.electric) {
        final slot2 = comparisonSlots[1];
        if (evKwhPer100Controller.text != slot2.efficiencyController.text) {
          evKwhPer100Controller.text = slot2.efficiencyController.text;
        }
        if (evBlendedRateController.text != slot2.priceController.text) {
          evBlendedRateController.text = slot2.priceController.text;
        }
        if (evNameController.text != slot2.nameController.text) {
          evNameController.text = slot2.nameController.text;
        }
      }
    } finally {
      _isUpdatingProgrammatically = false;
    }
  }

  // --- Slot Management Methods ---
  void addComparisonSlot({FuelTypeCategory? fuelType, String name = ''}) {
    final newId = 'slot_${DateTime.now().millisecondsSinceEpoch}_${comparisonSlots.length + 1}';
    final slot = SlotControllers(id: newId, initialFuelType: fuelType);
    if (name.isNotEmpty) {
      slot.nameController.text = name;
    }
    _attachSlotListeners(slot);
    comparisonSlots.add(slot);
    recalculate();
  }

  void removeComparisonSlot(String id) {
    if (comparisonSlots.length <= 2) return; // Keep minimum 2 slots
    final index = comparisonSlots.indexWhere((s) => s.id == id);
    if (index != -1) {
      final slot = comparisonSlots.removeAt(index);
      _detachSlotListeners(slot);
      slot.dispose();
      recalculate();
    }
  }

  void setSlotFuelType(String slotId, FuelTypeCategory type) {
    final slot = comparisonSlots.firstWhereOrNull((s) => s.id == slotId);
    if (slot != null) {
      slot.fuelType.value = type;
      recalculate();
    }
  }

  // --- Mode Switches ---
  void setComparisonMode(ComparisonMode mode) {
    if (comparisonMode.value != mode) {
      comparisonMode.value = mode;
      recalculate();
    }
  }

  void setChargingMixMode(ChargingMixMode mode) {
    if (chargingMixMode.value != mode) {
      chargingMixMode.value = mode;
      recalculate();
    }
  }

  void toggleRoundTrip(bool value) {
    isRoundTrip.value = value;
    recalculate();
  }

  void setTripCount(int count) {
    tripCount.value = count > 0 ? count : 1;
    recalculate();
  }

  // --- Sensitivity Sliders ---
  void updateGasPriceDelta(double delta) {
    gasPriceDelta.value = delta;
    recalculate();
  }

  void updateElectricityPriceDelta(double delta) {
    electricityPriceDelta.value = delta;
    recalculate();
  }

  void updateAnnualMilesDelta(double delta) {
    annualMilesDelta.value = delta;
    recalculate();
  }

  void resetSensitivity() {
    gasPriceDelta.value = 0.0;
    electricityPriceDelta.value = 0.0;
    annualMilesDelta.value = 0.0;
    recalculate();
  }

  bool get hasActiveSensitivityDeltas =>
      gasPriceDelta.value != 0.0 ||
      electricityPriceDelta.value != 0.0 ||
      annualMilesDelta.value != 0.0;

  // --- Main Calculation Engine Invocation ---
  void recalculate() {
    final distanceInput = _buildDistanceInput();

    // 1. Calculate Multi-Fuel Comparison
    final entries = comparisonSlots.map((s) => s.toEntry()).toList();
    multiFuelSummary.value = GasVsEvCalculatorService.calculateMultiFuel(
      distance: distanceInput,
      entries: entries,
      ownershipYears: distanceInput.ownershipYears ?? 5,
    );

    // 2. Calculate Legacy Comparison (for test compatibility & dual legacy widgets)
    final gasInput = _buildGasVehicleInput();
    final evInput = _buildEvVehicleInput();
    final envInput = _buildEnvironmentalInput();

    calculationResult.value = GasVsEvCalculatorService.calculate(
      distance: distanceInput,
      gas: gasInput,
      ev: evInput,
      environmental: envInput,
    );
  }

  DistanceInput _buildDistanceInput() {
    final rawAnnual = double.tryParse(annualMilesController.text.trim());
    final effectiveAnnual = rawAnnual != null
        ? (rawAnnual + annualMilesDelta.value > 0
            ? rawAnnual + annualMilesDelta.value
            : 0.0)
        : null;

    final years = int.tryParse(ownershipYearsController.text.trim());
    final tripMiles = double.tryParse(tripMilesController.text.trim());
    final additionalMiles = double.tryParse(additionalMilesController.text.trim());

    return DistanceInput(
      mode: comparisonMode.value,
      annualMiles: effectiveAnnual,
      ownershipYears: years,
      tripMiles: tripMiles,
      isRoundTrip: isRoundTrip.value,
      tripCount: tripCount.value,
      additionalMiles: additionalMiles,
    );
  }

  GasVehicleInput _buildGasVehicleInput() {
    final rawGasPrice = double.tryParse(gasPriceController.text.trim());
    final effectiveGasPrice = rawGasPrice != null
        ? (rawGasPrice + gasPriceDelta.value > 0.01
            ? rawGasPrice + gasPriceDelta.value
            : 0.01)
        : null;

    return GasVehicleInput(
      name: gasNameController.text.trim(),
      modelYear: gasYearController.text.trim(),
      mpg: double.tryParse(gasMpgController.text.trim()),
      gasPricePerGal: effectiveGasPrice,
      annualMaintenance: double.tryParse(gasAnnualMaintenanceController.text.trim()),
      annualInsurance: double.tryParse(gasAnnualInsuranceController.text.trim()),
      annualRegistration: double.tryParse(gasAnnualRegistrationController.text.trim()),
      annualInspection: double.tryParse(gasAnnualInspectionController.text.trim()),
      otherAnnualCosts: double.tryParse(gasOtherAnnualCostsController.text.trim()),
      purchasePrice: double.tryParse(gasPurchasePriceController.text.trim()),
      downPayment: double.tryParse(gasDownPaymentController.text.trim()),
      loanAprPercent: double.tryParse(gasLoanAprController.text.trim()),
      loanTermMonths: int.tryParse(gasLoanTermController.text.trim()),
      estimatedResaleValue: double.tryParse(gasResaleValueController.text.trim()),
    );
  }

  EvVehicleInput _buildEvVehicleInput() {
    final rawBlended = double.tryParse(evBlendedRateController.text.trim());
    final effectiveBlended = rawBlended != null
        ? (rawBlended + electricityPriceDelta.value > 0.005
            ? rawBlended + electricityPriceDelta.value
            : 0.005)
        : null;

    // Detailed rates with sensitivity delta
    double? adjustRate(String text) {
      final val = double.tryParse(text.trim());
      if (val == null) return null;
      final adj = val + electricityPriceDelta.value;
      return adj > 0.005 ? adj : 0.005;
    }

    final lossPct = includeChargingLoss.value
        ? double.tryParse(evChargingLossPercentController.text.trim())
        : null;

    return EvVehicleInput(
      name: evNameController.text.trim(),
      modelYear: evYearController.text.trim(),
      kwhPer100Miles: double.tryParse(evKwhPer100Controller.text.trim()),
      chargingLossPercent: lossPct,
      chargingMixMode: chargingMixMode.value,
      blendedKwhRate: effectiveBlended,
      homeChargingPercent: double.tryParse(evHomePercentController.text.trim()),
      homeKwhRate: adjustRate(evHomeRateController.text),
      publicAcChargingPercent: double.tryParse(evPublicAcPercentController.text.trim()),
      publicAcKwhRate: adjustRate(evPublicAcRateController.text),
      dcFastChargingPercent: double.tryParse(evDcFastPercentController.text.trim()),
      dcFastKwhRate: adjustRate(evDcFastRateController.text),
      homeChargerEquipmentCost: double.tryParse(evChargerEquipCostController.text.trim()),
      homeChargerInstallationCost: double.tryParse(evChargerInstallCostController.text.trim()),
      annualMaintenance: double.tryParse(evAnnualMaintenanceController.text.trim()),
      annualInsurance: double.tryParse(evAnnualInsuranceController.text.trim()),
      annualRegistration: double.tryParse(evAnnualRegistrationController.text.trim()),
      annualInspection: double.tryParse(evAnnualInspectionController.text.trim()),
      otherAnnualCosts: double.tryParse(evOtherAnnualCostsController.text.trim()),
      purchasePrice: double.tryParse(evPurchasePriceController.text.trim()),
      downPayment: double.tryParse(evDownPaymentController.text.trim()),
      loanAprPercent: double.tryParse(evLoanAprController.text.trim()),
      loanTermMonths: int.tryParse(evLoanTermController.text.trim()),
      incentivesRebates: double.tryParse(evIncentivesController.text.trim()),
      estimatedResaleValue: double.tryParse(evResaleValueController.text.trim()),
    );
  }

  EnvironmentalInput _buildEnvironmentalInput() {
    return EnvironmentalInput(
      gridEmissionsFactorLbsPerKwh:
          double.tryParse(gridEmissionsController.text.trim()),
    );
  }

  // --- Reset All Inputs ---
  void clearAllInputs() {
    _isUpdatingProgrammatically = true;
    for (final controller in _allLegacyControllers) {
      controller.clear();
    }
    isRoundTrip.value = false;
    tripCount.value = 1;
    showOperatingCosts.value = false;
    showTcoInputs.value = false;
    showEnvironmentalInputs.value = false;
    includeChargingLoss.value = false;
    gasPriceDelta.value = 0.0;
    electricityPriceDelta.value = 0.0;
    annualMilesDelta.value = 0.0;
    currentSavedId.value = null;
    currentSavedName.value = '';

    // Clear slot controllers and reset down to 2 slots
    while (comparisonSlots.length > 2) {
      final slot = comparisonSlots.removeLast();
      _detachSlotListeners(slot);
      slot.dispose();
    }
    for (final slot in comparisonSlots) {
      slot.clear();
    }

    _isUpdatingProgrammatically = false;
    recalculate();
  }

  // --- Multi-Fuel Saved Comparisons Persistence ---
  Future<void> loadSavedMultiFuelComparisons() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_multiFuelPrefsKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        savedMultiFuelComparisons.value = decoded
            .map((item) => SavedMultiFuelComparisonModel.fromJson(item as Map<String, dynamic>))
            .toList();
        savedMultiFuelComparisons.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      } else if (savedMultiFuelComparisons.isEmpty) {
        savedMultiFuelComparisons.clear();
      }
    } catch (e) {
      debugPrint('Error loading multi fuel comparisons: $e');
    }
  }

  Future<void> _persistSavedMultiFuelComparisons() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(savedMultiFuelComparisons.map((c) => c.toJson()).toList());
      await prefs.setString(_multiFuelPrefsKey, encoded);
    } catch (e) {
      debugPrint('Error persisting multi fuel comparisons: $e');
    }
  }

  Future<bool> saveCurrentMultiFuelComparison({
    required String name,
  }) async {
    if (name.trim().isEmpty) return false;

    final now = DateTime.now();
    final id = currentSavedId.value ?? now.millisecondsSinceEpoch.toString();

    final existingIndex = savedMultiFuelComparisons.indexWhere((c) => c.id == id);
    final createdAt = existingIndex != -1
        ? savedMultiFuelComparisons[existingIndex].createdAt
        : now;

    final rawDistance = _buildDistanceInput();
    final entries = comparisonSlots.map((s) => s.toEntry()).toList();

    final saved = SavedMultiFuelComparisonModel(
      id: id,
      name: name.trim(),
      createdAt: createdAt,
      updatedAt: now,
      distance: rawDistance,
      entries: entries,
    );

    if (existingIndex != -1) {
      savedMultiFuelComparisons[existingIndex] = saved;
    } else {
      savedMultiFuelComparisons.insert(0, saved);
    }

    currentSavedId.value = id;
    currentSavedName.value = name.trim();
    await _persistSavedMultiFuelComparisons();
    return true;
  }

  void loadMultiFuelComparison(SavedMultiFuelComparisonModel saved) {
    _isUpdatingProgrammatically = true;
    currentSavedId.value = saved.id;
    currentSavedName.value = saved.name;

    comparisonMode.value = saved.distance.mode;
    annualMilesController.text = saved.distance.annualMiles?.toString() ?? '';
    ownershipYearsController.text = saved.distance.ownershipYears?.toString() ?? '';
    tripMilesController.text = saved.distance.tripMiles?.toString() ?? '';
    isRoundTrip.value = saved.distance.isRoundTrip;
    tripCount.value = saved.distance.tripCount;
    additionalMilesController.text = saved.distance.additionalMiles?.toString() ?? '';

    // Clear existing slots
    for (final slot in comparisonSlots) {
      _detachSlotListeners(slot);
      slot.dispose();
    }
    comparisonSlots.clear();

    // Recreate slots from saved entries
    for (int i = 0; i < saved.entries.length; i++) {
      final entry = saved.entries[i];
      final slot = SlotControllers(id: entry.id);
      slot.populateFromEntry(entry);
      _attachSlotListeners(slot);
      comparisonSlots.add(slot);
    }

    // Ensure at least 2 slots
    while (comparisonSlots.length < 2) {
      final slot = SlotControllers(id: 'slot_${comparisonSlots.length + 1}');
      _attachSlotListeners(slot);
      comparisonSlots.add(slot);
    }

    _isUpdatingProgrammatically = false;
    recalculate();
  }

  Future<void> duplicateMultiFuelComparison(SavedMultiFuelComparisonModel saved) async {
    final now = DateTime.now();
    final newId = now.millisecondsSinceEpoch.toString();
    final duplicated = SavedMultiFuelComparisonModel(
      id: newId,
      name: '${saved.name} (Copy)',
      createdAt: now,
      updatedAt: now,
      distance: saved.distance,
      entries: saved.entries,
    );
    savedMultiFuelComparisons.insert(0, duplicated);
    await _persistSavedMultiFuelComparisons();
  }

  Future<void> deleteMultiFuelComparison(String id) async {
    savedMultiFuelComparisons.removeWhere((c) => c.id == id);
    if (currentSavedId.value == id) {
      currentSavedId.value = null;
      currentSavedName.value = '';
    }
    await _persistSavedMultiFuelComparisons();
  }

  Future<String> exportMultiFuelReportToClipboard() async {
    final report = GasVsEvCalculatorService.generateMultiFuelClipboardSummary(
      distance: _buildDistanceInput(),
      summary: multiFuelSummary.value,
      entries: comparisonSlots.map((s) => s.toEntry()).toList(),
    );
    await Clipboard.setData(ClipboardData(text: report));
    return report;
  }

  // --- Saved Comparisons Persistence (Legacy SharedPreferences) ---
  Future<void> loadSavedComparisons() async {
    try {
      isLoadingSaved.value = true;
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_prefsKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        savedComparisons.value = decoded
            .map((item) => SavedComparisonModel.fromJson(item as Map<String, dynamic>))
            .toList();
        savedComparisons.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      } else {
        savedComparisons.clear();
      }
    } catch (e) {
      debugPrint('Error loading saved comparisons: $e');
    } finally {
      isLoadingSaved.value = false;
    }
  }

  Future<void> _persistSavedComparisons() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(savedComparisons.map((c) => c.toJson()).toList());
      await prefs.setString(_prefsKey, encoded);
    } catch (e) {
      debugPrint('Error persisting saved comparisons: $e');
    }
  }

  Future<bool> saveCurrentComparison({
    required String name,
  }) async {
    if (name.trim().isEmpty) return false;

    final now = DateTime.now();
    final id = currentSavedId.value ?? now.millisecondsSinceEpoch.toString();

    final existingIndex = savedComparisons.indexWhere((c) => c.id == id);
    final createdAt = existingIndex != -1
        ? savedComparisons[existingIndex].createdAt
        : now;

    final rawDistance = DistanceInput(
      mode: comparisonMode.value,
      annualMiles: double.tryParse(annualMilesController.text.trim()),
      ownershipYears: int.tryParse(ownershipYearsController.text.trim()) ?? 5,
      tripMiles: double.tryParse(tripMilesController.text.trim()),
      isRoundTrip: isRoundTrip.value,
      tripCount: tripCount.value,
      additionalMiles: double.tryParse(additionalMilesController.text.trim()),
    );

    final rawGas = GasVehicleInput(
      name: gasNameController.text.trim(),
      modelYear: gasYearController.text.trim(),
      mpg: double.tryParse(gasMpgController.text.trim()),
      gasPricePerGal: double.tryParse(gasPriceController.text.trim()),
      annualMaintenance: double.tryParse(gasAnnualMaintenanceController.text.trim()),
      annualInsurance: double.tryParse(gasAnnualInsuranceController.text.trim()),
      annualRegistration: double.tryParse(gasAnnualRegistrationController.text.trim()),
      annualInspection: double.tryParse(gasAnnualInspectionController.text.trim()),
      otherAnnualCosts: double.tryParse(gasOtherAnnualCostsController.text.trim()),
      purchasePrice: double.tryParse(gasPurchasePriceController.text.trim()),
      downPayment: double.tryParse(gasDownPaymentController.text.trim()),
      loanAprPercent: double.tryParse(gasLoanAprController.text.trim()),
      loanTermMonths: int.tryParse(gasLoanTermController.text.trim()),
      estimatedResaleValue: double.tryParse(gasResaleValueController.text.trim()),
    );

    final rawEv = EvVehicleInput(
      name: evNameController.text.trim(),
      modelYear: evYearController.text.trim(),
      kwhPer100Miles: double.tryParse(evKwhPer100Controller.text.trim()),
      chargingLossPercent: includeChargingLoss.value
          ? double.tryParse(evChargingLossPercentController.text.trim())
          : null,
      chargingMixMode: chargingMixMode.value,
      blendedKwhRate: double.tryParse(evBlendedRateController.text.trim()),
      homeChargingPercent: double.tryParse(evHomePercentController.text.trim()),
      homeKwhRate: double.tryParse(evHomeRateController.text.trim()),
      publicAcChargingPercent: double.tryParse(evPublicAcPercentController.text.trim()),
      publicAcKwhRate: double.tryParse(evPublicAcRateController.text.trim()),
      dcFastChargingPercent: double.tryParse(evDcFastPercentController.text.trim()),
      dcFastKwhRate: double.tryParse(evDcFastRateController.text.trim()),
      homeChargerEquipmentCost: double.tryParse(evChargerEquipCostController.text.trim()),
      homeChargerInstallationCost: double.tryParse(evChargerInstallCostController.text.trim()),
      annualMaintenance: double.tryParse(evAnnualMaintenanceController.text.trim()),
      annualInsurance: double.tryParse(evAnnualInsuranceController.text.trim()),
      annualRegistration: double.tryParse(evAnnualRegistrationController.text.trim()),
      annualInspection: double.tryParse(evAnnualInspectionController.text.trim()),
      otherAnnualCosts: double.tryParse(evOtherAnnualCostsController.text.trim()),
      purchasePrice: double.tryParse(evPurchasePriceController.text.trim()),
      downPayment: double.tryParse(evDownPaymentController.text.trim()),
      loanAprPercent: double.tryParse(evLoanAprController.text.trim()),
      loanTermMonths: int.tryParse(evLoanTermController.text.trim()),
      incentivesRebates: double.tryParse(evIncentivesController.text.trim()),
      estimatedResaleValue: double.tryParse(evResaleValueController.text.trim()),
    );

    final rawEnv = EnvironmentalInput(
      gridEmissionsFactorLbsPerKwh: double.tryParse(gridEmissionsController.text.trim()),
    );

    final saved = SavedComparisonModel(
      id: id,
      name: name.trim(),
      createdAt: createdAt,
      updatedAt: now,
      distance: rawDistance,
      gasVehicle: rawGas,
      evVehicle: rawEv,
      environmental: rawEnv,
    );

    if (existingIndex != -1) {
      savedComparisons[existingIndex] = saved;
    } else {
      savedComparisons.insert(0, saved);
    }

    currentSavedId.value = id;
    currentSavedName.value = name.trim();
    await _persistSavedComparisons();
    return true;
  }

  void loadComparison(SavedComparisonModel saved) {
    _isUpdatingProgrammatically = true;

    currentSavedId.value = saved.id;
    currentSavedName.value = saved.name;

    comparisonMode.value = saved.distance.mode;
    annualMilesController.text = saved.distance.annualMiles?.toString() ?? '';
    ownershipYearsController.text = saved.distance.ownershipYears?.toString() ?? '';
    tripMilesController.text = saved.distance.tripMiles?.toString() ?? '';
    isRoundTrip.value = saved.distance.isRoundTrip;
    tripCount.value = saved.distance.tripCount;
    additionalMilesController.text = saved.distance.additionalMiles?.toString() ?? '';

    // Gas vehicle
    gasNameController.text = saved.gasVehicle.name;
    gasYearController.text = saved.gasVehicle.modelYear;
    gasMpgController.text = saved.gasVehicle.mpg?.toString() ?? '';
    gasPriceController.text = saved.gasVehicle.gasPricePerGal?.toString() ?? '';
    gasAnnualMaintenanceController.text = saved.gasVehicle.annualMaintenance?.toString() ?? '';
    gasAnnualInsuranceController.text = saved.gasVehicle.annualInsurance?.toString() ?? '';
    gasAnnualRegistrationController.text = saved.gasVehicle.annualRegistration?.toString() ?? '';
    gasAnnualInspectionController.text = saved.gasVehicle.annualInspection?.toString() ?? '';
    gasOtherAnnualCostsController.text = saved.gasVehicle.otherAnnualCosts?.toString() ?? '';
    gasPurchasePriceController.text = saved.gasVehicle.purchasePrice?.toString() ?? '';
    gasDownPaymentController.text = saved.gasVehicle.downPayment?.toString() ?? '';
    gasLoanAprController.text = saved.gasVehicle.loanAprPercent?.toString() ?? '';
    gasLoanTermController.text = saved.gasVehicle.loanTermMonths?.toString() ?? '';
    gasResaleValueController.text = saved.gasVehicle.estimatedResaleValue?.toString() ?? '';

    // EV vehicle
    evNameController.text = saved.evVehicle.name;
    evYearController.text = saved.evVehicle.modelYear;
    evKwhPer100Controller.text = saved.evVehicle.kwhPer100Miles?.toString() ?? '';
    includeChargingLoss.value = saved.evVehicle.chargingLossPercent != null;
    evChargingLossPercentController.text =
        saved.evVehicle.chargingLossPercent?.toString() ?? '';
    chargingMixMode.value = saved.evVehicle.chargingMixMode;
    evBlendedRateController.text = saved.evVehicle.blendedKwhRate?.toString() ?? '';
    evHomePercentController.text =
        saved.evVehicle.homeChargingPercent?.toString() ?? '';
    evHomeRateController.text = saved.evVehicle.homeKwhRate?.toString() ?? '';
    evPublicAcPercentController.text =
        saved.evVehicle.publicAcChargingPercent?.toString() ?? '';
    evPublicAcRateController.text = saved.evVehicle.publicAcKwhRate?.toString() ?? '';
    evDcFastPercentController.text =
        saved.evVehicle.dcFastChargingPercent?.toString() ?? '';
    evDcFastRateController.text = saved.evVehicle.dcFastKwhRate?.toString() ?? '';
    evChargerEquipCostController.text =
        saved.evVehicle.homeChargerEquipmentCost?.toString() ?? '';
    evChargerInstallCostController.text =
        saved.evVehicle.homeChargerInstallationCost?.toString() ?? '';
    evAnnualMaintenanceController.text = saved.evVehicle.annualMaintenance?.toString() ?? '';
    evAnnualInsuranceController.text = saved.evVehicle.annualInsurance?.toString() ?? '';
    evAnnualRegistrationController.text = saved.evVehicle.annualRegistration?.toString() ?? '';
    evAnnualInspectionController.text = saved.evVehicle.annualInspection?.toString() ?? '';
    evOtherAnnualCostsController.text = saved.evVehicle.otherAnnualCosts?.toString() ?? '';
    evPurchasePriceController.text = saved.evVehicle.purchasePrice?.toString() ?? '';
    evDownPaymentController.text = saved.evVehicle.downPayment?.toString() ?? '';
    evLoanAprController.text = saved.evVehicle.loanAprPercent?.toString() ?? '';
    evLoanTermController.text = saved.evVehicle.loanTermMonths?.toString() ?? '';
    evIncentivesController.text = saved.evVehicle.incentivesRebates?.toString() ?? '';
    evResaleValueController.text = saved.evVehicle.estimatedResaleValue?.toString() ?? '';

    // Environmental
    gridEmissionsController.text =
        saved.environmental.gridEmissionsFactorLbsPerKwh?.toString() ?? '';

    // Auto-open sections if they contain saved data
    showOperatingCosts.value = saved.gasVehicle.annualMaintenance != null ||
        saved.gasVehicle.annualInsurance != null ||
        saved.evVehicle.annualMaintenance != null ||
        saved.evVehicle.annualInsurance != null;

    showTcoInputs.value = saved.gasVehicle.purchasePrice != null ||
        saved.evVehicle.purchasePrice != null ||
        saved.evVehicle.homeChargerEquipmentCost != null;

    showEnvironmentalInputs.value =
        saved.environmental.gridEmissionsFactorLbsPerKwh != null;

    // Reset sensitivity on load
    gasPriceDelta.value = 0.0;
    electricityPriceDelta.value = 0.0;
    annualMilesDelta.value = 0.0;

    _isUpdatingProgrammatically = false;
    recalculate();
  }

  Future<void> duplicateComparison(SavedComparisonModel saved) async {
    final now = DateTime.now();
    final newId = now.millisecondsSinceEpoch.toString();
    final duplicated = saved.copyWith(
      id: newId,
      name: '${saved.name} (Copy)',
      createdAt: now,
      updatedAt: now,
    );
    savedComparisons.insert(0, duplicated);
    await _persistSavedComparisons();
  }

  Future<void> deleteComparison(String id) async {
    savedComparisons.removeWhere((c) => c.id == id);
    if (currentSavedId.value == id) {
      currentSavedId.value = null;
      currentSavedName.value = '';
    }
    await _persistSavedComparisons();
  }

  // --- Export to Clipboard ---
  Future<String> exportReportToClipboard() async {
    final report = GasVsEvCalculatorService.generateClipboardSummary(
      distance: _buildDistanceInput(),
      gas: _buildGasVehicleInput(),
      ev: _buildEvVehicleInput(),
      result: calculationResult.value,
      environmental: _buildEnvironmentalInput(),
    );

    await Clipboard.setData(ClipboardData(text: report));
    return report;
  }
}
