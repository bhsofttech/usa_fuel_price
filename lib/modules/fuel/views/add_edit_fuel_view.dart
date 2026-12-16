import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/fuel_record_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../controllers/fuel_controller.dart';

class AddEditFuelView extends StatefulWidget {
  final FuelRecordModel? recordToEdit;
  final String? initialVehicleId;

  const AddEditFuelView({super.key, this.recordToEdit, this.initialVehicleId});

  @override
  State<AddEditFuelView> createState() => _AddEditFuelViewState();
}

class _AddEditFuelViewState extends State<AddEditFuelView> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedVehicleId;
  DateTime _fuelDate = DateTime.now();
  late TextEditingController _dateController;
  late TextEditingController _odometerController;
  late TextEditingController _quantityController;
  late TextEditingController _pricePerUnitController;
  late TextEditingController _totalCostController;
  late TextEditingController _stationNameController;
  late TextEditingController _stationLocationController;
  late TextEditingController _notesController;

  String? _selectedFuelType;
  String? _selectedFuelGrade;
  String _selectedFuelUnit = AppFormatters.fuelUnit;
  bool _isFullTank = true;
  String? _selectedPaymentMethodId;
  String? _selectedPaymentMethodName;
  String? _receiptPath;

  List<PaymentMethodModel> _paymentMethods = [];
  bool _isCalculating = false;
  bool _isSaving = false;
  bool _expandOptional = false;

  @override
  void initState() {
    super.initState();
    final editRecord =
        widget.recordToEdit ??
        (Get.arguments is FuelRecordModel
            ? Get.arguments as FuelRecordModel
            : null);
    final passedArgs = Get.arguments is Map ? Get.arguments as Map : null;

    final controller = Get.find<FuelController>();

    _selectedVehicleId =
        editRecord?.vehicleId ??
        resolveDefaultVehicleId(
          controller.activeVehicles,
          explicitVehicleId:
              widget.initialVehicleId ?? passedArgs?['vehicleId'],
          controllerFilterVehicleId: controller.selectedVehicleFilter.value,
        );

    if (editRecord != null) {
      _fuelDate = DateTime.tryParse(editRecord.fuelDate) ?? DateTime.now();
      _selectedFuelType = AppConstants.normalizeFuelType(editRecord.fuelType);
      _selectedFuelGrade = editRecord.fuelGrade;
      _selectedFuelUnit = AppConstants.fuelUnits.contains(editRecord.fuelUnit)
          ? editRecord.fuelUnit
          : AppConstants.fuelUnits.first;
      _isFullTank = editRecord.isFullTank;
      _selectedPaymentMethodId = editRecord.paymentMethodId;
      _selectedPaymentMethodName = editRecord.paymentMethodName;
      _receiptPath = editRecord.receiptPath;
    } else if (_selectedVehicleId != null) {
      final veh = controller.activeVehicles.firstWhereOrNull(
        (v) => v.id == _selectedVehicleId,
      );
      _selectedFuelType = AppConstants.normalizeFuelType(veh?.fuelType);
      if (_selectedFuelType == 'Electric') {
        _selectedFuelUnit = 'kWh';
        _selectedFuelGrade = 'DC Fast Charge';
      } else if (_selectedFuelType == 'Diesel') {
        _selectedFuelUnit =
            AppConstants.fuelUnits.contains(AppFormatters.fuelUnit)
            ? AppFormatters.fuelUnit
            : 'US Gallons';
        _selectedFuelGrade = 'Diesel';
      } else {
        _selectedFuelUnit =
            AppConstants.fuelUnits.contains(AppFormatters.fuelUnit)
            ? AppFormatters.fuelUnit
            : 'US Gallons';
        _selectedFuelGrade = '87 Regular';
      }
    }

    double initialOdo = editRecord?.odometer ?? 0.0;
    if (editRecord == null && _selectedVehicleId != null) {
      final veh = controller.activeVehicles.firstWhereOrNull(
        (v) => v.id == _selectedVehicleId,
      );
      initialOdo = veh?.currentOdometer ?? 0.0;
    }

    _dateController = TextEditingController(
      text: AppFormatters.date(_fuelDate),
    );
    _odometerController = TextEditingController(
      text: initialOdo > 0 ? initialOdo.toStringAsFixed(0) : '',
    );
    _quantityController = TextEditingController(
      text: editRecord != null ? editRecord.fuelQuantity.toString() : '',
    );
    _pricePerUnitController = TextEditingController(
      text: editRecord != null ? editRecord.pricePerUnit.toString() : '',
    );
    _totalCostController = TextEditingController(
      text: editRecord != null ? editRecord.totalCost.toStringAsFixed(2) : '',
    );
    _stationNameController = TextEditingController(
      text: editRecord?.fuelStationName ?? '',
    );
    _stationLocationController = TextEditingController(
      text: editRecord?.fuelStationLocation ?? '',
    );
    _notesController = TextEditingController(text: editRecord?.notes ?? '');

    if (editRecord == null && _selectedVehicleId != null) {
      final lastRecord = _latestRecordForVehicle(
        controller,
        _selectedVehicleId!,
      );
      if (lastRecord != null) {
        if ((lastRecord.fuelStationName?.isNotEmpty ?? false)) {
          _stationNameController.text = lastRecord.fuelStationName!;
        }
        if (lastRecord.fuelGrade != null &&
            AppConstants.fuelGrades.contains(lastRecord.fuelGrade)) {
          _selectedFuelGrade = lastRecord.fuelGrade;
        }
      }
    }

    _expandOptional =
        editRecord != null &&
        ((editRecord.fuelStationLocation?.isNotEmpty ?? false) ||
            editRecord.receiptPath != null ||
            (editRecord.notes?.isNotEmpty ?? false));

    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final list = await PaymentMethodRepository().getAllPaymentMethods();
    if (mounted) {
      setState(() {
        _paymentMethods = list;
        if (_selectedPaymentMethodId == null && list.isNotEmpty) {
          final def = list.firstWhereOrNull((m) => m.isDefault) ?? list.first;
          _selectedPaymentMethodId = def.id;
          _selectedPaymentMethodName = def.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _odometerController.dispose();
    _quantityController.dispose();
    _pricePerUnitController.dispose();
    _totalCostController.dispose();
    _stationNameController.dispose();
    _stationLocationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  FuelRecordModel? _latestRecordForVehicle(
    FuelController controller,
    String vehicleId,
  ) {
    return controller.fuelRecords.firstWhereOrNull(
      (r) => r.vehicleId == vehicleId,
    );
  }

  void _onQuantityChanged() {
    if (_isCalculating) return;
    _isCalculating = true;
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = double.tryParse(_pricePerUnitController.text.trim()) ?? 0.0;
    final total = double.tryParse(_totalCostController.text.trim()) ?? 0.0;

    if (qty > 0 && price > 0) {
      _totalCostController.text = (qty * price).toStringAsFixed(2);
    } else if (qty > 0 && total > 0) {
      _pricePerUnitController.text = (total / qty).toStringAsFixed(3);
    }
    _isCalculating = false;
  }

  void _onPriceChanged() {
    if (_isCalculating) return;
    _isCalculating = true;
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = double.tryParse(_pricePerUnitController.text.trim()) ?? 0.0;
    final total = double.tryParse(_totalCostController.text.trim()) ?? 0.0;

    if (qty > 0 && price > 0) {
      _totalCostController.text = (qty * price).toStringAsFixed(2);
    } else if (price > 0 && total > 0) {
      _quantityController.text = (total / price).toStringAsFixed(2);
    }
    _isCalculating = false;
  }

  void _onTotalCostChanged(String val) {
    if (_isCalculating) return;
    _isCalculating = true;
    final total = double.tryParse(val.trim()) ?? 0.0;
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = double.tryParse(_pricePerUnitController.text.trim()) ?? 0.0;

    if (total > 0 && qty > 0) {
      _pricePerUnitController.text = (total / qty).toStringAsFixed(3);
    } else if (total > 0 && price > 0) {
      _quantityController.text = (total / price).toStringAsFixed(2);
    }
    _isCalculating = false;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final controller = Get.find<FuelController>();
    final editRecord =
        widget.recordToEdit ??
        (Get.arguments is FuelRecordModel
            ? Get.arguments as FuelRecordModel
            : null);

    final qty = double.parse(_quantityController.text.trim());
    final price = double.parse(_pricePerUnitController.text.trim());
    final total = double.parse(_totalCostController.text.trim());
    final odo = double.parse(_odometerController.text.trim());

    final success = await controller.saveFuelRecord(
      id: editRecord?.id,
      vehicleId: _selectedVehicleId!,
      fuelDate: AppFormatters.dateToIso(_fuelDate),
      odometer: odo,
      fuelType: _selectedFuelType ?? AppConstants.fuelTypes.first,
      fuelGrade: _selectedFuelGrade,
      fuelQuantity: qty,
      fuelUnit: _selectedFuelUnit,
      pricePerUnit: price,
      totalCost: total,
      fuelStationName: _stationNameController.text.trim(),
      fuelStationLocation: _stationLocationController.text.trim(),
      isFullTank: _isFullTank,
      paymentMethodId: _selectedPaymentMethodId,
      paymentMethodName: _selectedPaymentMethodName,
      receiptPath: _receiptPath,
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.find<GoogleAdsController>().navigateWithAd(
        onAction: () {
          Get.back();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FuelController>();
    final isEditing =
        (widget.recordToEdit ??
            (Get.arguments is FuelRecordModel ? Get.arguments : null)) !=
        null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Fuel Record' : 'Add Fuel')),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = controller.activeVehicles;
          if ((_selectedVehicleId == null ||
                  !vehicles.any((v) => v.id == _selectedVehicleId)) &&
              vehicles.isNotEmpty) {
            final resolvedId = resolveDefaultVehicleId(
              vehicles,
              explicitVehicleId: widget.initialVehicleId,
              controllerFilterVehicleId: controller.selectedVehicleFilter.value,
            );
            _selectedVehicleId = resolvedId;
            final match =
                vehicles.firstWhereOrNull((v) => v.id == resolvedId) ??
                vehicles.first;
            if (_odometerController.text.isEmpty && match.currentOdometer > 0) {
              _odometerController.text = match.currentOdometer.toStringAsFixed(
                0,
              );
            }
            _selectedFuelType = AppConstants.normalizeFuelType(match.fuelType);
            if (!isEditing && _selectedFuelType == 'Electric') {
              _selectedFuelUnit = 'kWh';
              _selectedFuelGrade = 'DC Fast Charge';
            }
          }
          final validVehicleValue =
              vehicles.any((v) => v.id == _selectedVehicleId)
              ? _selectedVehicleId
              : null;
          final lastRecord = (!isEditing && validVehicleValue != null)
              ? _latestRecordForVehicle(controller, validVehicleValue)
              : null;
          final now = DateTime.now();
          final recentStations = <String>{
            if (lastRecord?.fuelStationName?.isNotEmpty ?? false)
              lastRecord!.fuelStationName!,
            ...AppConstants.usFuelStations,
          }.take(7).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 36),
            children: [
              if (vehicles.isEmpty)
                EmptyVehicleBanner(
                  message: 'No active vehicles found. Add a vehicle before logging fuel.',
                  onVehicleAdded: () => controller.loadVehicles(),
                ),

              FormSectionCard(
                title: 'Refueling Entry',
                subtitle: 'Auto-calculates total cost or unit price',
                icon: Icons.local_gas_station_rounded,
                iconColor: AppColors.fuel,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    value: validVehicleValue,
                    items: vehicles.map((v) {
                      return DropdownMenuItem(
                        value: v.id,
                        child: Text('${v.name} (${v.licensePlate})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedVehicleId = val;
                        if (val != null) {
                          final veh = vehicles.firstWhereOrNull(
                            (v) => v.id == val,
                          );
                          if (veh != null) {
                            _odometerController.text = veh.currentOdometer
                                .toStringAsFixed(0);
                            _selectedFuelType = AppConstants.normalizeFuelType(
                              veh.fuelType,
                            );
                            if (!isEditing) {
                              if (_selectedFuelType == 'Electric') {
                                _selectedFuelUnit = 'kWh';
                                _selectedFuelGrade = 'DC Fast Charge';
                              } else if (_selectedFuelType == 'Diesel') {
                                _selectedFuelUnit =
                                    AppFormatters.fuelUnit == 'kWh'
                                    ? 'US Gallons'
                                    : AppFormatters.fuelUnit;
                                _selectedFuelGrade = 'Diesel';
                              } else {
                                _selectedFuelUnit =
                                    AppFormatters.fuelUnit == 'kWh'
                                    ? 'US Gallons'
                                    : AppFormatters.fuelUnit;
                                _selectedFuelGrade = '87 Regular';
                              }
                            }
                          }
                        }
                      });
                    },
                    isRequired: true,
                    validator: (v) =>
                        v == null ? 'Please select a vehicle' : null,
                  ),
                  const SizedBox(height: 12),
                  SmartDateField(
                    label: 'Date',
                    value: _fuelDate,
                    firstDate: DateTime(2000),
                    lastDate: now,
                    isRequired: true,
                    quickDates: [
                      (label: 'Today', date: now),
                      (
                        label: 'Yesterday',
                        date: now.subtract(const Duration(days: 1)),
                      ),
                    ],
                    onChanged: (picked) {
                      if (picked != null) {
                        setState(() {
                          _fuelDate = picked;
                          _dateController.text = AppFormatters.date(picked);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Odometer',
                    hint: lastRecord != null
                        ? 'Prev: ${lastRecord.odometer.toStringAsFixed(0)}'
                        : 'e.g. 45200',
                    controller: _odometerController,
                    isRequired: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                    ],
                    validator: (v) => AppValidators.positiveNumber(
                      v,
                      'Odometer',
                      allowZero: false,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      child: Text(
                        AppFormatters.distanceUnit,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.adaptiveTextMuted(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label:
                              'Quantity (${AppFormatters.shortFuelUnit(_selectedFuelUnit)})',
                          hint: 'e.g. 12.5',
                          controller: _quantityController,
                          isRequired: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d*'),
                            ),
                          ],
                          onChanged: (_) => _onQuantityChanged(),
                          validator: (v) => AppValidators.positiveNumber(
                            v,
                            'Quantity',
                            allowZero: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Price / Unit',
                          hint: 'e.g. 3.49',
                          controller: _pricePerUnitController,
                          isRequired: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d*'),
                            ),
                          ],
                          onChanged: (_) => _onPriceChanged(),
                          validator: (v) => AppValidators.positiveNumber(
                            v,
                            'Price per unit',
                            allowZero: false,
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 14,
                            ),
                            child: Text(
                              AppFormatters.currencySymbol,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (lastRecord != null &&
                      _pricePerUnitController.text.trim().isEmpty)
                    QuickSuggestionChips(
                      options: [
                        QuickChipOption(
                          label:
                              'Last price: ${AppFormatters.currency(lastRecord.pricePerUnit)}',
                          icon: Icons.history_rounded,
                          onTap: () => setState(() {
                            _pricePerUnitController.text = lastRecord
                                .pricePerUnit
                                .toStringAsFixed(3);
                            _onPriceChanged();
                          }),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Total Cost',
                    hint: 'Auto-calculated or enter pump total',
                    controller: _totalCostController,
                    isRequired: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                    ],
                    onChanged: _onTotalCostChanged,
                    validator: (v) => AppValidators.positiveNumber(
                      v,
                      'Total cost',
                      allowZero: false,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Text(
                        AppFormatters.currencySymbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Station / Brand (Optional)',
                    hint: 'e.g. Neighborhood Gas, Warehouse Fuel, EV Charger',
                    controller: _stationNameController,
                    onChanged: (_) => setState(() {}),
                  ),
                  QuickSuggestionChips(
                    options: recentStations
                        .map(
                          (st) => QuickChipOption(
                            label: st,
                            selected:
                                _stationNameController.text
                                    .trim()
                                    .toLowerCase() ==
                                st.toLowerCase(),
                            onTap: () => setState(
                              () => _stationNameController.text = st,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  CustomDropdown<String>(
                    label: 'Fuel Grade / Charging Tier',
                    value: AppConstants.fuelGrades.contains(_selectedFuelGrade)
                        ? _selectedFuelGrade
                        : null,
                    items: AppConstants.fuelGrades
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedFuelGrade = val),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _selectedFuelUnit == 'kWh' ||
                            _selectedFuelType == 'Electric'
                        ? 'Charge Level'
                        : 'Tank Fill Level',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildFillButton(
                        context,
                        label:
                            _selectedFuelUnit == 'kWh' ||
                                _selectedFuelType == 'Electric'
                            ? 'Full Charge'
                            : 'Full Tank',
                        icon:
                            _selectedFuelUnit == 'kWh' ||
                                _selectedFuelType == 'Electric'
                            ? Icons.ev_station_rounded
                            : Icons.local_gas_station_rounded,
                        selected: _isFullTank,
                        onTap: () => setState(() => _isFullTank = true),
                      ),
                      const SizedBox(width: 12),
                      _buildFillButton(
                        context,
                        label:
                            _selectedFuelUnit == 'kWh' ||
                                _selectedFuelType == 'Electric'
                            ? 'Partial Charge'
                            : 'Partial Tank',
                        icon: Icons.opacity_rounded,
                        selected: !_isFullTank,
                        onTap: () => setState(() => _isFullTank = false),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  initiallyExpanded: _expandOptional,
                  shape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveSurfaceVariant(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: AppColors.adaptivePrimaryIcon(context),
                    ),
                  ),
                  title: Text(
                    'More Details (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    'Fuel unit, station, payment method, receipt & notes',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Fuel Type',
                            value:
                                AppConstants.fuelTypes.contains(
                                  _selectedFuelType,
                                )
                                ? _selectedFuelType
                                : AppConstants.fuelTypes.first,
                            items: AppConstants.fuelTypes
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) => setState(() {
                              _selectedFuelType = val;
                              if (val == 'Electric') {
                                _selectedFuelUnit = 'kWh';
                                _selectedFuelGrade = 'DC Fast Charge';
                              }
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Fuel Unit',
                            value: _selectedFuelUnit,
                            items: AppConstants.fuelUnits
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) => setState(
                              () => _selectedFuelUnit =
                                  val ?? AppFormatters.fuelUnit,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomDropdown<String>(
                      label: 'Payment Method',
                      value: _selectedPaymentMethodId,
                      items: _paymentMethods.map((m) {
                        return DropdownMenuItem(
                          value: m.id,
                          child: Text(m.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedPaymentMethodId = val;
                          _selectedPaymentMethodName = _paymentMethods
                              .firstWhereOrNull((m) => m.id == val)
                              ?.name;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Station Location',
                      hint: 'e.g. City / Highway Exit',
                      controller: _stationLocationController,
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(
                      label: 'Receipt Photo',
                      filePath: _receiptPath,
                      prefix: 'rcpt',
                      allowManualFilePath: false,
                      onChanged: (p) => setState(() => _receiptPath = p),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Octane, discounts, trip details...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Fuel Record' : 'Save Fuel Record',
                onPressed: _submitForm,
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFillButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final activeBg = AppColors.fuel;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? activeBg
                : AppColors.adaptiveSurfaceVariant(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? activeBg : AppColors.adaptiveBorder(context),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: activeBg.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? Colors.white
                    : AppColors.adaptiveTextPrimary(context),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : AppColors.adaptiveTextPrimary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
