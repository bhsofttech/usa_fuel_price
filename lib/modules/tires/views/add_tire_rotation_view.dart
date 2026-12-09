import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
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

class AddTireRotationView extends StatefulWidget {
  final TireSetModel? tireSet;

  const AddTireRotationView({super.key, this.tireSet});

  @override
  State<AddTireRotationView> createState() => _AddTireRotationViewState();
}

class _AddTireRotationViewState extends State<AddTireRotationView> {
  final _formKey = GlobalKey<FormState>();
  final TireController _controller = Get.find<TireController>();

  late String _selectedVehicleId;
  String? _selectedTireSetId;
  late TextEditingController _dateController;
  late TextEditingController _odoController;
  late String _selectedPattern;
  late TextEditingController _shopController;
  late TextEditingController _costController;
  late TextEditingController _notesController;
  bool _recordAsExpense = true;
  DateTime _rotationDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final set =
        widget.tireSet ?? (Get.arguments is TireSetModel ? Get.arguments as TireSetModel : null);

    if (set != null) {
      _selectedVehicleId = set.vehicleId;
      _selectedTireSetId = set.id;
    } else {
      _selectedVehicleId = _controller.activeVehicles.isNotEmpty
          ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ??
              _controller.activeVehicles.first.id)
          : '';
      final setsForV = _controller.tireSets.where((s) => s.vehicleId == _selectedVehicleId).toList();
      _selectedTireSetId = setsForV.isNotEmpty ? setsForV.first.id : null;
    }

    _dateController = TextEditingController(text: AppFormatters.date(_rotationDate));
    _odoController = TextEditingController();
    _selectedPattern = AppConstants.tireRotationPatterns.first;
    _shopController = TextEditingController();
    _costController = TextEditingController(text: '0.00');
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
    _shopController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Tire Rotation'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = _controller.activeVehicles;
          if (_selectedVehicleId.isEmpty && vehicles.isNotEmpty) {
            _selectedVehicleId =
                vehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? vehicles.first.id;
          }
          final availableSets =
              _controller.tireSets.where((s) => s.vehicleId == _selectedVehicleId).toList();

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
                title: 'Vehicle & Tire Set',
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
                          final sets = _controller.tireSets.where((s) => s.vehicleId == val).toList();
                          _selectedTireSetId = sets.isNotEmpty ? sets.first.id : null;
                          _prefillOdometer();
                        });
                      }
                    },
                  ),
                  if (availableSets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    CustomDropdown<String>(
                      label: 'Tire Set',
                      value: _selectedTireSetId ?? availableSets.first.id,
                      items: availableSets
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text('${s.brand} ${s.model} (${s.tireSize})'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedTireSetId = val);
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'Rotation Pattern & Service',
                icon: Icons.sync_rounded,
                children: [
                  CustomDropdown<String>(
                    label: 'Rotation Pattern',
                    isRequired: true,
                    value: _selectedPattern,
                    items: AppConstants.tireRotationPatterns
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPattern = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Rotation Date',
                          isRequired: true,
                          controller: _dateController,
                          readOnly: true,
                          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _rotationDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _rotationDate = picked;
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
                          hint: 'e.g. 50000',
                          controller: _odoController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (val) =>
                              AppValidators.positiveNumber(val, 'Odometer', allowZero: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Service Shop',
                          hint: 'e.g. Local Tire Shop',
                          controller: _shopController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Rotation Cost',
                          hint: '0.00',
                          controller: _costController,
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
                padding: const EdgeInsets.all(16),
                child: CustomTextField(
                  label: 'Notes (Optional)',
                  hint: 'Wheel balance check, alignment notes...',
                  controller: _notesController,
                  maxLines: 2,
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: 'Save Tire Rotation',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveRotation,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveRotation() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final odo = double.tryParse(_odoController.text.trim()) ?? 0.0;
    final cost = double.tryParse(_costController.text.trim()) ?? 0.0;

    final success = await _controller.saveRotation(
      vehicleId: _selectedVehicleId,
      tireSetId: _selectedTireSetId,
      rotationDate: AppFormatters.dateToIso(_rotationDate),
      odometer: odo,
      rotationType: _selectedPattern,
      serviceProvider: _shopController.text,
      rotationCost: cost,
      notes: _notesController.text,
      recordAsExpense: _recordAsExpense,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
