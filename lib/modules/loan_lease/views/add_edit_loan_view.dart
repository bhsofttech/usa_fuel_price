import 'dart:math' as math;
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
  bool _monthlyManuallyEdited = false;
  bool _endDateManuallyEdited = false;
  VehicleLoanModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.loan ?? (Get.arguments is VehicleLoanModel ? Get.arguments as VehicleLoanModel : null);
    final l = _editRec;
    _monthlyManuallyEdited = l != null;
    _endDateManuallyEdited = l != null;

    _selectedVehicleId = l?.vehicleId ??
        (resolveDefaultVehicleId(
              _controller.activeVehicles,
              controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
            ) ??
            '');
    _lenderCtrl = TextEditingController(text: l?.lenderName ?? '');
    _refCtrl = TextEditingController(text: l?.accountReference ?? '');
    _principalCtrl = TextEditingController(text: l != null ? l.principalAmount.toStringAsFixed(2) : '');
    _downPayCtrl = TextEditingController(text: l != null && l.downPayment > 0 ? l.downPayment.toStringAsFixed(2) : '');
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

  void _recalculateMonthlyPayment({bool force = false}) {
    if (_monthlyManuallyEdited && !force) return;
    final principal = double.tryParse(_principalCtrl.text.trim()) ?? 0.0;
    final down = double.tryParse(_downPayCtrl.text.trim()) ?? 0.0;
    final rawTerm = int.tryParse(_termCtrl.text.trim()) ?? 0;
    final months = _termUnit.toLowerCase().contains('year') ? rawTerm * 12 : rawTerm;
    final annualRate = double.tryParse(_rateCtrl.text.trim()) ?? 0.0;
    final financed = math.max(0.0, principal - down);
    if (financed <= 0 || months <= 0) return;

    final r = (annualRate / 100.0) / 12.0;
    final double monthly;
    if (r > 0) {
      final factor = math.pow(1 + r, months).toDouble();
      monthly = financed * r * factor / (factor - 1);
    } else {
      monthly = financed / months;
    }
    _monthlyPayCtrl.text = monthly.toStringAsFixed(2);
  }

  void _syncEndDateFromTerm() {
    if (_endDateManuallyEdited) return;
    final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
    final rawTerm = int.tryParse(_termCtrl.text.trim()) ?? 60;
    if (rawTerm <= 0) return;
    final months = _termUnit.toLowerCase().contains('year') ? rawTerm * 12 : rawTerm;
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
    final hasOptionalExtras = isEdit ||
        _refCtrl.text.isNotEmpty ||
        _manualBalCtrl.text.isNotEmpty ||
        _feesCtrl.text.isNotEmpty ||
        _docPath != null ||
        _notesCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Vehicle Loan' : 'Add Vehicle Loan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          children: [
            if (dropdownVehicles.isEmpty)
              EmptyVehicleBanner(
                message: 'Add an active vehicle first to save a loan.',
                onVehicleAdded: () async {
                  await _controller.loadVehicles();
                  if (mounted && _controller.activeVehicles.isNotEmpty) {
                    setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                  }
                },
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
                  label: 'Loan Provider / Lender',
                  isRequired: true,
                  hint: 'e.g. Credit Union, Auto Bank, Captive Finance',
                  controller: _lenderCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Principal (${AppFormatters.currencySymbol})',
                        isRequired: true,
                        hint: 'e.g. 28000',
                        controller: _principalCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() => _recalculateMonthlyPayment()),
                        validator: (v) => AppValidators.positiveNumber(v, 'Principal amount'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Down Payment (${AppFormatters.currencySymbol})',
                        hint: '0.00',
                        controller: _downPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() => _recalculateMonthlyPayment()),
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
                        label: 'Loan Term',
                        isRequired: true,
                        controller: _termCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {
                          _syncEndDateFromTerm();
                          _recalculateMonthlyPayment();
                        }),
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
                          if (v != null) {
                            setState(() {
                              _termUnit = v;
                              _syncEndDateFromTerm();
                              _recalculateMonthlyPayment();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                QuickSuggestionChips(
                  options: [36, 48, 60, 72, 84]
                      .map(
                        (m) => QuickChipOption(
                          label: '$m Mo',
                          selected: _termUnit == 'Months' && _termCtrl.text.trim() == '$m',
                          onTap: () => setState(() {
                            _termUnit = 'Months';
                            _termCtrl.text = '$m';
                            _syncEndDateFromTerm();
                            _recalculateMonthlyPayment();
                          }),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Interest Rate (%)',
                        controller: _rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() => _recalculateMonthlyPayment()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Monthly Payment (${AppFormatters.currencySymbol})',
                        isRequired: true,
                        hint: 'Auto-calculated',
                        controller: _monthlyPayCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (v) => _monthlyManuallyEdited = v.trim().isNotEmpty,
                        validator: (v) => AppValidators.positiveNumber(v, 'Monthly payment'),
                      ),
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
                  title: const Text('Monthly Payment Reminder', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  value: _enableReminder,
                  onChanged: (v) => setState(() => _enableReminder = v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OptionalFormSection(
              title: 'Schedule, Balance & Document (Optional)',
              subtitle: 'Account ref, due day, remaining balance, fees & notes',
              icon: Icons.calendar_month_outlined,
              iconColor: AppColors.accentIndigo,
              initiallyExpanded: hasOptionalExtras,
              children: [
                CustomTextField(label: 'Loan Account Reference', controller: _refCtrl),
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
                  label: 'Loan Document',
                  filePath: _docPath,
                  prefix: 'loan',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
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
