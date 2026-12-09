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
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/insurance_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/insurance_controller.dart';

class AddEditInsuranceView extends StatefulWidget {
  final InsurancePolicyModel? policy;

  const AddEditInsuranceView({super.key, this.policy});

  @override
  State<AddEditInsuranceView> createState() => _AddEditInsuranceViewState();
}

class _AddEditInsuranceViewState extends State<AddEditInsuranceView> {
  final _formKey = GlobalKey<FormState>();
  final InsuranceController _controller = Get.find<InsuranceController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _selectedVehicleId;
  late TextEditingController _providerCtrl;
  late TextEditingController _policyNameCtrl;
  late TextEditingController _policyNumberCtrl;
  late String _insuranceType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _policyholderCtrl;
  late TextEditingController _startDateCtrl;
  late TextEditingController _expiryDateCtrl;
  late TextEditingController _premiumCtrl;
  late String _paymentFrequency;
  late TextEditingController _deductibleCtrl;
  late TextEditingController _compDeductibleCtrl;
  late TextEditingController _liabilityLimitsCtrl;
  late TextEditingController _coverageCtrl;
  late TextEditingController _agentNameCtrl;
  late TextEditingController _agentPhoneCtrl;
  late TextEditingController _agentEmailCtrl;
  late TextEditingController _providerPhoneCtrl;
  late TextEditingController _providerAddressCtrl;
  late TextEditingController _reminderDaysCtrl;
  late TextEditingController _notesCtrl;

  String? _policyDocPath;
  String? _cardPath;
  String? _paymentMethodId;
  String? _paymentMethodName;
  String _status = 'Active';
  bool _enableReminder = true;
  bool _isSaving = false;
  List<PaymentMethodModel> _paymentMethods = [];
  InsurancePolicyModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.policy ?? (Get.arguments is InsurancePolicyModel ? Get.arguments as InsurancePolicyModel : null);
    final p = _editRec;

    _selectedVehicleId = p?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _providerCtrl = TextEditingController(text: p?.providerName ?? '');
    _policyNameCtrl = TextEditingController(text: p?.policyName ?? '');
    _policyNumberCtrl = TextEditingController(text: p?.policyNumber ?? '');

    final knownTypes = AppConstants.insuranceTypes;
    if (p != null && !knownTypes.contains(p.insuranceType)) {
      _insuranceType = 'Other';
      _customTypeCtrl = TextEditingController(text: p.insuranceType);
    } else {
      _insuranceType = p?.insuranceType ?? knownTypes.first;
      _customTypeCtrl = TextEditingController();
    }

