import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/tire_set_model.dart';
import '../controllers/tire_controller.dart';

class AddEditTireSetView extends StatefulWidget {
  final TireSetModel? tireSet;

  const AddEditTireSetView({super.key, this.tireSet});

  @override
  State<AddEditTireSetView> createState() => _AddEditTireSetViewState();
}

class _AddEditTireSetViewState extends State<AddEditTireSetView> {
  final _formKey = GlobalKey<FormState>();
  final TireController _controller = Get.find<TireController>();

  late String _selectedVehicleId;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late String _selectedTireType;
  late TextEditingController _sizeController;
  late String _selectedPosition;
  late TextEditingController _quantityController;
  late TextEditingController _installDateController;
  late TextEditingController _installOdoController;
  late TextEditingController _priceController;
  late TextEditingController _vendorController;
  late TextEditingController _warrantyController;
  late TextEditingController _dotCodeController;
  late TextEditingController _treadDepthController;
  late TextEditingController _notesController;
  String _status = 'Installed';
  bool _recordAsExpense = false;
  DateTime _installDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final set =
        widget.tireSet ?? (Get.arguments is TireSetModel ? Get.arguments as TireSetModel : null);

    if (set != null) {
      _selectedVehicleId = set.vehicleId;
      _brandController = TextEditingController(text: set.brand);
      _modelController = TextEditingController(text: set.model);
      _selectedTireType = set.tireType;
      _sizeController = TextEditingController(text: set.tireSize);
      _selectedPosition = set.positionConfiguration;
      _quantityController = TextEditingController(text: set.quantity.toString());
      _installDate = DateTime.tryParse(set.installationDate) ?? DateTime.now();
      _installDateController = TextEditingController(text: AppFormatters.date(_installDate));
      _installOdoController =
          TextEditingController(text: set.installationOdometer.toStringAsFixed(0));
      _priceController = TextEditingController(
        text: set.purchasePrice != null ? set.purchasePrice!.toStringAsFixed(2) : '',
      );
      _vendorController = TextEditingController(text: set.vendor ?? '');
      _warrantyController = TextEditingController(text: set.warrantyDuration ?? '');
      _dotCodeController = TextEditingController(text: set.dotCode ?? '');
      _treadDepthController = TextEditingController(
        text: set.treadDepth32nds != null ? set.treadDepth32nds.toString() : '',
      );
      _notesController = TextEditingController(text: set.notes ?? '');
      _status = set.status;
    } else {
      _selectedVehicleId = resolveDefaultVehicleId(
            _controller.activeVehicles,
            controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
          ) ??
          '';
      _brandController = TextEditingController();
      _modelController = TextEditingController();
      _selectedTireType = 'All-Season';
      _sizeController = TextEditingController();
      _selectedPosition = 'All 4 Tires';
      _quantityController = TextEditingController(text: '4');
      _installDateController = TextEditingController(text: AppFormatters.date(_installDate));
      _installOdoController = TextEditingController();
      _priceController = TextEditingController();
      _vendorController = TextEditingController();
      _warrantyController = TextEditingController();
      _dotCodeController = TextEditingController();
      _treadDepthController = TextEditingController();
      _notesController = TextEditingController();
      _prefillOdometer();
    }
  }

  void _prefillOdometer() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
    if (v != null && v.currentOdometer > 0) {
      _installOdoController.text = v.currentOdometer.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _sizeController.dispose();
    _quantityController.dispose();
    _installDateController.dispose();
    _installOdoController.dispose();
    _priceController.dispose();
    _vendorController.dispose();
    _warrantyController.dispose();
    _dotCodeController.dispose();
    _treadDepthController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tireSet != null || Get.arguments is TireSetModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Tire Set' : 'Add Tire Set'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = _controller.activeVehicles;
          if (_selectedVehicleId.isEmpty && vehicles.isNotEmpty) {
            _selectedVehicleId = resolveDefaultVehicleId(
                  vehicles,
                  controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
                ) ??
                vehicles.first.id;
            _prefillOdometer();
          }
          final now = DateTime.now();
          return ListView(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 36),
            children: [
              if (vehicles.isEmpty)
                EmptyVehicleBanner(
                  message: 'No active vehicles found. Add a vehicle first.',
                  onVehicleAdded: () => _controller.loadVehicles(),
                ),

              FormSectionCard(
                title: 'Tire Specifications',
                icon: Icons.tire_repair_rounded,
                iconColor: AppColors.fuel,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    isRequired: true,
                    value: _selectedVehicleId.isNotEmpty ? _selectedVehicleId : null,
                    items: vehicles
                        .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                        .toList(),
                    validator: (v) => (v == null || v.isEmpty) ? 'Please select a vehicle' : null,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedVehicleId = val;
                          _prefillOdometer();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Brand',
                          isRequired: true,
                          hint: 'e.g. OEM Tires, All-Season Brand',
                          controller: _brandController,
                          onChanged: (_) => setState(() {}),
                          validator: (val) => AppValidators.required(val, 'Brand'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Model',
                          isRequired: true,
                          hint: 'e.g. All-Season Pro, Touring GT',
                          controller: _modelController,
                          validator: (val) => AppValidators.required(val, 'Model'),
                        ),
                      ),
                    ],
                  ),
                  if (!isEditing)
                    QuickSuggestionChips(
                      options: ['OEM', 'All-Season', 'Touring', 'Performance', 'All-Terrain']
                          .map(
                            (b) => QuickChipOption(
                              label: b,
                              selected: _brandController.text.trim().toLowerCase() ==
                                  b.toLowerCase(),
                              onTap: () => setState(() => _brandController.text = b),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Tire Size',
                          isRequired: true,
                          hint: 'e.g. 225/45R17',
                          controller: _sizeController,
                          onChanged: (_) => setState(() {}),
                          validator: (val) => AppValidators.required(val, 'Tire size'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Tire Type',
                          isRequired: true,
                          value: _selectedTireType,
                          items: AppConstants.tireTypes
                              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedTireType = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (!isEditing)
                    QuickSuggestionChips(
                      options: ['205/55R16', '225/45R17', '225/65R17', '245/40R18', '265/70R17']
                          .map(
                            (sz) => QuickChipOption(
                              label: sz,
                              selected: _sizeController.text.trim().toUpperCase() == sz,
                              onTap: () => setState(() => _sizeController.text = sz),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  SmartDateField(
                    label: 'Install Date',
                    value: _installDate,
                    firstDate: DateTime(2000),
                    lastDate: now.add(const Duration(days: 30)),
                    isRequired: true,
                    quickDates: [
                      (label: 'Today', date: now),
                      (label: 'Yesterday', date: now.subtract(const Duration(days: 1))),
                    ],
                    onChanged: (picked) {
                      if (picked != null) {
                        setState(() {
                          _installDate = picked;
                          _installDateController.text = AppFormatters.date(picked);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Odometer (${AppFormatters.distanceUnit})',
                    isRequired: true,
                    hint: 'e.g. 45000',
                    controller: _installOdoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (val) =>
                        AppValidators.positiveNumber(val, 'Odometer', allowZero: true),
                  ),
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Status',
                    value: _status,
                    items: const [
                      DropdownMenuItem(value: 'Installed', child: Text('Installed (On car)')),
                      DropdownMenuItem(value: 'Stored', child: Text('Stored / Off-season')),
                      DropdownMenuItem(value: 'Retired', child: Text('Retired / Replaced')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _status = val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  shape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                    'Purchase, Position & Notes (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Configuration',
                            value: _selectedPosition,
                            items: const [
                              DropdownMenuItem(value: 'All 4 Tires', child: Text('All 4 Tires')),
                              DropdownMenuItem(value: 'Front Pair', child: Text('Front Pair')),
                              DropdownMenuItem(value: 'Rear Pair', child: Text('Rear Pair')),
                              DropdownMenuItem(value: 'Individual', child: Text('Individual')),
                              DropdownMenuItem(value: 'Spare Tire', child: Text('Spare Tire')),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedPosition = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Quantity',
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Purchase Price',
                            hint: '0.00',
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                              child: Text(
                                AppFormatters.currencySymbol,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Vendor / Shop',
                            hint: 'e.g. Local Tire Shop, Warehouse Club, Service Center',
                            controller: _vendorController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'DOT Date Code (WWYY)',
                            hint: 'e.g. 3224 (Week 32, 2024)',
                            controller: _dotCodeController,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Tread Depth (/32")',
                            hint: 'e.g. 10 (10/32")',
                            controller: _treadDepthController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Warranty Coverage',
                      hint: 'e.g. 60,000 mi treadwear',
                      controller: _warrantyController,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Tread depth, speed rating...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                    if (!isEditing) ...[
                      const SizedBox(height: 8),
                      Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Record Purchase in Expenses',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        value: _recordAsExpense,
                        onChanged: (val) => setState(() => _recordAsExpense = val),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Tire Set' : 'Save Tire Set',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveTireSet,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveTireSet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final odo = double.tryParse(_installOdoController.text.trim()) ?? 0.0;
    final price =
        _priceController.text.trim().isNotEmpty ? double.tryParse(_priceController.text.trim()) : null;
    final qty = int.tryParse(_quantityController.text.trim()) ?? 4;
    final name = '${_brandController.text.trim()} ${_modelController.text.trim()}';

    final set =
        widget.tireSet ?? (Get.arguments is TireSetModel ? Get.arguments as TireSetModel : null);

    final success = await _controller.saveTireSet(
      id: set?.id,
      vehicleId: _selectedVehicleId,
      setName: name,
      brand: _brandController.text,
      model: _modelController.text,
      tireType: _selectedTireType,
      tireSize: _sizeController.text,
      positionConfiguration: _selectedPosition,
      purchasePrice: price,
      installationDate: AppFormatters.dateToIso(_installDate),
      installationOdometer: odo,
      quantity: qty,
      vendor: _vendorController.text,
      warrantyDuration: _warrantyController.text,
      dotCode: _dotCodeController.text,
      treadDepth32nds: int.tryParse(_treadDepthController.text.trim()),
      notes: _notesController.text,
      status: _status,
      recordAsExpense: _recordAsExpense,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
