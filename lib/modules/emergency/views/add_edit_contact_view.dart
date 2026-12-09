import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/emergency_assistance_model.dart';
import '../controllers/emergency_assistance_controller.dart';

class AddEditContactView extends StatefulWidget {
  final EmergencyContactModel? contact;

  const AddEditContactView({super.key, this.contact});

  @override
  State<AddEditContactView> createState() => _AddEditContactViewState();
}

class _AddEditContactViewState extends State<AddEditContactView> {
  final _formKey = GlobalKey<FormState>();
  final EmergencyAssistanceController _controller = Get.find<EmergencyAssistanceController>();

  String? _selectedVehicleId;
  late TextEditingController _nameCtrl;
  late String _contactType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _altPhoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _relCtrl;
  late TextEditingController _notesCtrl;
  bool _isFavorite = false;
  bool _isSaving = false;
  EmergencyContactModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.contact ?? (Get.arguments is EmergencyContactModel ? Get.arguments as EmergencyContactModel : null);
    final c = _editRec;

    _selectedVehicleId = c?.vehicleId;
    _nameCtrl = TextEditingController(text: c?.contactName ?? '');
    if (c != null && !AppConstants.emergencyContactTypes.contains(c.contactType)) {
      _contactType = 'Other';
      _customTypeCtrl = TextEditingController(text: c.contactType);
    } else {
      _contactType = c?.contactType ?? AppConstants.emergencyContactTypes.first;
      _customTypeCtrl = TextEditingController();
    }
    _phoneCtrl = TextEditingController(text: c?.phoneNumber ?? '');
    _altPhoneCtrl = TextEditingController(text: c?.alternatePhone ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _relCtrl = TextEditingController(text: c?.relationship ?? '');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _isFavorite = c?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customTypeCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _relCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final effectiveType = (_contactType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _contactType;

    final model = EmergencyContactModel(
      id: _editRec?.id ?? IdGenerator.generate('ec'),
      vehicleId: _selectedVehicleId,
      contactName: _nameCtrl.text.trim(),
      contactType: effectiveType,
      phoneNumber: _phoneCtrl.text.trim(),
      alternatePhone: _altPhoneCtrl.text.trim().isEmpty ? null : _altPhoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      relationship: _relCtrl.text.trim().isEmpty ? null : _relCtrl.text.trim(),
      isFavorite: _isFavorite,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveContact(model, isEdit: _editRec != null);
    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editRec != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Contact' : 'Add Emergency Contact')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FormSectionCard(
              title: 'Contact Information',
              icon: Icons.contact_phone_rounded,
              iconColor: AppColors.accent,
              children: [
                CustomTextField(
                  label: 'Contact Name *',
                  controller: _nameCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Contact Type *',
                  value: _contactType,
                  items: AppConstants.emergencyContactTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _contactType = v);
                  },
                ),
                if (_contactType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Phone Number *',
                  hint: 'e.g. (555) 123-4567',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Alternate Phone (Opt)',
                  hint: 'e.g. (555) 987-6543',
                  controller: _altPhoneCtrl,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Email (Opt)', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                CustomTextField(label: 'Address (Opt)', controller: _addressCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Relationship / Description', controller: _relCtrl),
                const SizedBox(height: 12),
                CustomDropdown<String?>(
                  label: 'Vehicle Association (Optional)',
                  value: (_controller.activeVehicles.any((v) => v.id == _selectedVehicleId) ||
                          _controller.allVehicles.any((v) => v.id == _selectedVehicleId))
                      ? _selectedVehicleId
                      : null,
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Vehicles (Global)')),
                    ...(_controller.allVehicles.isNotEmpty
                            ? _controller.allVehicles
                            : _controller.activeVehicles)
                        .map((v) => DropdownMenuItem<String?>(value: v.id, child: Text(v.name))),
                  ],
                  onChanged: (v) => setState(() => _selectedVehicleId = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Favorite Contact', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _isFavorite,
                  onChanged: (v) => setState(() => _isFavorite = v),
                ),
                CustomTextField(label: 'Notes (Opt)', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Contact' : 'Save Contact',
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
