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

class AddEditLoanView extends StatefulWidget {
  final VehicleLoanModel? loan;

  const AddEditLoanView({super.key, this.loan});

  @override
  State<AddEditLoanView> createState() => _AddEditLoanViewState();
}

class _AddEditLoanViewState extends State<AddEditLoanView> {
  final _formKey = GlobalKey<FormState>();
  final LoanLeaseController _controller = Get.find<LoanLeaseController>();

  late String _selectedVehicleId;
  late TextEditingController _lenderCtrl;
  late TextEditingController _refCtrl;
  late TextEditingController _principalCtrl;
  late TextEditingController _downPayCtrl;
  late TextEditingController _startDateCtrl;
  late TextEditingController _termCtrl;
  late String _termUnit;
  late TextEditingController _rateCtrl;
  late TextEditingController _monthlyPayCtrl;
  late TextEditingController _dueDayCtrl;
  late TextEditingController _endDateCtrl;
  late TextEditingController _manualBalCtrl;
  late TextEditingController _feesCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Active';
  String? _docPath;
  bool _enableReminder = true;
  bool _isSaving = false;
  VehicleLoanModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.loan ?? (Get.arguments is VehicleLoanModel ? Get.arguments as VehicleLoanModel : null);
    final l = _editRec;

    _selectedVehicleId = l?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _lenderCtrl = TextEditingController(text: l?.lenderName ?? '');
    _refCtrl = TextEditingController(text: l?.accountReference ?? '');
    _principalCtrl = TextEditingController(text: l != null ? l.principalAmount.toStringAsFixed(2) : '');
    _downPayCtrl = TextEditingController(text: l != null ? l.downPayment.toStringAsFixed(2) : '0.00');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: l?.startDate ?? AppFormatters.dateToIso(now));
    _termCtrl = TextEditingController(text: (l?.loanTerm ?? 60).toString());
    _termUnit = l?.loanTermUnit ?? AppConstants.loanTermUnits.first;
    _rateCtrl = TextEditingController(text: l != null ? l.interestRate.toStringAsFixed(2) : '5.0');
    _monthlyPayCtrl = TextEditingController(text: l != null ? l.monthlyPayment.toStringAsFixed(2) : '');
    _dueDayCtrl = TextEditingController(text: (l?.paymentDueDay ?? 1).toString());
    _endDateCtrl = TextEditingController(
      text: l?.endDate ?? AppFormatters.dateToIso(DateTime(now.year + 5, now.month, now.day)),
    );
    _manualBalCtrl = TextEditingController(text: l?.manualRemainingBalance?.toStringAsFixed(2) ?? '');
    _feesCtrl = TextEditingController(text: l?.additionalFees?.toStringAsFixed(2) ?? '');
    _notesCtrl = TextEditingController(text: l?.notes ?? '');
    _status = l?.status ?? 'Active';
    _docPath = l?.documentPath;
    _enableReminder = l == null || l.reminderId != null;
  }

  @override
  void dispose() {
    _lenderCtrl.dispose();
    _refCtrl.dispose();
    _principalCtrl.dispose();
    _downPayCtrl.dispose();
    _startDateCtrl.dispose();
    _termCtrl.dispose();
    _rateCtrl.dispose();
    _monthlyPayCtrl.dispose();
    _dueDayCtrl.dispose();
    _endDateCtrl.dispose();
    _manualBalCtrl.dispose();
    _feesCtrl.dispose();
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
    final model = VehicleLoanModel(
      id: _editRec?.id ?? IdGenerator.generate('loan'),
      vehicleId: _selectedVehicleId,
      lenderName: _lenderCtrl.text.trim(),
      accountReference: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
      principalAmount: double.tryParse(_principalCtrl.text.trim()) ?? 0.0,
      downPayment: double.tryParse(_downPayCtrl.text.trim()) ?? 0.0,
      startDate: _startDateCtrl.text.trim(),
      loanTerm: int.tryParse(_termCtrl.text.trim()) ?? 60,
      loanTermUnit: _termUnit,
      interestRate: double.tryParse(_rateCtrl.text.trim()) ?? 0.0,
      monthlyPayment: double.tryParse(_monthlyPayCtrl.text.trim()) ?? 0.0,
      paymentDueDay: int.tryParse(_dueDayCtrl.text.trim()) ?? 1,
      endDate: _endDateCtrl.text.trim(),
      manualRemainingBalance: double.tryParse(_manualBalCtrl.text.trim()),
      status: _status,
      additionalFees: double.tryParse(_feesCtrl.text.trim()),
      documentPath: _docPath,
      reminderId: _editRec?.reminderId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveLoan(model, isEdit: _editRec != null, enableReminder: _enableReminder);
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
      appBar: AppBar(title: Text(isEdit ? 'Edit Vehicle Loan' : 'Add Vehicle Loan')),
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
                      child: Text('Add an active vehicle first to save a loan.', style: TextStyle(fontSize: 13)),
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
              title: 'Lender & Financing',
              icon: Icons.account_balance_rounded,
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
                CustomTextField(
                  label: 'Loan Provider / Lender *',
                  controller: _lenderCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Loan Account Reference (Optional)', controller: _refCtrl),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Principal Amount (${AppFormatters.currencySymbol}) *',
                        controller: _principalCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Principal amount'),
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
                        label: 'Loan Term *',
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
                      child: CustomDropdown<String>(
                        label: 'Unit',
                        value: _termUnit,
                        items: AppConstants.loanTermUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _termUnit = v);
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
                        label: 'Interest Rate (%)',
                        controller: _rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Monthly Payment (${AppFormatters.currencySymbol}) *',
                        controller: _monthlyPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Monthly payment'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Schedule, Balance & Document',
              icon: Icons.calendar_month_outlined,
              iconColor: AppColors.accentIndigo,
              children: [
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
                        label: 'Payment Due Day (1-28)',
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Loan Status',
                        value: _status,
                        items: AppConstants.loanStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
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
                        label: 'Manual Remaining Balance',
                        controller: _manualBalCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Additional Fees',
                        controller: _feesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AttachmentPickerWidget(
                  label: 'Loan Document (Optional)',
                  filePath: _docPath,
                  prefix: 'loan',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Monthly Payment Reminder', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _enableReminder,
                  onChanged: (v) => setState(() => _enableReminder = v),
                ),
                CustomTextField(label: 'Notes (Optional)', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Loan' : 'Save Loan',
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
