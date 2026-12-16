import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/services/image_picker_service.dart';
import '../controllers/vehicle_controller.dart';

class AddEditVehicleView extends StatefulWidget {
  final VehicleModel? vehicleToEdit;

  const AddEditVehicleView({super.key, this.vehicleToEdit});

  @override
  State<AddEditVehicleView> createState() => _AddEditVehicleViewState();
}

class _AddEditVehicleViewState extends State<AddEditVehicleView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _makeController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _trimController;
  late TextEditingController _licensePlateController;
  late TextEditingController _vinController;
  late TextEditingController _colorController;
  late TextEditingController _purchaseDateController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _odometerController;
  late TextEditingController _engineCapacityController;
  late TextEditingController _notesController;

  String? _selectedVehicleType;
  String? _selectedFuelType;
  String? _selectedTransmission;
  String? _selectedOwnershipType;
  String? _selectedPlateState;
  String? _selectedTitleStatus;
  DateTime? _purchaseDate;
  String? _photoPath;
  bool _isDefault = false;
  bool _isSaving = false;
  bool _expandOptional = false;
  bool _nameManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    final v =
        widget.vehicleToEdit ??
        (Get.arguments is VehicleModel ? Get.arguments as VehicleModel : null);
    _nameManuallyEdited = v != null;

    _nameController = TextEditingController(text: v?.name ?? '');
    _makeController = TextEditingController(text: v?.make ?? '');
    _modelController = TextEditingController(text: v?.model ?? '');
    _yearController = TextEditingController(
      text: v != null ? v.year.toString() : DateTime.now().year.toString(),
    );
    _trimController = TextEditingController(text: v?.trim ?? '');
    _licensePlateController = TextEditingController(
      text: v?.licensePlate ?? '',
    );
    _vinController = TextEditingController(text: v?.vin ?? '');
    _colorController = TextEditingController(text: v?.color ?? '');
    _purchasePriceController = TextEditingController(
      text: v?.purchasePrice != null
          ? v!.purchasePrice!.toStringAsFixed(2)
          : '',
    );
    _odometerController = TextEditingController(
      text: v != null && v.currentOdometer > 0
          ? v.currentOdometer.toStringAsFixed(0)
          : '',
    );
    _engineCapacityController = TextEditingController(
      text: v?.engineCapacity ?? '',
    );
    _notesController = TextEditingController(text: v?.notes ?? '');

    _selectedVehicleType = v?.vehicleType ?? AppConstants.vehicleTypes.first;
    _selectedFuelType = AppConstants.normalizeFuelType(v?.fuelType);
    _selectedTransmission =
        v?.transmission ?? AppConstants.transmissionTypes.first;
    _selectedOwnershipType =
        v?.ownershipType ?? AppConstants.ownershipTypes.first;
    _selectedPlateState = v?.plateState;
    _selectedTitleStatus = v?.titleStatus;
    if (v?.purchaseDate != null && v!.purchaseDate!.isNotEmpty) {
      _purchaseDate = DateTime.tryParse(v.purchaseDate!);
    }
    _purchaseDateController = TextEditingController(
      text: _purchaseDate != null ? AppFormatters.date(_purchaseDate) : '',
    );
    _photoPath = v?.photoPath;
    _isDefault = v?.isDefault ?? false;

    _expandOptional =
        v != null &&
        ((v.trim?.isNotEmpty ?? false) ||
            (v.vin?.isNotEmpty ?? false) ||
            (v.color?.isNotEmpty ?? false) ||
            (v.engineCapacity?.isNotEmpty ?? false) ||
            v.purchaseDate != null ||
            v.purchasePrice != null ||
            (v.titleStatus?.isNotEmpty ?? false) ||
            (v.notes?.isNotEmpty ?? false));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _trimController.dispose();
    _licensePlateController.dispose();
    _vinController.dispose();
    _colorController.dispose();
    _purchaseDateController.dispose();
    _purchasePriceController.dispose();
    _odometerController.dispose();
    _engineCapacityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final path = await ImagePickerService.instance.showImageSourceDialog(
      context,
      prefix: 'veh',
    );
    if (path != null && mounted) {
      setState(() => _photoPath = path);
    }
  }

  void _syncAutoVehicleName() {
    if (_nameManuallyEdited) return;
    final yr = _yearController.text.trim();
    final mk = _makeController.text.trim();
    final md = _modelController.text.trim();
    final parts = [
      if (mk.isNotEmpty || md.isNotEmpty) yr,
      mk,
      md,
    ].where((s) => s.isNotEmpty).toList();
    _nameController.text = parts.join(' ');
  }

  Future<void> _submitForm() async {
    if (_nameController.text.trim().isEmpty) {
      _syncAutoVehicleName();
    }
    if (!_formKey.currentState!.validate()) return;

    final controller = Get.find<VehicleController>();
    final v =
        widget.vehicleToEdit ??
        (Get.arguments is VehicleModel ? Get.arguments as VehicleModel : null);
    final plate = _licensePlateController.text.trim().toUpperCase();

    final isDuplicate = await controller.isLicensePlateDuplicate(
      plate,
      excludeId: v?.id,
    );
    if (isDuplicate) {
      if (!mounted) return;
      final proceed = await ConfirmationDialog.show(
        title: 'Duplicate License Plate',
        message:
            'A vehicle with license plate "$plate" already exists. Do you still want to save?',
        confirmText: 'Save Anyway',
        onConfirm: () {},
      );
      if (proceed != true) return;
    }

    if (!mounted) return;
    setState(() => _isSaving = true);

    final success = await controller.saveVehicle(
      id: v?.id,
      name: _nameController.text.trim(),
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      trim: _trimController.text.trim(),
      vehicleType: _selectedVehicleType ?? AppConstants.vehicleTypes.first,
      fuelType: _selectedFuelType ?? AppConstants.fuelTypes.first,
      licensePlate: plate,
      vin: _vinController.text.trim(),
      color: _colorController.text.trim(),
      purchaseDate: _purchaseDate != null
          ? AppFormatters.dateToIso(_purchaseDate!)
          : null,
      purchasePrice: double.tryParse(_purchasePriceController.text.trim()),
      currentOdometer: double.tryParse(_odometerController.text.trim()) ?? 0.0,
      engineCapacity: _engineCapacityController.text.trim(),
      transmission: _selectedTransmission,
      ownershipType:
          _selectedOwnershipType ?? AppConstants.ownershipTypes.first,
      photoPath: _photoPath,
      notes: _notesController.text.trim(),
      isDefault: _isDefault,
      plateState: _selectedPlateState,
      titleStatus: _selectedTitleStatus,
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
    final isEditing =
        (widget.vehicleToEdit ??
            (Get.arguments is VehicleModel ? Get.arguments : null)) !=
        null;
    final hasPhoto = _photoPath != null && File(_photoPath!).existsSync();
    final accentColor = AppColors.adaptiveAccent(context);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Vehicle' : 'Add Vehicle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 36),
          children: [
            // Vehicle Photo Header Card
            CustomCard(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: _pickPhoto,
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            gradient: hasPhoto
                                ? null
                                : LinearGradient(
                                    colors: [
                                      accentColor.withValues(alpha: 0.16),
                                      accentColor.withValues(alpha: 0.05),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            color: hasPhoto
                                ? AppColors.adaptiveSurfaceVariant(context)
                                : null,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: hasPhoto
                                ? Image.file(
                                    File(_photoPath!),
                                    width: 104,
                                    height: 104,
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    Icons.directions_car_filled_rounded,
                                    size: 46,
                                    color: accentColor,
                                  ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: InkWell(
                          onTap: _pickPhoto,
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.adaptiveSurface(context),
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hasPhoto
                        ? 'Tap photo to replace vehicle image'
                        : 'Add a vehicle photo (optional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                  ),
                  if (_photoPath != null)
                    TextButton(
                      onPressed: () => setState(() => _photoPath = null),
                      child: const Text(
                        'Remove Photo',
                        style: TextStyle(fontSize: 12, color: AppColors.error),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Essential Details Section
            FormSectionCard(
              title: 'Essential Details',
              subtitle: 'Core vehicle identification and current odometer',
              icon: Icons.directions_car_rounded,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Make',
                        hint: 'e.g. Manufacturer / Brand',
                        controller: _makeController,
                        isRequired: true,
                        onChanged: (_) => _syncAutoVehicleName(),
                        validator: (v) => AppValidators.required(v, 'Make'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Model',
                        hint: 'e.g. Sedan, SUV, Truck',
                        controller: _modelController,
                        isRequired: true,
                        onChanged: (_) => _syncAutoVehicleName(),
                        validator: (v) => AppValidators.required(v, 'Model'),
                      ),
                    ),
                  ],
                ),
                if (!isEditing)
                  QuickSuggestionChips(
                    options:
                        [
                              'Standard Auto',
                              'EV Auto',
                              'Hybrid Auto',
                              'Truck & Utility',
                              'Family SUV',
                            ]
                            .map(
                              (mk) => QuickChipOption(
                                label: mk,
                                selected:
                                    _makeController.text.trim().toLowerCase() ==
                                    mk.toLowerCase(),
                                onTap: () => setState(() {
                                  _makeController.text = mk;
                                  if (mk == 'EV Auto') {
                                    _selectedFuelType = 'Electric';
                                  } else if (mk == 'Hybrid Auto') {
                                    _selectedFuelType = 'Hybrid';
                                  }
                                  _syncAutoVehicleName();
                                }),
                              ),
                            )
                            .toList(),
                  ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Vehicle Name / Nickname',
                  hint: 'Auto-fills from Year Make Model (optional custom)',
                  controller: _nameController,
                  isRequired: true,
                  onChanged: (val) =>
                      _nameManuallyEdited = val.trim().isNotEmpty,
                  validator: (v) => AppValidators.required(v, 'Vehicle name'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        label: 'Model Year',
                        hint: 'e.g. 2022',
                        controller: _yearController,
                        isRequired: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => _syncAutoVehicleName(),
                        validator: AppValidators.modelYear,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: CustomDropdown<String>(
                        label: 'State',
                        value:
                            AppConstants.usStates.contains(_selectedPlateState)
                            ? _selectedPlateState
                            : null,
                        items: AppConstants.usStates
                            .map(
                              (st) =>
                                  DropdownMenuItem(value: st, child: Text(st)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedPlateState = val),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: CustomTextField(
                        label: 'License Plate',
                        hint: 'e.g. 7ABC123',
                        controller: _licensePlateController,
                        isRequired: true,
                        validator: AppValidators.licensePlate,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Vehicle Type',
                        value: _selectedVehicleType,
                        items: AppConstants.vehicleTypes
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedVehicleType = val),
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Fuel Type',
                        value: _selectedFuelType,
                        items: AppConstants.fuelTypes
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedFuelType = val),
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Current Odometer Reading',
                  hint: '0 (leave blank for new car)',
                  controller: _odometerController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                  ],
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? null
                      : AppValidators.positiveNumber(
                          v,
                          'Current odometer',
                          allowZero: true,
                        ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Text(
                      AppFormatters.distanceUnit,
                      style: TextStyle(
                        color: AppColors.adaptiveTextMuted(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: AppColors.adaptiveBorderSoft(context),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Set as Default Vehicle',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    'Pre-selects this vehicle when logging fuel or expenses',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                  ),
                  value: _isDefault,
                  onChanged: (val) => setState(() => _isDefault = val),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Optional Specs & Ownership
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
                  'Specs, Purchase & Notes (Optional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(context),
                  ),
                ),
                subtitle: Text(
                  'Trim, VIN, color, transmission, purchase info',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Trim / Variant',
                          hint: 'e.g. Base, Sport',
                          controller: _trimController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Color',
                          hint: 'e.g. Silver',
                          controller: _colorController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'VIN',
                    hint: '17-character Vehicle Identification Number',
                    controller: _vinController,
                    validator: AppValidators.vin,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (_vinController.text.trim().length == 17) ...[
                    const SizedBox(height: 6),
                    Builder(
                      builder: (_) {
                        final vinText = _vinController.text
                            .trim()
                            .toUpperCase();
                        final validCheck =
                            AppValidators.isValidNorthAmericanVinCheckDigit(
                              vinText,
                            );
                        final decodedYear = AppValidators.decodeVinModelYear(
                          vinText,
                        );
                        return Row(
                          children: [
                            Icon(
                              validCheck
                                  ? Icons.verified_rounded
                                  : Icons.info_outline_rounded,
                              size: 15,
                              color: validCheck
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                validCheck
                                    ? 'US VIN check-digit verified${decodedYear != null ? ' • Model Year $decodedYear' : ''}'
                                    : 'Check digit does not match standard US VIN${decodedYear != null ? ' (10th char suggests $decodedYear)' : ''}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: validCheck
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ),
                            ),
                            if (decodedYear != null &&
                                _yearController.text.trim() !=
                                    decodedYear.toString())
                              TextButton(
                                onPressed: () => setState(() {
                                  _yearController.text = decodedYear.toString();
                                  _syncAutoVehicleName();
                                }),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Use $decodedYear',
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Transmission',
                          value: _selectedTransmission,
                          items: AppConstants.transmissionTypes
                              .map(
                                (t) =>
                                    DropdownMenuItem(value: t, child: Text(t)),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedTransmission = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Engine / Motor',
                          hint: 'e.g. 2.5L I4, 3.5L V6, 82 kWh',
                          controller: _engineCapacityController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Ownership Type',
                          value: _selectedOwnershipType,
                          items: AppConstants.ownershipTypes
                              .map(
                                (t) =>
                                    DropdownMenuItem(value: t, child: Text(t)),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedOwnershipType = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Title Status',
                          value:
                              AppConstants.titleStatuses.contains(
                                _selectedTitleStatus,
                              )
                              ? _selectedTitleStatus
                              : null,
                          items: AppConstants.titleStatuses
                              .map(
                                (t) =>
                                    DropdownMenuItem(value: t, child: Text(t)),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedTitleStatus = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SmartDateField(
                          label: 'Purchase Date',
                          hint: 'Select Date',
                          value: _purchaseDate,
                          lastDate: DateTime.now(),
                          allowClear: true,
                          onChanged: (picked) => setState(() {
                            _purchaseDate = picked;
                            _purchaseDateController.text = picked != null
                                ? AppFormatters.date(picked)
                                : '';
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Purchase Price',
                          hint: '0.00',
                          controller: _purchasePriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d*'),
                            ),
                          ],
                          validator: (v) =>
                              AppValidators.optionalPositiveNumber(
                                v,
                                'Purchase price',
                                allowZero: true,
                              ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            child: Text(
                              AppFormatters.currencySymbol,
                              style: TextStyle(
                                color: AppColors.adaptiveTextPrimary(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Additional Notes',
                    hint: 'Any notes regarding features or history...',
                    controller: _notesController,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            CustomButton(
              text: isEditing ? 'Update Vehicle' : 'Save Vehicle',
              onPressed: _submitForm,
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
