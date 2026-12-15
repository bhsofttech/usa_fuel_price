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
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/vehicle_inspection_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../controllers/vehicle_inspection_controller.dart';

class AddEditInspectionView extends StatefulWidget {
  final VehicleInspectionModel? inspection;

  const AddEditInspectionView({super.key, this.inspection});

  @override
  State<AddEditInspectionView> createState() => _AddEditInspectionViewState();
}

class _AddEditInspectionViewState extends State<AddEditInspectionView> {
  final _formKey = GlobalKey<FormState>();
  final VehicleInspectionController _controller = Get.find<VehicleInspectionController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _selectedVehicleId;
  late TextEditingController _titleCtrl;
  late String _inspectionType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _dateCtrl;
  late TextEditingController _odoCtrl;
  late TextEditingController _providerCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _certNumCtrl;
  late TextEditingController _certIssueCtrl;
  late TextEditingController _certExpCtrl;
  late TextEditingController _notesCtrl;

  String _result = 'Passed';
  String _status = 'Completed';
  String? _pmId;
  String? _pmName;
  String? _docPath;
  bool _recordAsExpense = true;
  bool _isSaving = false;
  bool _titleManuallyEdited = false;
  List<PaymentMethodModel> _paymentMethods = [];
  VehicleInspectionModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.inspection ??
        (Get.arguments is VehicleInspectionModel ? Get.arguments as VehicleInspectionModel : null);
    final r = _editRec;
    _titleManuallyEdited = r != null;

