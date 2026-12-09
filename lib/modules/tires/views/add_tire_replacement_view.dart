import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/tire_set_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/tire_controller.dart';

class AddTireReplacementView extends StatefulWidget {
  final TireSetModel? oldTireSet;

  const AddTireReplacementView({super.key, this.oldTireSet});

  @override
  State<AddTireReplacementView> createState() => _AddTireReplacementViewState();
}

class _AddTireReplacementViewState extends State<AddTireReplacementView> {
  final _formKey = GlobalKey<FormState>();
  final TireController _controller = Get.find<TireController>();

  late String _selectedVehicleId;
  String? _selectedOldSetId;
  late TextEditingController _dateController;
  late TextEditingController _odoController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _sizeController;
  late TextEditingController _quantityController;
  late TextEditingController _tirePriceController;
  late TextEditingController _installCostController;
  late TextEditingController _vendorController;
  late TextEditingController _warrantyController;
  late TextEditingController _notesController;

  bool _archiveOldSet = true;
  bool _recordAsExpense = true;
  DateTime _replacementDate = DateTime.now();
  bool _isSaving = false;

  double get _totalCost {
    final price = double.tryParse(_tirePriceController.text.trim()) ?? 0.0;
    final install = double.tryParse(_installCostController.text.trim()) ?? 0.0;
    return price + install;
  }

  @override
  void initState() {
    super.initState();
    final oldSet =
        widget.oldTireSet ?? (Get.arguments is TireSetModel ? Get.arguments as TireSetModel : null);

    if (oldSet != null) {
      _selectedVehicleId = oldSet.vehicleId;
      _selectedOldSetId = oldSet.id;
    } else {
      _selectedVehicleId = _controller.activeVehicles.isNotEmpty
          ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ??
              _controller.activeVehicles.first.id)
          : '';
      final setsForV = _controller.tireSets
          .where((s) => s.vehicleId == _selectedVehicleId && s.status == 'Installed')
          .toList();
      _selectedOldSetId = setsForV.isNotEmpty ? setsForV.first.id : null;
    }

    _dateController = TextEditingController(text: AppFormatters.date(_replacementDate));
    _odoController = TextEditingController();
    _brandController = TextEditingController();
    _modelController = TextEditingController();
    _sizeController = TextEditingController(text: oldSet?.tireSize ?? '');
    _quantityController = TextEditingController(text: '4');
    _tirePriceController = TextEditingController();
    _installCostController = TextEditingController(text: '0.00');
    _vendorController = TextEditingController();
    _warrantyController = TextEditingController();
    _notesController = TextEditingController();

    _prefillOdometer();
  }

  void _prefillOdometer() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
    if (v != null && v.currentOdometer > 0) {
      _odoController.text = v.currentOdometer.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _odoController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _sizeController.dispose();
    _quantityController.dispose();
    _tirePriceController.dispose();
    _installCostController.dispose();
    _vendorController.dispose();
    _warrantyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Tire Replacement'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = _controller.activeVehicles;
          if (_selectedVehicleId.isEmpty && vehicles.isNotEmpty) {
            _selectedVehicleId =
                vehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? vehicles.first.id;
          }
          final oldSets = _controller.tireSets
              .where((s) => s.vehicleId == _selectedVehicleId && s.status != 'Retired')
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
            children: [
              if (vehicles.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.warning),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'No active vehicles found. Add a vehicle first.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.toNamed(AppRoutes.addVehicle),
                        child: const Text('Add Vehicle'),
                      ),
                    ],
                  ),
                ),
              ],

              FormSectionCard(
                title: 'Vehicle & Replaced Tires',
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
                          final sets = _controller.tireSets
                              .where((s) => s.vehicleId == val && s.status != 'Retired')
                              .toList();
                          _selectedOldSetId = sets.isNotEmpty ? sets.first.id : null;
                          _prefillOdometer();
                        });
                      }
                    },
                  ),
                  if (oldSets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    CustomDropdown<String>(
                      label: 'Tires Being Replaced',
                      value: _selectedOldSetId ?? oldSets.first.id,
                      items: oldSets
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text('${s.brand} ${s.model} (${s.tireSize})'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final old = oldSets.firstWhereOrNull((s) => s.id == val);
                          setState(() {
                            _selectedOldSetId = val;
                            if (old != null && _sizeController.text.isEmpty) {
                              _sizeController.text = old.tireSize;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Mark Old Set as Retired',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      value: _archiveOldSet,
                      onChanged: (val) => setState(() => _archiveOldSet = val),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'New Tire Details',
                icon: Icons.swap_horiz_rounded,
                iconColor: AppColors.warning,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'New Brand',
                          isRequired: true,
                          hint: 'e.g. Tire Brand',
                          controller: _brandController,
                          validator: (val) => AppValidators.required(val, 'Brand'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'New Model',
                          isRequired: true,
                          hint: 'e.g. Performance Touring',
                          controller: _modelController,
                          validator: (val) => AppValidators.required(val, 'Model'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Size',
                          isRequired: true,
                          hint: 'e.g. 245/40R18',
                          controller: _sizeController,
                          validator: (val) => AppValidators.required(val, 'Size'),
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
                          label: 'Replacement Date',
                          isRequired: true,
                          controller: _dateController,
                          readOnly: true,
                          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _replacementDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _replacementDate = picked;
                                _dateController.text = AppFormatters.date(picked);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Odometer (${AppFormatters.distanceUnit})',
                          isRequired: true,
                          hint: 'e.g. 52000',
                          controller: _odoController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (val) =>
                              AppValidators.positiveNumber(val, 'Odometer', allowZero: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'Costs & Recording',
                subtitle: 'Total updates automatically: ${Formatters.currency(_totalCost)}',
                icon: Icons.payments_outlined,
                iconColor: AppColors.danger,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Tires Price',
                          isRequired: true,
                          hint: '0.00',
                          controller: _tirePriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setState(() {}),
                          validator: (val) =>
                              AppValidators.positiveNumber(val, 'Tires price', allowZero: true),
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
                          label: 'Mounting / Install',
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
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Record in Expenses',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    value: _recordAsExpense,
                    onChanged: (val) => setState(() => _recordAsExpense = val),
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
                    'Vendor, Warranty & Notes (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  children: [
                    CustomTextField(
                      label: 'Vendor / Shop',
                      hint: 'e.g. City Tire Center',
                      controller: _vendorController,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Warranty Coverage',
                      hint: 'e.g. Road hazard 3 yrs',
                      controller: _warrantyController,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Tread depth, disposal notes...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: 'Save Tire Replacement',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveReplacement,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveReplacement() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final odo = double.tryParse(_odoController.text.trim()) ?? 0.0;
    final qty = int.tryParse(_quantityController.text.trim()) ?? 4;
    final price = double.tryParse(_tirePriceController.text.trim()) ?? 0.0;
    final install = double.tryParse(_installCostController.text.trim()) ?? 0.0;

    final success = await _controller.saveReplacement(
      vehicleId: _selectedVehicleId,
      oldTireSetId: _selectedOldSetId,
      replacementDate: AppFormatters.dateToIso(_replacementDate),
      odometer: odo,
      brand: _brandController.text,
      model: _modelController.text,
      size: _sizeController.text,
      quantity: qty,
      tirePrice: price,
      installationCost: install,
      vendor: _vendorController.text,
      warranty: _warrantyController.text,
      notes: _notesController.text,
      recordAsExpense: _recordAsExpense,
      archiveOldSet: _archiveOldSet,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
