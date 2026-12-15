import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
import '../../../data/models/battery_record_model.dart';
import '../controllers/battery_controller.dart';

class AddEditBatteryView extends StatefulWidget {
  final BatteryRecordModel? battery;

  const AddEditBatteryView({super.key, this.battery});

  @override
  State<AddEditBatteryView> createState() => _AddEditBatteryViewState();
}

class _AddEditBatteryViewState extends State<AddEditBatteryView> {
  final _formKey = GlobalKey<FormState>();
  final BatteryController _controller = Get.find<BatteryController>();

  late String _selectedVehicleId;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late String _selectedBatteryType;
  late TextEditingController _ccaController;
  late TextEditingController _capacityController;
  late TextEditingController _voltageController;
  late TextEditingController _groupSizeController;
  late TextEditingController _serialController;
  late TextEditingController _installDateController;
  late TextEditingController _installOdoController;
  late TextEditingController _priceController;
  late TextEditingController _installCostController;
  late TextEditingController _vendorController;
  late TextEditingController _warrantyMonthsController;
  late TextEditingController _notesController;

  String _status = 'Installed';
  String? _receiptPath;
  bool _recordAsExpense = true;
  DateTime _installDate = DateTime.now();
  bool _isSaving = false;
  bool _expandOptional = false;

  double get _totalCost {
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final install = double.tryParse(_installCostController.text.trim()) ?? 0.0;
    return price + install;
  }