    _selectedVehicleId = r?.vehicleId ??
        (resolveDefaultVehicleId(
              _controller.activeVehicles,
              controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
            ) ??
            '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _selectedVehicleId);

    if (r != null && !AppConstants.officialInspectionTypes.contains(r.inspectionType)) {
      _inspectionType = 'Other';
      _customTypeCtrl = TextEditingController(text: r.inspectionType);
    } else {
      _inspectionType = r?.inspectionType ?? AppConstants.officialInspectionTypes.first;
      _customTypeCtrl = TextEditingController();
    }
    _titleCtrl = TextEditingController(text: r?.title ?? _inspectionType);

    _dateCtrl = TextEditingController(text: r?.inspectionDate ?? AppFormatters.dateToIso(DateTime.now()));
    final odoVal = r?.odometer ?? veh?.currentOdometer ?? 0;
    _odoCtrl = TextEditingController(text: odoVal > 0 ? odoVal.toStringAsFixed(0) : '');
    _providerCtrl = TextEditingController(text: r?.provider ?? '');
    _locationCtrl = TextEditingController(text: r?.location ?? '');
    _costCtrl = TextEditingController(text: r != null && r.cost > 0 ? r.cost.toStringAsFixed(2) : '');
    _certNumCtrl = TextEditingController(text: r?.certificateNumber ?? '');
    _certIssueCtrl = TextEditingController(text: r?.certificateIssueDate ?? '');
    _certExpCtrl = TextEditingController(text: r?.certificateExpiryDate ?? '');
    _notesCtrl = TextEditingController(text: r?.notes ?? '');
    _result = r?.result ?? 'Passed';
    _status = r?.status ?? 'Completed';
    _pmId = r?.paymentMethodId;
    _pmName = r?.paymentMethodName;
    _docPath = r?.documentPath;
    _recordAsExpense = r == null || r.expenseId != null;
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
    _titleCtrl.dispose();
    _customTypeCtrl.dispose();
    _dateCtrl.dispose();
    _odoCtrl.dispose();
    _providerCtrl.dispose();
    _locationCtrl.dispose();
    _costCtrl.dispose();
    _certNumCtrl.dispose();
    _certIssueCtrl.dispose();
    _certExpCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      _titleCtrl.text = _inspectionType;
    }
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final effectiveType = (_inspectionType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _inspectionType;

    final model = VehicleInspectionModel(
      id: _editRec?.id ?? IdGenerator.generate('insp'),
      vehicleId: _selectedVehicleId,
      title: _titleCtrl.text.trim(),
      inspectionType: effectiveType,
      inspectionDate: _dateCtrl.text.trim(),
      odometer: double.tryParse(_odoCtrl.text.trim()) ?? 0.0,
      provider: _providerCtrl.text.trim(),
      location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
      result: _result,
      cost: double.tryParse(_costCtrl.text.trim()) ?? 0.0,
      paymentMethodId: _pmId,
      paymentMethodName: _pmName,
      certificateNumber: _certNumCtrl.text.trim().isEmpty ? null : _certNumCtrl.text.trim(),
      certificateIssueDate: _certIssueCtrl.text.trim().isEmpty ? null : _certIssueCtrl.text.trim(),
      certificateExpiryDate: _certExpCtrl.text.trim().isEmpty ? null : _certExpCtrl.text.trim(),
      documentPath: _docPath,
      status: _status,
      reminderId: _editRec?.reminderId,
      expenseId: _editRec?.expenseId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveInspection(model, isEdit: _editRec != null, recordAsExpense: _recordAsExpense);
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
    final hasCertOrExtras = isEdit ||
        _certNumCtrl.text.isNotEmpty ||
        _certIssueCtrl.text.isNotEmpty ||
        _certExpCtrl.text.isNotEmpty ||
        _docPath != null ||
        _notesCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Inspection' : 'Add Official Inspection')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          children: [
            if (dropdownVehicles.isEmpty)
              EmptyVehicleBanner(
                message: 'Add an active vehicle first to log an inspection.',
                onVehicleAdded: () async {
                  await _controller.loadVehicles();
                  if (mounted && _controller.activeVehicles.isNotEmpty) {
                    setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                  }
                },
              ),
            FormSectionCard(
              title: 'Inspection Details',
              icon: Icons.verified_rounded,
              iconColor: AppColors.success,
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
                  label: 'Inspection Type',
                  isRequired: true,
                  value: _inspectionType,
                  items: AppConstants.officialInspectionTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _inspectionType = v;
                        if (!_titleManuallyEdited || _titleCtrl.text.trim().isEmpty) {
                          _titleCtrl.text = v;
                        }
                      });
                    }
                  },
                ),
                if (_inspectionType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Inspection Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Inspection Title',
                  isRequired: true,
                  hint: 'Auto-fills from type or enter custom title',
                  controller: _titleCtrl,
                  onChanged: (v) => _titleManuallyEdited = v.trim().isNotEmpty,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SmartDateField(
                        label: 'Date',
                        isoController: _dateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2050),
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Odometer (${AppFormatters.distanceUnit})',
                        isRequired: true,
                        hint: '0',
                        controller: _odoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? null
                            : AppValidators.positiveNumber(v, 'Odometer', allowZero: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Station / Provider',
                        isRequired: true,
                        hint: 'e.g. State Inspection Bay, Emissions Station',
                        controller: _providerCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'City / State',
                        hint: 'e.g. Austin, TX',
                        controller: _locationCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Result',
                        isRequired: true,
                        value: _result,
                        items: AppConstants.inspectionResults.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _result = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Inspection Cost (${AppFormatters.currencySymbol})',
                        hint: '0.00',
                        controller: _costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Cost'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  value: _recordAsExpense,
                  onChanged: (v) => setState(() => _recordAsExpense = v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OptionalFormSection(
              title: 'Certificate, Validity & Payment (Optional)',
              subtitle: 'Sticker #, expiry dates, attachment & notes',
              icon: Icons.fact_check_outlined,
              iconColor: AppColors.accent,
              initiallyExpanded: hasCertOrExtras,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Certificate / Sticker #',
                        hint: 'e.g. VIR # or Decal Number',
                        controller: _certNumCtrl,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: AppConstants.officialInspectionStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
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
                      child: SmartDateField(
                        label: 'Cert Issue Date',
                        isoController: _certIssueCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2050),
                        allowClear: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SmartDateField(
                        label: 'Cert Expiry Date',
                        isoController: _certExpCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2050),
                        allowClear: true,
                      ),
                    ),
                  ],
                ),
                QuickSuggestionChips(
                  options: [
                    QuickChipOption(
                      label: 'Valid 1 Year',
                      onTap: () {
                        final base = DateTime.tryParse(_dateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _certIssueCtrl.text = AppFormatters.dateToIso(base);
                          _certExpCtrl.text = AppFormatters.dateToIso(
                            DateTime(base.year + 1, base.month, base.day),
                          );
                        });
                      },
                    ),
                    QuickChipOption(
                      label: 'Valid 2 Years (Smog)',
                      onTap: () {
                        final base = DateTime.tryParse(_dateCtrl.text.trim()) ?? DateTime.now();
                        setState(() {
                          _certIssueCtrl.text = AppFormatters.dateToIso(base);
                          _certExpCtrl.text = AppFormatters.dateToIso(
                            DateTime(base.year + 2, base.month, base.day),
                          );
                        });
                      },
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
                      ..._paymentMethods.map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name))),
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
                AttachmentPickerWidget(
                  label: 'Inspection Certificate / Document',
                  filePath: _docPath,
                  prefix: 'insp',
                  onChanged: (p) => setState(() => _docPath = p),
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Inspection' : 'Save Inspection',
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
