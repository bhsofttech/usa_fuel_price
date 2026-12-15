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
import '../../../data/models/loan_lease_model.dart';
import '../controllers/loan_lease_controller.dart';

class AddEditLeaseView extends StatefulWidget {
  final VehicleLeaseModel? lease;

  const AddEditLeaseView({super.key, this.lease});

  @override
  State<AddEditLeaseView> createState() => _AddEditLeaseViewState();
}

class _AddEditLeaseViewState extends State<AddEditLeaseView> {
  final _formKey = GlobalKey<FormState>();
  final LoanLeaseController _controller = Get.find<LoanLeaseController>();

  late String _selectedVehicleId;
  late TextEditingController _providerCtrl;
  late TextEditingController _refCtrl;
  late TextEditingController _startDateCtrl;
  late TextEditingController _endDateCtrl;
  late TextEditingController _monthlyPayCtrl;
  late TextEditingController _downPayCtrl;
  late TextEditingController _termCtrl;
  late TextEditingController _mileageLimitCtrl;
  String _mileageUnit = 'Miles';
  late TextEditingController _startOdoCtrl;
  late TextEditingController _currOdoCtrl;
  late TextEditingController _excessRateCtrl;
  late TextEditingController _residualCtrl;
  late TextEditingController _dueDayCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Active';
  String? _docPath;
  bool _enableReminder = true;
  bool _isSaving = false;
  bool _endDateManuallyEdited = false;
  VehicleLeaseModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.lease ?? (Get.arguments is VehicleLeaseModel ? Get.arguments as VehicleLeaseModel : null);
    final l = _editRec;
    _endDateManuallyEdited = l != null;

