import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/registration_document_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/registration_document_controller.dart';

class AddEditRegistrationView extends StatefulWidget {
  final VehicleRegistrationModel? registration;

  const AddEditRegistrationView({super.key, this.registration});

  @override
  State<AddEditRegistrationView> createState() => _AddEditRegistrationViewState();
}

class _AddEditRegistrationViewState extends State<AddEditRegistrationView> {
  final _formKey = GlobalKey<FormState>();
  final RegistrationDocumentController _controller = Get.find<RegistrationDocumentController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _selectedVehicleId;
  late TextEditingController _regNumberCtrl;
  late String _regType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _issueDateCtrl;
  late TextEditingController _expiryDateCtrl;
  late TextEditingController _authorityCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _paymentDateCtrl;
  late TextEditingController _reminderDaysCtrl;
  late TextEditingController _notesCtrl;

  String? _docPath;
  String? _pmId;
  String? _pmName;
  String _status = 'Active';
  bool _recordAsExpense = true;
  bool _enableReminder = true;
  bool _isSaving = false;
  List<PaymentMethodModel> _paymentMethods = [];
  VehicleRegistrationModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.registration ??
        (Get.arguments is VehicleRegistrationModel ? Get.arguments as VehicleRegistrationModel : null);
    final r = _editRec;

    _selectedVehicleId = r?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _regNumberCtrl = TextEditingController(text: r?.registrationNumber ?? '');

    if (r != null && !AppConstants.registrationTypes.contains(r.registrationType)) {
      _regType = 'Other';
      _customTypeCtrl = TextEditingController(text: r.registrationType);
    } else {
      _regType = r?.registrationType ?? AppConstants.registrationTypes.first;
      _customTypeCtrl = TextEditingController();
    }

