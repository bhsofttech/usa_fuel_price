import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/loan_lease_model.dart';
import '../../../routes/app_routes.dart';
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
  VehicleLeaseModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.lease ?? (Get.arguments is VehicleLeaseModel ? Get.arguments as VehicleLeaseModel : null);
    final l = _editRec;

    _selectedVehicleId = l?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _selectedVehicleId);
    _providerCtrl = TextEditingController(text: l?.leasingProvider ?? '');
    _refCtrl = TextEditingController(text: l?.leaseReference ?? '');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: l?.startDate ?? AppFormatters.dateToIso(now));
    _endDateCtrl = TextEditingController(
      text: l?.endDate ?? AppFormatters.dateToIso(DateTime(now.year + 3, now.month, now.day)),
    );
    _monthlyPayCtrl = TextEditingController(text: l != null ? l.monthlyPayment.toStringAsFixed(2) : '');
    _downPayCtrl = TextEditingController(text: l != null ? l.downPayment.toStringAsFixed(2) : '0.00');
    _termCtrl = TextEditingController(text: (l?.leaseTerm ?? 36).toString());
    _mileageLimitCtrl = TextEditingController(text: l != null ? l.mileageLimit.toStringAsFixed(0) : '36000');
    _mileageUnit = l?.mileageLimitUnit ?? (AppFormatters.distanceUnit == 'km' ? 'Kilometers' : 'Miles');
    _startOdoCtrl = TextEditingController(text: (l?.startOdometer ?? 0).toStringAsFixed(0));
    _currOdoCtrl = TextEditingController(text: (l?.currentOdometer ?? veh?.currentOdometer ?? 0).toStringAsFixed(0));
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

  Future<void> _pickDate(TextEditingController ctrl) async {
    final initial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2060),
    );
    if (picked != null) setState(() => ctrl.text = AppFormatters.dateToIso(picked));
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

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Vehicle Lease' : 'Add Vehicle Lease')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dropdownVehicles.isEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveTintBg(context, AppColors.warningLight, AppColors.warning),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_outlined, color: AppColors.warning, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Add an active vehicle first to save a lease.', style: TextStyle(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addVehicle);
                        await _controller.loadVehicles();
                        if (mounted && _controller.activeVehicles.isNotEmpty) {
                          setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                        }
                      },
                      child: const Text('Add Vehicle'),
                    ),
                  ],
                ),
              ),
            FormSectionCard(
              title: 'Lease Provider & Payment',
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
                  label: 'Leasing Provider *',
                  controller: _providerCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Lease Reference (Optional)', controller: _refCtrl),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Date *',
                        controller: _startDateCtrl,
                        readOnly: true,
                        onTap: () => _pickDate(_startDateCtrl),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'End Date *',
                        controller: _endDateCtrl,
                        readOnly: true,
                        onTap: () => _pickDate(_endDateCtrl),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Monthly Payment (${AppFormatters.currencySymbol}) *',
                        controller: _monthlyPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Monthly payment'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Down Payment (${AppFormatters.currencySymbol})',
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
                        label: 'Lease Term (Months) *',
                        controller: _termCtrl,
                        keyboardType: TextInputType.number,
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
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Mileage Allowance & Document',
              icon: Icons.speed_rounded,
              iconColor: AppColors.accent,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Mileage Limit *',
                        controller: _mileageLimitCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Mileage limit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Unit',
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
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Odometer',
                        controller: _startOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Current Odometer',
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
                  label: 'Residual / Buyout Price (${AppFormatters.currencySymbol}) (Optional)',
                  hint: 'e.g. 21500.00 (lease-end purchase option)',
                  controller: _residualCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => AppValidators.optionalPositiveNumber(v, 'Residual value'),
                ),
                const SizedBox(height: 12),
                AttachmentPickerWidget(
                  label: 'Lease Document (Optional)',
                  filePath: _docPath,
                  prefix: 'lease',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Payment & End Date Reminder', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _enableReminder,
                  onChanged: (v) => setState(() => _enableReminder = v),
                ),
                CustomTextField(label: 'Notes (Optional)', controller: _notesCtrl, maxLines: 2),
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