  @override
  void initState() {
    super.initState();
    final b =
        widget.battery ?? (Get.arguments is BatteryRecordModel ? Get.arguments as BatteryRecordModel : null);

    if (b != null) {
      _selectedVehicleId = b.vehicleId;
      _brandController = TextEditingController(text: b.brand);
      _modelController = TextEditingController(text: b.model);
      _selectedBatteryType = b.batteryType;
      _installDate = DateTime.tryParse(b.installationDate) ?? DateTime.now();
      _installDateController = TextEditingController(text: AppFormatters.date(_installDate));
      _installOdoController =
          TextEditingController(text: b.installationOdometer.toStringAsFixed(0));
      _priceController = TextEditingController(text: b.purchasePrice.toStringAsFixed(2));
      _installCostController = TextEditingController(
        text: b.installationCost > 0 ? b.installationCost.toStringAsFixed(2) : '',
      );
      _vendorController = TextEditingController(text: b.vendor ?? '');
      _notesController = TextEditingController(text: b.notes ?? '');
      _serialController = TextEditingController(text: b.serialNumber ?? '');
      _status = b.status;
      _receiptPath = b.receiptPath;
      _recordAsExpense = b.expenseId != null;

      _ccaController = TextEditingController();
      _capacityController = TextEditingController();
      _voltageController = TextEditingController(text: '12V');
      _groupSizeController = TextEditingController();
      if (b.specification != null && b.specification!.isNotEmpty) {
        final parts = b.specification!.split(' • ');
        for (final part in parts) {
          final trimmed = part.trim();
          if (trimmed.startsWith('CCA: ')) {
            _ccaController.text = trimmed.substring(5).trim();
          } else if (trimmed.startsWith('Group: ')) {
            _groupSizeController.text = trimmed.substring(7).trim();
          } else if (trimmed.endsWith('V')) {
            _voltageController.text = trimmed;
          } else if (trimmed.endsWith('Ah')) {
            _capacityController.text = trimmed.substring(0, trimmed.length - 2).trim();
          } else if (_groupSizeController.text.isEmpty) {
            _groupSizeController.text = trimmed;
          }
        }
      }

      _warrantyMonthsController = TextEditingController(
        text: b.warrantyDuration != null ? b.warrantyDuration!.replaceAll(RegExp(r'[^0-9]'), '') : '',
      );
      _expandOptional = (b.specification?.isNotEmpty ?? false) ||
          (b.serialNumber?.isNotEmpty ?? false) ||
          (b.vendor?.isNotEmpty ?? false) ||
          b.receiptPath != null ||
          (b.notes?.isNotEmpty ?? false);
    } else {
      _selectedVehicleId = resolveDefaultVehicleId(
            _controller.activeVehicles,
            controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
          ) ??
          '';
      _brandController = TextEditingController();
      _modelController = TextEditingController();
      _selectedBatteryType = AppConstants.batteryTypes.first;
      _ccaController = TextEditingController();
      _capacityController = TextEditingController();
      _voltageController = TextEditingController(text: '12V');
      _groupSizeController = TextEditingController();
      _serialController = TextEditingController();
      _installDateController = TextEditingController(text: AppFormatters.date(_installDate));
      _installOdoController = TextEditingController();
      _priceController = TextEditingController();
      _installCostController = TextEditingController();
      _vendorController = TextEditingController();
      _warrantyMonthsController = TextEditingController(text: '36');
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
    _ccaController.dispose();
    _capacityController.dispose();
    _voltageController.dispose();
    _groupSizeController.dispose();
    _serialController.dispose();
    _installDateController.dispose();
    _installOdoController.dispose();
    _priceController.dispose();
    _installCostController.dispose();
    _vendorController.dispose();
    _warrantyMonthsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.battery != null || Get.arguments is BatteryRecordModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Battery' : 'Add Battery'),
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
                title: 'Essential Info',
                icon: Icons.battery_charging_full_rounded,
                iconColor: AppColors.warning,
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
                          hint: 'e.g. OEM Battery, AGM Battery, Heavy-Duty',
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
                          hint: 'e.g. AGM-34, Model 34',
                          controller: _modelController,
                          validator: (val) => AppValidators.required(val, 'Model'),
                        ),
                      ),
                    ],
                  ),
                  if (!isEditing)
                    QuickSuggestionChips(
                      options: ['OEM', 'AGM Standard', 'Heavy-Duty', 'Performance', 'Deep-Cycle', 'Aftermarket']
                          .map(
                            (b) => QuickChipOption(
                              label: b,
                              selected:
                                  _brandController.text.trim().toLowerCase() == b.toLowerCase(),
                              onTap: () => setState(() => _brandController.text = b),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Battery Type',
                          isRequired: true,
                          value: _selectedBatteryType,
                          items: AppConstants.batteryTypes
                              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedBatteryType = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Status',
                          value: _status,
                          items: const [
                            DropdownMenuItem(value: 'Installed', child: Text('Installed')),
                            DropdownMenuItem(value: 'Replaced', child: Text('Replaced')),
                            DropdownMenuItem(value: 'Stored', child: Text('Stored')),
                            DropdownMenuItem(value: 'Testing Required', child: Text('Testing Required')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _status = val);
                          },
                        ),
                      ),
                    ],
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
                    hint: 'e.g. 48000',
                    controller: _installOdoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (val) =>
                        AppValidators.positiveNumber(val, 'Odometer', allowZero: true),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Battery Price',
                          hint: '0.00',
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setState(() {}),
                          validator: (val) => (val == null || val.trim().isEmpty)
                              ? null
                              : AppValidators.positiveNumber(val, 'Battery price', allowZero: true),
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
                          label: 'Warranty (Months)',
                          hint: 'e.g. 36',
                          controller: _warrantyMonthsController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  QuickSuggestionChips(
                    options: ['24', '36', '48', '60']
                        .map(
                          (m) => QuickChipOption(
                            label: '$m Mo Warranty',
                            selected: _warrantyMonthsController.text.trim() == m,
                            onTap: () => setState(() => _warrantyMonthsController.text = m),
                          ),
                        )
                        .toList(),
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: 10),
                    Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Also Record in Expenses',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      value: _recordAsExpense,
                      onChanged: (val) => setState(() => _recordAsExpense = val),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  initiallyExpanded: _expandOptional,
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
                    'More Specs, Receipt & Notes (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    'Total: ${Formatters.currency(_totalCost)}',
                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'CCA',
                            hint: 'e.g. 750',
                            controller: _ccaController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Group Size',
                            hint: 'e.g. Group 35',
                            controller: _groupSizeController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Voltage',
                            hint: 'e.g. 12V',
                            controller: _voltageController,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Capacity (Ah)',
                            hint: 'e.g. 70',
                            controller: _capacityController,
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
                            label: 'Labor / Core',
                            hint: '0.00',
                            controller: _installCostController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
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
                            label: 'Vendor / Store',
                            hint: 'e.g. Auto Parts Store',
                            controller: _vendorController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Serial Number',
                      hint: 'For warranty claims...',
                      controller: _serialController,
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(
                      label: 'Receipt Photo',
                      filePath: _receiptPath,
                      prefix: 'bat',
                      onChanged: (p) => setState(() => _receiptPath = p),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Resting voltage, testing results...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Battery' : 'Save Battery Record',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveBattery,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveBattery() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final odo = double.tryParse(_installOdoController.text.trim()) ?? 0.0;
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final installCost = double.tryParse(_installCostController.text.trim()) ?? 0.0;

    final specsParts = <String>[];
    if (_ccaController.text.trim().isNotEmpty) {
      specsParts.add('CCA: ${_ccaController.text.trim()}');
    }
    if (_groupSizeController.text.trim().isNotEmpty) {
      specsParts.add('Group: ${_groupSizeController.text.trim()}');
    }
    if (_voltageController.text.trim().isNotEmpty) {
      specsParts.add(_voltageController.text.trim());
    }
    if (_capacityController.text.trim().isNotEmpty) {
      specsParts.add('${_capacityController.text.trim()}Ah');
    }
    final specs = specsParts.isNotEmpty ? specsParts.join(' • ') : null;

    String? warrantyDuration;
    String? warrantyExpiryDate;
    final months = int.tryParse(_warrantyMonthsController.text.trim());
    if (months != null && months > 0) {
      warrantyDuration = '$months Months';
      final exp = DateTime(_installDate.year, _installDate.month + months, _installDate.day);
      warrantyExpiryDate = AppFormatters.dateToIso(exp);
    }

    final b =
        widget.battery ?? (Get.arguments is BatteryRecordModel ? Get.arguments as BatteryRecordModel : null);

    final success = await _controller.saveBatteryRecord(
      id: b?.id,
      vehicleId: _selectedVehicleId,
      brand: _brandController.text,
      model: _modelController.text,
      batteryType: _selectedBatteryType,
      specification: specs,
      serialNumber: _serialController.text,
      installationDate: AppFormatters.dateToIso(_installDate),
      installationOdometer: odo,
      purchasePrice: price,
      installationCost: installCost,
      vendor: _vendorController.text,
      warrantyDuration: warrantyDuration,
      warrantyExpiryDate: warrantyExpiryDate,
      status: _status,
      notes: _notesController.text,
      receiptPath: _receiptPath,
      recordAsExpense: _recordAsExpense,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
