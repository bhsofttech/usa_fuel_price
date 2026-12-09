import 'dart:io';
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
import '../../../data/models/emergency_assistance_model.dart';
import '../../../data/services/image_picker_service.dart';
import '../../../routes/app_routes.dart';
import '../controllers/emergency_assistance_controller.dart';

class AddEditAccidentView extends StatefulWidget {
  final AccidentRecordModel? accident;

  const AddEditAccidentView({super.key, this.accident});

  @override
  State<AddEditAccidentView> createState() => _AddEditAccidentViewState();
}

class _AddEditAccidentViewState extends State<AddEditAccidentView> {
  final _formKey = GlobalKey<FormState>();
  final EmergencyAssistanceController _controller = Get.find<EmergencyAssistanceController>();

  late String _vehicleId;
  late TextEditingController _dateCtrl;
  late TextEditingController _timeCtrl;
  late TextEditingController _locCtrl;
  late TextEditingController _odoCtrl;
  late String _type;
  late TextEditingController _descCtrl;
  late TextEditingController _damageCtrl;
  late TextEditingController _otherPartyCtrl;
  late TextEditingController _otherContactCtrl;
  late TextEditingController _insProvCtrl;
  late TextEditingController _claimRefCtrl;
  late TextEditingController _policeRefCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Recorded';
  String? _policeDocPath;
  List<String> _photoPaths = [];
  bool _isSaving = false;
  AccidentRecordModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.accident ?? (Get.arguments is AccidentRecordModel ? Get.arguments as AccidentRecordModel : null);
    final a = _editRec;

