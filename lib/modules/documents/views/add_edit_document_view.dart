import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/registration_document_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/registration_document_controller.dart';

class AddEditDocumentView extends StatefulWidget {
  final VehicleDocumentModel? document;

  const AddEditDocumentView({super.key, this.document});

  @override
  State<AddEditDocumentView> createState() => _AddEditDocumentViewState();
}

class _AddEditDocumentViewState extends State<AddEditDocumentView> {
  final _formKey = GlobalKey<FormState>();
  final RegistrationDocumentController _controller = Get.find<RegistrationDocumentController>();

  late String _selectedVehicleId;
  late TextEditingController _titleCtrl;
  late String _category;
  late TextEditingController _customCategoryCtrl;
  late TextEditingController _docNumberCtrl;
  late TextEditingController _issueDateCtrl;
  late TextEditingController _expiryDateCtrl;
  late TextEditingController _authorityCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _reminderDaysCtrl;
  late TextEditingController _notesCtrl;

  String? _filePath;
  String _status = 'Active';
  bool _reminderEnabled = false;
  bool _isSaving = false;
  VehicleDocumentModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.document ??
        (Get.arguments is VehicleDocumentModel ? Get.arguments as VehicleDocumentModel : null);
    final d = _editRec;

    _selectedVehicleId = d?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _titleCtrl = TextEditingController(text: d?.title ?? '');

    if (d != null && !AppConstants.documentCategories.contains(d.category)) {
      _category = 'Other';
      _customCategoryCtrl = TextEditingController(text: d.category);
    } else {
      _category = d?.category ?? AppConstants.documentCategories.first;
      _customCategoryCtrl = TextEditingController();
    }

    _docNumberCtrl = TextEditingController(text: d?.documentNumber ?? '');
    _issueDateCtrl = TextEditingController(text: d?.issueDate ?? '');
    _expiryDateCtrl = TextEditingController(text: d?.expiryDate ?? '');
    _authorityCtrl = TextEditingController(text: d?.issuingAuthority ?? '');
    _descCtrl = TextEditingController(text: d?.description ?? '');
    _reminderDaysCtrl = TextEditingController(text: (d?.reminderDaysBefore ?? 30).toString());
    _notesCtrl = TextEditingController(text: d?.notes ?? '');
    _filePath = d?.filePath;
    _status = d?.status ?? 'Active';
    _reminderEnabled = d?.reminderEnabled ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _customCategoryCtrl.dispose();
    _docNumberCtrl.dispose();
    _issueDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    _authorityCtrl.dispose();
    _descCtrl.dispose();
    _reminderDaysCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final initial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(2060),
    );
    if (picked != null) {
      setState(() => ctrl.text = AppFormatters.dateToIso(picked));
    }
  }

  String? _inferFileType(String? path) {
    if (path == null || path.isEmpty) return null;
    final ext = p.extension(path).toLowerCase();
    if (ext == '.pdf') return 'pdf';
    if (ext == '.jpg' || ext == '.jpeg' || ext == '.png' || ext == '.webp') return 'image';
    return 'other';
  }

  Future<void> _save() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final now = DateTime.now().toIso8601String();
    final effectiveCat = (_category == 'Other' && _customCategoryCtrl.text.trim().isNotEmpty)
        ? _customCategoryCtrl.text.trim()
        : _category;

    final model = VehicleDocumentModel(
      id: _editRec?.id ?? IdGenerator.generate('doc'),
      vehicleId: _selectedVehicleId,
      title: _titleCtrl.text.trim(),
      category: effectiveCat,
      documentNumber: _docNumberCtrl.text.trim().isEmpty ? null : _docNumberCtrl.text.trim(),
      issueDate: _issueDateCtrl.text.trim().isEmpty ? null : _issueDateCtrl.text.trim(),
      expiryDate: _expiryDateCtrl.text.trim().isEmpty ? null : _expiryDateCtrl.text.trim(),
      issuingAuthority: _authorityCtrl.text.trim().isEmpty ? null : _authorityCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      filePath: _filePath,
      fileType: _inferFileType(_filePath),
      status: _status,
      reminderEnabled: _reminderEnabled,
      reminderDaysBefore: int.tryParse(_reminderDaysCtrl.text.trim()) ?? 30,
      reminderId: _editRec?.reminderId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveDocument(model, isEdit: _editRec != null);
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
      appBar: AppBar(title: Text(isEdit ? 'Edit Document' : 'Add Vehicle Document')),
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
                      child: Text('Add an active vehicle first to attach this document.', style: TextStyle(fontSize: 13)),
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
              title: 'Document Information',
              icon: Icons.folder_copy_outlined,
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
                  label: 'Document Title *',
                  hint: 'e.g. Pink Slip / Title, Insurance ID Card, Smog Cert',
                  controller: _titleCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Document Category *',
                  value: _category,
                  items: AppConstants.documentCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                if (_category == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Category', controller: _customCategoryCtrl),
                ],
                const SizedBox(height: 12),
                CustomTextField(label: 'Document Number (Optional)', controller: _docNumberCtrl),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Issue Date (Optional)',
                        controller: _issueDateCtrl,
                        readOnly: true,
                        suffixIcon: _issueDateCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                tooltip: 'Clear issue date',
                                onPressed: () => setState(() => _issueDateCtrl.clear()),
                              )
                            : null,
                        onTap: () => _pickDate(_issueDateCtrl),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Expiry Date (Optional)',
                        controller: _expiryDateCtrl,
                        readOnly: true,
                        suffixIcon: _expiryDateCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                tooltip: 'Clear expiry date',
                                onPressed: () => setState(() {
                                  _expiryDateCtrl.clear();
                                  _reminderEnabled = false;
                                }),
                              )
                            : null,
                        onTap: () => _pickDate(_expiryDateCtrl),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Issuing Authority / Lienholder (Optional)',
                  hint: 'e.g. State DMV, Insurance Carrier, Credit Union',
                  controller: _authorityCtrl,
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Description (Optional)', controller: _descCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Attachment, Status & Reminder',
              icon: Icons.attach_file_rounded,
              iconColor: AppColors.accentIndigo,
              children: [
                AttachmentPickerWidget(
                  label: 'Document Attachment (PDF / Image)',
                  filePath: _filePath,
                  prefix: 'vdoc',
                  onChanged: (p) => setState(() => _filePath = p),
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Document Status',
                  value: _status,
                  items: AppConstants.documentStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Expiry Reminder', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    _expiryDateCtrl.text.trim().isEmpty
                        ? 'Set an Expiry Date above to enable reminders'
                        : 'Remind before expiry date',
                    style: const TextStyle(fontSize: 11),
                  ),
                  value: _reminderEnabled,
                  onChanged: (v) {
                    if (v && _expiryDateCtrl.text.trim().isEmpty) {
                      AppFeedback.showWarning('Set an Expiry Date first to enable expiry reminders.');
                      return;
                    }
                    setState(() => _reminderEnabled = v);
                  },
                ),
                if (_reminderEnabled)
                  CustomTextField(
                    label: 'Remind Days Before Expiry',
                    controller: _reminderDaysCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (!_reminderEnabled) return null;
                      final d = int.tryParse(v?.trim() ?? '');
                      if (d == null || d <= 0) return 'Enter valid positive days';
                      return null;
                    },
                  ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes (Optional)', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Document' : 'Save Document',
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