    _policyholderCtrl = TextEditingController(text: p?.policyholderName ?? '');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: p?.startDate ?? AppFormatters.dateToIso(now));
    _expiryDateCtrl = TextEditingController(
      text: p?.expiryDate ?? AppFormatters.dateToIso(DateTime(now.year, now.month + 6, now.day)),
    );
    _premiumCtrl = TextEditingController(text: p != null ? p.premiumAmount.toStringAsFixed(2) : '');
    _paymentFrequency = p?.paymentFrequency ?? 'Semi-Annually';
    _deductibleCtrl = TextEditingController(text: p?.deductibleAmount?.toStringAsFixed(2) ?? '');
    _compDeductibleCtrl = TextEditingController(text: p?.comprehensiveDeductible?.toStringAsFixed(2) ?? '');
    _liabilityLimitsCtrl = TextEditingController(text: p?.liabilityLimits ?? '');
    _coverageCtrl = TextEditingController(text: p?.coverageDetails ?? '');
    _agentNameCtrl = TextEditingController(text: p?.agentName ?? '');
    _agentPhoneCtrl = TextEditingController(text: p?.agentPhone ?? '');
    _agentEmailCtrl = TextEditingController(text: p?.agentEmail ?? '');
    _providerPhoneCtrl = TextEditingController(text: p?.providerPhone ?? '');
    _providerAddressCtrl = TextEditingController(text: p?.providerAddress ?? '');
    _reminderDaysCtrl = TextEditingController(text: (p?.reminderDaysBefore ?? 30).toString());
    _notesCtrl = TextEditingController(text: p?.notes ?? '');

    _policyDocPath = p?.policyDocumentPath;
    _cardPath = p?.insuranceCardPath;
    _paymentMethodId = p?.paymentMethodId;
    _paymentMethodName = p?.paymentMethodName;
    _status = p?.status ?? 'Active';
    _enableReminder = p == null || p.reminderId != null;
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final list = await _paymentRepo.getAllPaymentMethods();
    if (mounted) {
      setState(() {
        _paymentMethods = list;
        if (_editRec == null && _paymentMethodId == null && list.isNotEmpty) {
          final def = list.firstWhereOrNull((e) => e.isDefault) ?? list.first;
          _paymentMethodId = def.id;
          _paymentMethodName = def.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _providerCtrl.dispose();
    _policyNameCtrl.dispose();
    _policyNumberCtrl.dispose();
    _customTypeCtrl.dispose();
    _policyholderCtrl.dispose();
    _startDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    _premiumCtrl.dispose();
    _deductibleCtrl.dispose();
    _compDeductibleCtrl.dispose();
    _liabilityLimitsCtrl.dispose();
    _coverageCtrl.dispose();
    _agentNameCtrl.dispose();
    _agentPhoneCtrl.dispose();
    _agentEmailCtrl.dispose();
    _providerPhoneCtrl.dispose();
    _providerAddressCtrl.dispose();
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
    final effectiveType = (_insuranceType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _insuranceType;

    final model = InsurancePolicyModel(
      id: _editRec?.id ?? IdGenerator.generate('ins'),
      vehicleId: _selectedVehicleId,
      providerName: _providerCtrl.text.trim(),
      policyName: _policyNameCtrl.text.trim(),
      policyNumber: _policyNumberCtrl.text.trim(),
      insuranceType: effectiveType,
      policyholderName: _policyholderCtrl.text.trim(),
      startDate: _startDateCtrl.text.trim(),
      expiryDate: _expiryDateCtrl.text.trim(),
      premiumAmount: double.tryParse(_premiumCtrl.text.trim()) ?? 0.0,
      paymentFrequency: _paymentFrequency,
      deductibleAmount: double.tryParse(_deductibleCtrl.text.trim()),
      comprehensiveDeductible: double.tryParse(_compDeductibleCtrl.text.trim()),
      liabilityLimits: _liabilityLimitsCtrl.text.trim().isEmpty ? null : _liabilityLimitsCtrl.text.trim(),
      coverageDetails: _coverageCtrl.text.trim().isEmpty ? null : _coverageCtrl.text.trim(),
      agentName: _agentNameCtrl.text.trim().isEmpty ? null : _agentNameCtrl.text.trim(),
      agentPhone: _agentPhoneCtrl.text.trim().isEmpty ? null : _agentPhoneCtrl.text.trim(),
      agentEmail: _agentEmailCtrl.text.trim().isEmpty ? null : _agentEmailCtrl.text.trim(),
      providerPhone: _providerPhoneCtrl.text.trim().isEmpty ? null : _providerPhoneCtrl.text.trim(),
      providerAddress: _providerAddressCtrl.text.trim().isEmpty ? null : _providerAddressCtrl.text.trim(),
      policyDocumentPath: _policyDocPath,
      insuranceCardPath: _cardPath,
      paymentMethodId: _paymentMethodId,
      paymentMethodName: _paymentMethodName,
      status: _status,
      reminderDaysBefore: int.tryParse(_reminderDaysCtrl.text.trim()) ?? 30,
      reminderId: _editRec?.reminderId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.savePolicy(
      model,
      isEdit: _editRec != null,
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
    final hasContactData = _agentNameCtrl.text.isNotEmpty ||
        _agentPhoneCtrl.text.isNotEmpty ||
        _providerPhoneCtrl.text.isNotEmpty ||
        _agentEmailCtrl.text.isNotEmpty ||
        _providerAddressCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Insurance Policy' : 'Add Insurance Policy')),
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
                      child: Text('Add an active vehicle first to save this policy.', style: TextStyle(fontSize: 13)),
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
              title: 'Policy Information',
              icon: Icons.verified_user_rounded,
              iconColor: AppColors.insurance,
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
                  label: 'Insurance Provider *',
                  hint: 'e.g. GEICO, Progressive, State Farm, Allstate',
                  controller: _providerCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Provider is required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Policy Name *',
                  hint: 'e.g. Comprehensive Auto Plan',
                  controller: _policyNameCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Policy name is required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Policy Number *',
                  controller: _policyNumberCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Policy number is required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Insurance Type *',
                  value: _insuranceType,
                  items: AppConstants.insuranceTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _insuranceType = v);
                  },
                ),
                if (_insuranceType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Insurance Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Policyholder Name *',
                  controller: _policyholderCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Policyholder name is required' : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Dates, Premium & Status',
              icon: Icons.payments_outlined,
              iconColor: AppColors.accent,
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
                      label: const Text('6-Month US Term', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(start.year, start.month + 6, start.day),
                          );
                          _paymentFrequency = 'Semi-Annually';
                        });
                      },
                    ),
                    ActionChip(
                      label: const Text('12-Month Term', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(start.year + 1, start.month, start.day),
                          );
                          _paymentFrequency = 'Annually';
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
                        label: 'Premium Amount (${AppFormatters.currencySymbol}) *',
                        controller: _premiumCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Premium amount'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Frequency *',
                        value: _paymentFrequency,
                        items: AppConstants.paymentFrequencies
                            .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _paymentFrequency = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('6-Month US Term', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(start.year, start.month + 6, start.day),
                          );
                          _paymentFrequency = 'Semi-Annually';
                        });
                      },
                    ),
                    ActionChip(
                      label: const Text('12-Month Term', style: TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final start = DateTime.tryParse(_startDateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _expiryDateCtrl.text = AppFormatters.dateToIso(
                            DateTime(start.year + 1, start.month, start.day),
                          );
                          _paymentFrequency = 'Annually';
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
                        label: 'Collision Deductible (${AppFormatters.currencySymbol})',
                        hint: 'e.g. 500 or 1000',
                        controller: _deductibleCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Collision deductible'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Comp. Deductible (${AppFormatters.currencySymbol})',
                        hint: 'e.g. 250 or 500',
                        controller: _compDeductibleCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Comprehensive deductible'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Liability Limits',
                        hint: 'e.g. 100/300/100',
                        controller: _liabilityLimitsCtrl,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Policy Status',
                        value: _status,
                        items: AppConstants.insuranceStatuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                if (_paymentMethods.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Payment Method',
                    value: _paymentMethods.any((pm) => pm.id == _paymentMethodId) ? _paymentMethodId : null,
                    items: [
                      const DropdownMenuItem<String>(value: null, child: Text('None')),
                      ..._paymentMethods
                          .map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name))),
                    ],
                    onChanged: (v) {
                      final match = v != null ? _paymentMethods.firstWhereOrNull((pm) => pm.id == v) : null;
                      setState(() {
                        _paymentMethodId = v;
                        _paymentMethodName = match?.name;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Coverage Details (Optional)',
                  controller: _coverageCtrl,
                  maxLines: 2,
                ),
              ],
            ),
            const SizedBox(height: 14),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: hasContactData,
                title: const Text('Agent & Provider Contact (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                children: [
                  const SizedBox(height: 6),
                  CustomTextField(label: 'Agent Name', controller: _agentNameCtrl),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(label: 'Agent Phone', controller: _agentPhoneCtrl, keyboardType: TextInputType.phone)),
                      const SizedBox(width: 12),
                      Expanded(child: CustomTextField(label: 'Provider Phone', controller: _providerPhoneCtrl, keyboardType: TextInputType.phone)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(label: 'Agent Email', controller: _agentEmailCtrl, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 10),
                  CustomTextField(label: 'Provider Address', controller: _providerAddressCtrl),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Documents & Renewal Reminder',
              icon: Icons.notifications_active_outlined,
              iconColor: AppColors.warning,
              children: [
                AttachmentPickerWidget(
                  label: 'Policy Document Attachment',
                  filePath: _policyDocPath,
                  prefix: 'ins_doc',
                  onChanged: (p) => setState(() => _policyDocPath = p),
                ),
                const SizedBox(height: 14),
                AttachmentPickerWidget(
                  label: 'Insurance Card Attachment',
                  filePath: _cardPath,
                  prefix: 'ins_card',
                  onChanged: (p) => setState(() => _cardPath = p),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Renewal Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Create reminder before policy expiry', style: TextStyle(fontSize: 12)),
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
                      final days = int.tryParse(v?.trim() ?? '');
                      if (days == null || days <= 0) return 'Enter a valid positive number of days';
                      return null;
                    },
                  ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Additional Notes', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Policy' : 'Save Policy',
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
