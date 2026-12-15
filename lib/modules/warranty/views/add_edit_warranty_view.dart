import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/warranty_model.dart';
import '../controllers/warranty_controller.dart';

class AddEditWarrantyView extends StatefulWidget {
  final VehicleWarrantyModel? warranty;

  const AddEditWarrantyView({super.key, this.warranty});

  @override
  State<AddEditWarrantyView> createState() => _AddEditWarrantyViewState();
}

class _AddEditWarrantyViewState extends State<AddEditWarrantyView> {
  final _formKey = GlobalKey<FormState>();
  final WarrantyController _controller = Get.find<WarrantyController>();

  late String _selectedVehicleId;
  late TextEditingController _nameCtrl;
  late TextEditingController _providerCtrl;
  late String _warrantyType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _refCtrl;
  late TextEditingController _startDateCtrl;
  late TextEditingController _expiryDateCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _mileageLimitCtrl;
  String _mileageUnit = 'Miles';
  late TextEditingController _currOdoCtrl;
  late TextEditingController _coverageCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Active';
  String? _docPath;
  bool _recordAsExpense = false;
  bool _isSaving = false;
  bool _nameManuallyEdited = false;
  bool _coverageManuallyEdited = false;
  VehicleWarrantyModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.warranty ?? (Get.arguments is VehicleWarrantyModel ? Get.arguments as VehicleWarrantyModel : null);
    final w = _editRec;
    _nameManuallyEdited = w != null;
    _coverageManuallyEdited = w != null;