    _vehicleId = a?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _vehicleId);
    _dateCtrl = TextEditingController(text: a?.accidentDate ?? AppFormatters.dateToIso(DateTime.now()));
    _timeCtrl = TextEditingController(text: a?.accidentTime ?? '');
    _locCtrl = TextEditingController(text: a?.location ?? '');
    _odoCtrl = TextEditingController(text: (a?.odometer ?? veh?.currentOdometer ?? 0).toStringAsFixed(0));
    _type = a?.accidentType ?? AppConstants.accidentTypes.first;
    _descCtrl = TextEditingController(text: a?.description ?? '');
    _damageCtrl = TextEditingController(text: a?.damageDescription ?? '');
    _otherPartyCtrl = TextEditingController(text: a?.otherPartyInfo ?? '');
    _otherContactCtrl = TextEditingController(text: a?.otherPartyContact ?? '');
    _insProvCtrl = TextEditingController(text: a?.insuranceProvider ?? '');
    _claimRefCtrl = TextEditingController(text: a?.claimReference ?? '');
    _policeRefCtrl = TextEditingController(text: a?.policeReportReference ?? '');
    _notesCtrl = TextEditingController(text: a?.notes ?? '');
    _status = a?.status ?? 'Recorded';
    _policeDocPath = a?.policeReportPath;
    _photoPaths = List<String>.from(a?.photoPaths ?? const []);
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _locCtrl.dispose();
    _odoCtrl.dispose();
    _descCtrl.dispose();
    _damageCtrl.dispose();
    _otherPartyCtrl.dispose();
    _otherContactCtrl.dispose();
    _insProvCtrl.dispose();
    _claimRefCtrl.dispose();
    _policeRefCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dateCtrl.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (picked != null) {
      setState(() => _dateCtrl.text = AppFormatters.dateToIso(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _timeCtrl.text = '$hh:$mm');
    }
  }

  Future<void> _save() async {
    if (_vehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final model = AccidentRecordModel(
      id: _editRec?.id ?? IdGenerator.generate('acc'),
      vehicleId: _vehicleId,
      accidentDate: _dateCtrl.text.trim(),
      accidentTime: _timeCtrl.text.trim().isEmpty ? null : _timeCtrl.text.trim(),
      location: _locCtrl.text.trim(),
      odometer: double.tryParse(_odoCtrl.text.trim()) ?? 0.0,
      accidentType: _type,
      description: _descCtrl.text.trim(),
      damageDescription: _damageCtrl.text.trim(),
      otherPartyInfo: _otherPartyCtrl.text.trim().isEmpty ? null : _otherPartyCtrl.text.trim(),
      otherPartyContact: _otherContactCtrl.text.trim().isEmpty ? null : _otherContactCtrl.text.trim(),
      insuranceProvider: _insProvCtrl.text.trim(),
      claimReference: _claimRefCtrl.text.trim().isEmpty ? null : _claimRefCtrl.text.trim(),
      policeReportReference: _policeRefCtrl.text.trim().isEmpty ? null : _policeRefCtrl.text.trim(),
      policeReportPath: _policeDocPath,
      photoPaths: _photoPaths,
      status: _status,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveAccident(model, isEdit: _editRec != null);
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
    final dropdownVehicles = vehicles.any((v) => v.id == _vehicleId) || _vehicleId.isEmpty
        ? vehicles
        : [
            ...vehicles,
            ..._controller.allVehicles.where((v) => v.id == _vehicleId),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Accident Record' : 'Report Accident')),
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
                      child: Text('Add an active vehicle first to record an accident.', style: TextStyle(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addVehicle);
                        await _controller.loadAll();
                        if (mounted && _controller.activeVehicles.isNotEmpty) {
                          setState(() => _vehicleId = _controller.activeVehicles.first.id);
                        }
                      },
                      child: const Text('Add Vehicle'),
                    ),
                  ],
                ),
              ),
            FormSectionCard(
              title: 'Incident Details',
              icon: Icons.warning_amber_rounded,
              iconColor: AppColors.error,
              children: [
                if (dropdownVehicles.isNotEmpty) ...[
                  CustomDropdown<String>(
                    label: 'Vehicle *',
                    value: dropdownVehicles.any((v) => v.id == _vehicleId)
                        ? _vehicleId
                        : dropdownVehicles.first.id,
                    items: dropdownVehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _vehicleId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Date *',
                        controller: _dateCtrl,
                        readOnly: true,
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Time (Opt)',
                        controller: _timeCtrl,
                        readOnly: true,
                        suffixIcon: _timeCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () => setState(() => _timeCtrl.clear()),
                              )
                            : null,
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Location *', controller: _locCtrl, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Odometer (${AppFormatters.distanceUnit}) *',
                        controller: _odoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Odometer', allowZero: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Type *',
                        value: _type,
                        items: AppConstants.accidentTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _type = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Accident Description *', controller: _descCtrl, maxLines: 2, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                const SizedBox(height: 12),
                CustomTextField(label: 'Damage Description *', controller: _damageCtrl, maxLines: 2, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Insurance, Report & Photos',
              icon: Icons.shield_outlined,
              iconColor: AppColors.accent,
              children: [
                CustomTextField(label: 'Insurance Provider *', controller: _insProvCtrl, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: CustomTextField(label: 'Claim Ref (Opt)', hint: 'e.g. Claim #', controller: _claimRefCtrl)),
                    const SizedBox(width: 12),
                    Expanded(child: CustomTextField(label: 'Police Report #', hint: 'e.g. Case / Incident #', controller: _policeRefCtrl)),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Other Party Info (Opt)',
                  hint: 'Driver Name, DL #, Plate + State, Insurer & Policy #',
                  controller: _otherPartyCtrl,
                  maxLines: 3,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      if (_otherPartyCtrl.text.trim().isEmpty) {
                        setState(() {
                          _otherPartyCtrl.text =
                              'Driver Name: \nDriver License #: \nPlate & State: \nInsurance & Policy #: ';
                        });
                      }
                    },
                    icon: const Icon(Icons.assignment_outlined, size: 15),
                    label: const Text('Insert US Scene Exchange Template', style: TextStyle(fontSize: 11.5)),
                  ),
                ),
                const SizedBox(height: 6),
                CustomTextField(
                  label: 'Other Party Phone / Contact (Opt)',
                  hint: 'e.g. (555) 234-5678',
                  controller: _otherContactCtrl,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Status',
                  value: _status,
                  items: AppConstants.accidentStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Accident Photos', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    TextButton.icon(
                      onPressed: () async {
                        final path = await ImagePickerService.instance.pickAndSaveImage(context, prefix: 'acc_ph');
                        if (path != null) {
                          setState(() => _photoPaths.add(path));
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 17),
                      label: const Text('Add Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                if (_photoPaths.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _photoPaths.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final file = File(entry.value);
                      return Stack(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (file.existsSync()) {
                                showFullScreenImagePreview(context, file, title: 'Accident Photo ${idx + 1}');
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.file(
                                file,
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 88,
                                  height: 88,
                                  color: AppColors.adaptiveSurfaceVariant(context),
                                  child: const Icon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: InkWell(
                              onTap: () => setState(() => _photoPaths.removeAt(idx)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                child: const Icon(Icons.close, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                AttachmentPickerWidget(label: 'Police Report Document', filePath: _policeDocPath, prefix: 'acc_pr', onChanged: (p) => setState(() => _policeDocPath = p)),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes (Opt)', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Accident' : 'Save Accident Record',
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