    final now = DateTime.now();
    _issueDateCtrl = TextEditingController(text: r?.issueDate ?? AppFormatters.dateToIso(now));
    _expiryDateCtrl = TextEditingController(
      text: r?.expiryDate ?? AppFormatters.dateToIso(DateTime(now.year + 1, now.month, now.day)),
    );
    _authorityCtrl = TextEditingController(text: r?.authority ?? '');
    _locationCtrl = TextEditingController(text: r?.location ?? '');
    _costCtrl = TextEditingController(text: r?.renewalCost?.toStringAsFixed(2) ?? '');
    _paymentDateCtrl = TextEditingController(text: r?.paymentDate ?? AppFormatters.dateToIso(now));
    _reminderDaysCtrl = TextEditingController(text: (r?.reminderDaysBefore ?? 30).toString());
    _notesCtrl = TextEditingController(text: r?.notes ?? '');
    _docPath = r?.documentPath;
    _pmId = r?.paymentMethodId;
    _pmName = r?.paymentMethodName;
    _status = r?.status ?? 'Active';
    _recordAsExpense = r == null || r.expenseId != null;
    _enableReminder = r == null || r.reminderId != null;
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final list = await _paymentRepo.getAllPaymentMethods();
    if (mounted) {
      setState(() {
        _paymentMethods = list;
        if (_editRec == null && _pmId == null && list.isNotEmpty) {
          final def = list.firstWhereOrNull((e) => e.isDefault) ?? list.first;
          _pmId = def.id;
          _pmName = def.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _regNumberCtrl.dispose();
    _customTypeCtrl.dispose();
    _issueDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    _authorityCtrl.dispose();
    _locationCtrl.dispose();
    _costCtrl.dispose();
    _paymentDateCtrl.dispose();
    _reminderDaysCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final initial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      setState(() => ctrl.text = AppFormatters.dateToIso(picked));
    }
  }

  Future<void> _save() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final now = DateTime.now().toIso8601String();
    final effectiveType = (_regType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _regType;

    final model = VehicleRegistrationModel(
      id: _editRec?.id ?? IdGenerator.generate('reg'),
      vehicleId: _selectedVehicleId,
      registrationNumber: _regNumberCtrl.text.trim(),
      registrationType: effectiveType,
      issueDate: _issueDateCtrl.text.trim(),
      expiryDate: _expiryDateCtrl.text.trim(),
      authority: _authorityCtrl.text.trim().isEmpty ? null : _authorityCtrl.text.trim(),
      location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
      renewalCost: double.tryParse(_costCtrl.text.trim()),
      paymentDate: _paymentDateCtrl.text.trim().isEmpty ? null : _paymentDateCtrl.text.trim(),
      paymentMethodId: _pmId,
      paymentMethodName: _pmName,
      documentPath: _docPath,
      status: _status,
      reminderDaysBefore: int.tryParse(_reminderDaysCtrl.text.trim()) ?? 30,
      reminderId: _editRec?.reminderId,
      expenseId: _editRec?.expenseId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveRegistration(
      model,
      isEdit: _editRec != null,
      recordAsExpense: _recordAsExpense,
      enableReminder: _enableReminder,
    );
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
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Registration' : 'Add Registration'),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Registration',
                  message: 'Delete registration ${_editRec!.registrationNumber}?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deleteRegistration(_editRec!.id)) Get.back();
                  },
                );
              },
            ),
        ],
      ),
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
                      child: Text('Add an active vehicle first to save registration details.', style: TextStyle(fontSize: 13)),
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
              title: 'Registration Details',
              icon: Icons.badge_outlined,
              iconColor: AppColors.accent,
              children: [
                if (dropdownVehicles.isNotEmpty) ...[
                  CustomDropdown<String>(
                    label: 'Vehicle *',
                    value: dropdownVehicles.any((v) => v.id == _selectedVehicleId)
                        ? _selectedVehicleId
                        : dropdownVehicles.first.id,
                    items: dropdownVehicles
                        .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVehicleId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomTextField(
                  label: 'Registration / Tag Number *',
                  hint: 'e.g. Plate, Sticker, or Decal #',
                  controller: _regNumberCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Registration Type *',
                  value: _regType,
                  items: AppConstants.registrationTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _regType = v);
                  },
                ),
                if (_regType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Registration Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Issue Date *',
                        controller: _issueDateCtrl,
                        readOnly: true,
                        onTap: () => _pickDate(_issueDateCtrl),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Expiry Date *',
                        controller: _expiryDateCtrl,
                        readOnly: true,
                        onTap: () => _pickDate(_expiryDateCtrl),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('1-Year Renewal', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final issue = DateTime.tryParse(_issueDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(issue.year + 1, issue.month, issue.day),
                          );
                        });
                      },
                    ),
                    ActionChip(
                      label: const Text('2-Year (Biennial)', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final issue = DateTime.tryParse(_issueDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(issue.year + 2, issue.month, issue.day),
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'DMV / Authority (Optional)',
                        hint: 'e.g. CA DMV, TxDMV, NY DMV',
                        controller: _authorityCtrl,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'State / County (Optional)',
                        hint: 'e.g. CA / Los Angeles',
                        controller: _locationCtrl,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Renewal Cost, Reminder & File',
              icon: Icons.payments_outlined,
              iconColor: AppColors.success,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Renewal Cost (${AppFormatters.currencySymbol})',
                        controller: _costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Renewal cost'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Payment Date',
                        controller: _paymentDateCtrl,
                        readOnly: true,
                        suffixIcon: _paymentDateCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                tooltip: 'Clear payment date',
                                onPressed: () => setState(() => _paymentDateCtrl.clear()),
                              )
                            : null,
                        onTap: () => _pickDate(_paymentDateCtrl),
                      ),
                    ),
                  ],
                ),
                if (_paymentMethods.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Payment Method',
                    value: _paymentMethods.any((pm) => pm.id == _pmId) ? _pmId : null,
                    items: [
                      const DropdownMenuItem<String>(value: null, child: Text('None')),
                      ..._paymentMethods
                          .map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name))),
                    ],
                    onChanged: (v) {
                      final m = v != null ? _paymentMethods.firstWhereOrNull((pm) => pm.id == v) : null;
                      setState(() {
                        _pmId = v;
                        _pmName = m?.name;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Registration Status',
                  value: _status,
                  items: AppConstants.registrationStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _recordAsExpense,
                  onChanged: (v) => setState(() => _recordAsExpense = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Renewal Reminder', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _enableReminder,
                  onChanged: (v) => setState(() => _enableReminder = v),
                ),
                if (_enableReminder)
                  CustomTextField(
                    label: 'Remind Days Before Expiry',
                    controller: _reminderDaysCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (!_enableReminder) return null;
                      final d = int.tryParse(v?.trim() ?? '');
                      if (d == null || d <= 0) return 'Enter valid positive days';
                      return null;
                    },
                  ),
                const SizedBox(height: 12),
                AttachmentPickerWidget(
                  label: 'Registration Document',
                  filePath: _docPath,
                  prefix: 'reg',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Registration' : 'Save Registration',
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