    _selectedVehicleId = w?.vehicleId ??
        (resolveDefaultVehicleId(
              _controller.activeVehicles,
              controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
            ) ??
            '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _selectedVehicleId);
    if (w != null && !AppConstants.warrantyTypes.contains(w.warrantyType)) {
      _warrantyType = 'Other';
      _customTypeCtrl = TextEditingController(text: w.warrantyType);
    } else {
      _warrantyType = w?.warrantyType ?? AppConstants.warrantyTypes.first;
      _customTypeCtrl = TextEditingController();
    }
    _nameCtrl = TextEditingController(text: w?.warrantyName ?? _warrantyType);
    _providerCtrl = TextEditingController(text: w?.provider ?? '');
    _refCtrl = TextEditingController(text: w?.referenceNumber ?? '');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: w?.startDate ?? AppFormatters.dateToIso(now));
    _expiryDateCtrl = TextEditingController(
      text: w?.expiryDate ?? AppFormatters.dateToIso(DateTime(now.year + 3, now.month, now.day)),
    );
    _durationCtrl = TextEditingController(text: w?.duration ?? '3 Years');
    _mileageLimitCtrl = TextEditingController(text: w?.mileageLimit?.toStringAsFixed(0) ?? '');
    _mileageUnit = w?.mileageLimitUnit ?? (AppFormatters.distanceUnit == 'km' ? 'Kilometers' : 'Miles');
    final odoVal = w?.currentOdometer ?? veh?.currentOdometer ?? 0;
    _currOdoCtrl = TextEditingController(text: odoVal > 0 ? odoVal.toStringAsFixed(0) : '');
    _coverageCtrl = TextEditingController(
      text: w?.coverageDescription ?? _defaultCoverageForType(_warrantyType),
    );
    _costCtrl = TextEditingController(text: w?.cost != null ? w!.cost!.toStringAsFixed(2) : '');
    _notesCtrl = TextEditingController(text: w?.notes ?? '');
    _status = w?.status ?? 'Active';
    _docPath = w?.documentPath;
    _recordAsExpense = w?.expenseId != null;
  }

  String _defaultCoverageForType(String type) {
    switch (type) {
      case 'Powertrain Warranty':
        return 'Engine, transmission, and drivetrain components';
      case 'Federal Emissions Warranty':
        return 'Catalytic converter, ECU, and federal emissions components';
      case 'CARB / EV Battery Warranty':
        return 'High-voltage battery pack and electric drive unit';
      case 'Bumper-to-Bumper Warranty':
        return 'Comprehensive factory mechanical and electrical coverage';
      default:
        return '$type vehicle coverage';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _providerCtrl.dispose();
    _customTypeCtrl.dispose();
    _refCtrl.dispose();
    _startDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    _durationCtrl.dispose();
    _mileageLimitCtrl.dispose();
    _currOdoCtrl.dispose();
    _coverageCtrl.dispose();
    _costCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      _nameCtrl.text = _warrantyType;
    }
    if (_coverageCtrl.text.trim().isEmpty) {
      _coverageCtrl.text = _defaultCoverageForType(_warrantyType);
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final effectiveType = (_warrantyType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _warrantyType;

    final model = VehicleWarrantyModel(
      id: _editRec?.id ?? IdGenerator.generate('war'),
      vehicleId: _selectedVehicleId,
      warrantyName: _nameCtrl.text.trim(),
      provider: _providerCtrl.text.trim(),
      warrantyType: effectiveType,
      referenceNumber: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
      startDate: _startDateCtrl.text.trim(),
      expiryDate: _expiryDateCtrl.text.trim(),
      duration: _durationCtrl.text.trim(),
      mileageLimit: double.tryParse(_mileageLimitCtrl.text.trim()),
      mileageLimitUnit: _mileageLimitCtrl.text.trim().isNotEmpty ? _mileageUnit : null,
      currentOdometer: double.tryParse(_currOdoCtrl.text.trim()) ?? 0.0,
      coverageDescription: _coverageCtrl.text.trim(),
      cost: double.tryParse(_costCtrl.text.trim()),
      documentPath: _docPath,
      status: _status,
      reminderId: _editRec?.reminderId,
      expenseId: _editRec?.expenseId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveWarranty(model, isEdit: _editRec != null, recordAsExpense: _recordAsExpense);
    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editRec != null;
    final vehicles = _controller.activeVehicles.isNotEmpty
        ? _controller.activeVehicles
        : _controller.allVehicles;
    final dropdownVehicles = vehicles.any((v) => v.id == _selectedVehicleId) || _selectedVehicleId.isEmpty
        ? vehicles
        : [
            ...vehicles,
            ..._controller.allVehicles.where((v) => v.id == _selectedVehicleId),
          ];
    final hasOptionalExtras = isEdit ||
        _refCtrl.text.isNotEmpty ||
        _costCtrl.text.isNotEmpty ||
        _docPath != null ||
        _notesCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Warranty' : 'Add Warranty')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          children: [
            if (dropdownVehicles.isEmpty)
              EmptyVehicleBanner(
                message: 'Add an active vehicle first to save a warranty.',
                onVehicleAdded: () async {
                  await _controller.loadVehicles();
                  if (mounted && _controller.activeVehicles.isNotEmpty) {
                    setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                  }
                },
              ),
            FormSectionCard(
              title: 'Warranty Identity',
              icon: Icons.gpp_good_rounded,
              iconColor: AppColors.accent,
              children: [
                if (dropdownVehicles.isNotEmpty) ...[
                  CustomDropdown<String>(
                    label: 'Vehicle *',
                    value: dropdownVehicles.any((v) => v.id == _selectedVehicleId)
                        ? _selectedVehicleId
                        : dropdownVehicles.first.id,
                    items: dropdownVehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVehicleId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomDropdown<String>(
                  label: 'Warranty Type',
                  isRequired: true,
                  value: _warrantyType,
                  items: AppConstants.warrantyTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _warrantyType = v;
                        if (!_nameManuallyEdited || _nameCtrl.text.trim().isEmpty) {
                          _nameCtrl.text = v;
                        }
                        if (!_coverageManuallyEdited || _coverageCtrl.text.trim().isEmpty) {
                          _coverageCtrl.text = _defaultCoverageForType(v);
                        }
                        if (_editRec == null) {
                          final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                          if (v == 'Federal Emissions Warranty') {
                            _durationCtrl.text = '8 Years';
                            _mileageLimitCtrl.text = '80000';
                            _expiryDateCtrl.text = AppFormatters.dateToIso(DateTime(start.year + 8, start.month, start.day));
                          } else if (v == 'CARB / EV Battery Warranty') {
                            _durationCtrl.text = '8 Years';
                            _mileageLimitCtrl.text = '100000';
                            _expiryDateCtrl.text = AppFormatters.dateToIso(DateTime(start.year + 8, start.month, start.day));
                          } else if (v == 'Powertrain Warranty') {
                            _durationCtrl.text = '5 Years';
                            _mileageLimitCtrl.text = '60000';
                            _expiryDateCtrl.text = AppFormatters.dateToIso(DateTime(start.year + 5, start.month, start.day));
                          } else if (v == 'Bumper-to-Bumper Warranty') {
                            _durationCtrl.text = '3 Years';
                            _mileageLimitCtrl.text = '36000';
                            _expiryDateCtrl.text = AppFormatters.dateToIso(DateTime(start.year + 3, start.month, start.day));
                          }
                        }
                      });
                    }
                  },
                ),
                if (_warrantyType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Warranty Name',
                  isRequired: true,
                  hint: 'Auto-fills from type or customize',
                  controller: _nameCtrl,
                  onChanged: (v) => _nameManuallyEdited = v.trim().isNotEmpty,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Warranty Provider',
                  isRequired: true,
                  hint: 'e.g. Manufacturer OEM, Dealer Extended, Service Plan',
                  controller: _providerCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Term Dates & Coverage',
              icon: Icons.verified_outlined,
              iconColor: AppColors.success,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SmartDateField(
                        label: 'Start Date',
                        isoController: _startDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2060),
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SmartDateField(
                        label: 'Expiry Date',
                        isoController: _expiryDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2060),
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                QuickSuggestionChips(
                  options: [
                    (years: 3, miles: 36000),
                    (years: 5, miles: 60000),
                    (years: 8, miles: 80000),
                    (years: 8, miles: 100000),
                  ].map((p) {
                    return QuickChipOption(
                      label: '${p.years} Yr / ${p.miles ~/ 1000}k',
                      selected: _durationCtrl.text.trim() == '${p.years} Years' &&
                          _mileageLimitCtrl.text.trim() == '${p.miles}',
                      onTap: () {
                        final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _durationCtrl.text = '${p.years} Years';
                          _mileageLimitCtrl.text = '${p.miles}';
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(start.year + p.years, start.month, start.day),
                          );
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Duration',
                        isRequired: true,
                        controller: _durationCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Mileage Limit (${_mileageUnit == 'Kilometers' ? 'km' : 'mi'})',
                        hint: 'e.g. 60000',
                        controller: _mileageLimitCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Mileage limit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Coverage Description',
                  isRequired: true,
                  controller: _coverageCtrl,
                  maxLines: 2,
                  onChanged: (v) => _coverageManuallyEdited = v.trim().isNotEmpty,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            OptionalFormSection(
              title: 'Cost, Odometer & Document (Optional)',
              subtitle: 'Reference #, status, cost, current odometer & PDF',
              icon: Icons.tune_rounded,
              iconColor: AppColors.accent,
              initiallyExpanded: hasOptionalExtras,
              children: [
                Row(
                  children: [
                    Expanded(child: CustomTextField(label: 'Reference Number', controller: _refCtrl)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: AppConstants.warrantyStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Current Odometer (${AppFormatters.distanceUnit})',
                        hint: '0',
                        controller: _currOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Odometer'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Mileage Unit',
                        value: _mileageUnit,
                        items: const [
                          DropdownMenuItem(value: 'Miles', child: Text('Miles')),
                          DropdownMenuItem(value: 'Kilometers', child: Text('Kilometers')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _mileageUnit = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Warranty Cost (${AppFormatters.currencySymbol})',
                  hint: '0.00',
                  controller: _costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => AppValidators.optionalPositiveNumber(v, 'Cost'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Record Warranty Cost as Expense', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _recordAsExpense,
                  onChanged: (v) => setState(() => _recordAsExpense = v),
                ),
                AttachmentPickerWidget(
                  label: 'Warranty Document',
                  filePath: _docPath,
                  prefix: 'war',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Warranty' : 'Save Warranty',
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