    _selectedVehicleId = l?.vehicleId ??
        (resolveDefaultVehicleId(
              _controller.activeVehicles,
              controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
            ) ??
            '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _selectedVehicleId);
    _providerCtrl = TextEditingController(text: l?.leasingProvider ?? '');
    _refCtrl = TextEditingController(text: l?.leaseReference ?? '');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: l?.startDate ?? AppFormatters.dateToIso(now));
    _endDateCtrl = TextEditingController(
      text: l?.endDate ?? AppFormatters.dateToIso(DateTime(now.year + 3, now.month, now.day)),
    );
    _monthlyPayCtrl = TextEditingController(text: l != null ? l.monthlyPayment.toStringAsFixed(2) : '');
    _downPayCtrl = TextEditingController(text: l != null && l.downPayment > 0 ? l.downPayment.toStringAsFixed(2) : '');
    _termCtrl = TextEditingController(text: (l?.leaseTerm ?? 36).toString());
    _mileageLimitCtrl = TextEditingController(text: l != null ? l.mileageLimit.toStringAsFixed(0) : '36000');
    _mileageUnit = l?.mileageLimitUnit ?? (AppFormatters.distanceUnit == 'km' ? 'Kilometers' : 'Miles');
    final startOdo = l?.startOdometer ?? 0;
    final currOdo = l?.currentOdometer ?? veh?.currentOdometer ?? 0;
    _startOdoCtrl = TextEditingController(text: startOdo > 0 ? startOdo.toStringAsFixed(0) : '');
    _currOdoCtrl = TextEditingController(text: currOdo > 0 ? currOdo.toStringAsFixed(0) : '');
    _excessRateCtrl = TextEditingController(text: l?.excessMileageRate?.toStringAsFixed(2) ?? '0.25');
    _residualCtrl = TextEditingController(text: l?.residualValue != null ? l!.residualValue!.toStringAsFixed(2) : '');
    _dueDayCtrl = TextEditingController(text: (l?.paymentDueDay ?? 1).toString());
    _notesCtrl = TextEditingController(text: l?.notes ?? '');
    _status = l?.status ?? 'Active';
    _docPath = l?.documentPath;
    _enableReminder = l == null || l.reminderId != null;
  }

  @override
  void dispose() {
    _providerCtrl.dispose();
    _refCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    _monthlyPayCtrl.dispose();
    _downPayCtrl.dispose();
    _termCtrl.dispose();
    _mileageLimitCtrl.dispose();
    _startOdoCtrl.dispose();
    _currOdoCtrl.dispose();
    _excessRateCtrl.dispose();
    _residualCtrl.dispose();
    _dueDayCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncEndDateFromTerm() {
    if (_endDateManuallyEdited) return;
    final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
    final months = int.tryParse(_termCtrl.text.trim()) ?? 36;
    if (months <= 0) return;
    _endDateCtrl.text = AppFormatters.dateToIso(
      DateTime(start.year, start.month + months, start.day),
    );
  }

  Future<void> _save() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final model = VehicleLeaseModel(
      id: _editRec?.id ?? IdGenerator.generate('lease'),
      vehicleId: _selectedVehicleId,
      leasingProvider: _providerCtrl.text.trim(),
      leaseReference: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
      startDate: _startDateCtrl.text.trim(),
      endDate: _endDateCtrl.text.trim(),
      monthlyPayment: double.tryParse(_monthlyPayCtrl.text.trim()) ?? 0.0,
      downPayment: double.tryParse(_downPayCtrl.text.trim()) ?? 0.0,
      leaseTerm: int.tryParse(_termCtrl.text.trim()) ?? 36,
      mileageLimit: double.tryParse(_mileageLimitCtrl.text.trim()) ?? 36000,
      mileageLimitUnit: _mileageUnit,
      startOdometer: double.tryParse(_startOdoCtrl.text.trim()) ?? 0.0,
      currentOdometer: double.tryParse(_currOdoCtrl.text.trim()) ?? 0.0,
      excessMileageRate: double.tryParse(_excessRateCtrl.text.trim()),
      residualValue: double.tryParse(_residualCtrl.text.trim()),
      paymentDueDay: int.tryParse(_dueDayCtrl.text.trim()) ?? 1,
      status: _status,
      documentPath: _docPath,
      reminderId: _editRec?.reminderId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveLease(model, isEdit: _editRec != null, enableReminder: _enableReminder);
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
        _residualCtrl.text.isNotEmpty ||
        _docPath != null ||
        _notesCtrl.text.isNotEmpty;
    final termMonths = int.tryParse(_termCtrl.text.trim()) ?? 36;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Vehicle Lease' : 'Add Vehicle Lease')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          children: [
            if (dropdownVehicles.isEmpty)
              EmptyVehicleBanner(
                message: 'Add an active vehicle first to save a lease.',
                onVehicleAdded: () async {
                  await _controller.loadVehicles();
                  if (mounted && _controller.activeVehicles.isNotEmpty) {
                    setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                  }
                },
              ),
            FormSectionCard(
              title: 'Lease Provider & Terms',
              icon: Icons.assignment_rounded,
              iconColor: AppColors.accentIndigo,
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
                CustomTextField(
                  label: 'Leasing Provider',
                  isRequired: true,
                  hint: 'e.g. Auto Finance Co., Bank Lease, Credit Union',
                  controller: _providerCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Monthly Payment (${AppFormatters.currencySymbol})',
                        isRequired: true,
                        hint: '0.00',
                        controller: _monthlyPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Monthly payment'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Down / Cap Reduction (${AppFormatters.currencySymbol})',
                        hint: '0.00',
                        controller: _downPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Down payment'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Lease Term (Months)',
                        isRequired: true,
                        controller: _termCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() => _syncEndDateFromTerm()),
                        validator: (v) {
                          final t = int.tryParse(v?.trim() ?? '');
                          if (t == null || t <= 0) return 'Invalid term';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Total Mileage Limit',
                        isRequired: true,
                        controller: _mileageLimitCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => AppValidators.positiveNumber(v, 'Mileage limit'),
                      ),
                    ),
                  ],
                ),
                QuickSuggestionChips(
                  options: [
                    for (final m in [24, 36, 48])
                      QuickChipOption(
                        label: '$m Mo',
                        selected: _termCtrl.text.trim() == '$m',
                        onTap: () => setState(() {
                          _termCtrl.text = '$m';
                          _syncEndDateFromTerm();
                        }),
                      ),
                    for (final yrRate in [10000, 12000, 15000])
                      QuickChipOption(
                        label: '${yrRate ~/ 1000}k/yr',
                        selected: _mileageLimitCtrl.text.trim() ==
                            ((yrRate * termMonths) / 12).round().toString(),
                        onTap: () => setState(() {
                          final m = int.tryParse(_termCtrl.text.trim()) ?? 36;
                          _mileageLimitCtrl.text = ((yrRate * m) / 12).round().toString();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SmartDateField(
                        label: 'Start Date',
                        isoController: _startDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2060),
                        isRequired: true,
                        onChanged: (_) => _syncEndDateFromTerm(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SmartDateField(
                        label: 'End Date',
                        isoController: _endDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2060),
                        isRequired: true,
                        onChanged: (_) => _endDateManuallyEdited = true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Payment & End Date Reminder', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  value: _enableReminder,
                  onChanged: (v) => setState(() => _enableReminder = v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OptionalFormSection(
              title: 'Odometer, Excess Rate & Docs (Optional)',
              subtitle: 'Reference #, due day, odometer limits, residual & document',
              icon: Icons.speed_rounded,
              iconColor: AppColors.accent,
              initiallyExpanded: hasOptionalExtras,
              children: [
                Row(
                  children: [
                    Expanded(child: CustomTextField(label: 'Lease Reference', controller: _refCtrl)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Due Day (1-28)',
                        controller: _dueDayCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final d = int.tryParse(v.trim());
                          if (d == null || d < 1 || d > 28) return '1 - 28';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Odometer',
                        hint: '0',
                        controller: _startOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Current Odometer',
                        hint: '0',
                        controller: _currOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Excess Mileage Rate (${AppFormatters.currencySymbol})',
                        controller: _excessRateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Excess rate'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: AppConstants.leaseStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Residual / Buyout Price (${AppFormatters.currencySymbol})',
                  hint: 'e.g. 21500.00 (lease-end purchase option)',
                  controller: _residualCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => AppValidators.optionalPositiveNumber(v, 'Residual value'),
                ),
                const SizedBox(height: 12),
                AttachmentPickerWidget(
                  label: 'Lease Document',
                  filePath: _docPath,
                  prefix: 'lease',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Lease' : 'Save Lease',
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
