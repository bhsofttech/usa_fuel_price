import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/vehicle_note_model.dart';
import '../../../data/services/image_picker_service.dart';
import '../../../routes/app_routes.dart';
import '../controllers/note_controller.dart';

class AddEditNoteView extends StatefulWidget {
  final VehicleNoteModel? note;

  const AddEditNoteView({super.key, this.note});

  @override
  State<AddEditNoteView> createState() => _AddEditNoteViewState();
}

class _AddEditNoteViewState extends State<AddEditNoteView> {
  final _formKey = GlobalKey<FormState>();
  final NoteController _controller = Get.find<NoteController>();

  late String _selectedVehicleId;
  late TextEditingController _titleController;
  late String _selectedCategory;
  late TextEditingController _dateController;
  late TextEditingController _odoController;
  late TextEditingController _descController;
  late TextEditingController _tagsController;
  late TextEditingController _additionalNotesController;

  List<String> _photoPaths = [];
  DateTime _noteDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final n = widget.note ?? (Get.arguments is VehicleNoteModel ? Get.arguments as VehicleNoteModel : null);

    if (n != null) {
      _selectedVehicleId = n.vehicleId;
      _titleController = TextEditingController(text: n.title);
      _selectedCategory = n.category;
      _noteDate = DateTime.tryParse(n.noteDate) ?? DateTime.now();
      _dateController = TextEditingController(text: n.noteDate);
      _odoController = TextEditingController(text: n.odometer != null ? n.odometer!.toStringAsFixed(0) : '');
      _descController = TextEditingController(text: n.description);
      _tagsController = TextEditingController(text: n.tags ?? '');
      _additionalNotesController = TextEditingController(text: n.additionalNotes ?? '');
      _photoPaths = List<String>.from(n.photoList);
    } else {
      _selectedVehicleId = _controller.activeVehicles.isNotEmpty ? _controller.activeVehicles.first.id : '';
      _titleController = TextEditingController();
      _selectedCategory = AppConstants.vehicleNoteCategories.first;
      _dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
      _odoController = TextEditingController();
      _descController = TextEditingController();
      _tagsController = TextEditingController();
      _additionalNotesController = TextEditingController();
      _prefillOdometer();
    }
  }

  void _prefillOdometer() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
    if (v != null && v.currentOdometer > 0) {
      _odoController.text = v.currentOdometer.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _odoController.dispose();
    _descController.dispose();
    _tagsController.dispose();
    _additionalNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null || Get.arguments is VehicleNoteModel;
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
        title: Text(isEditing ? 'Edit Vehicle Note' : 'Add Vehicle Note'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dropdownVehicles.isEmpty) ...[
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
                      child: Text(
                        'Add an active vehicle first to attach this note.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addVehicle);
                        await _controller.loadVehicles();
                        if (mounted && _controller.activeVehicles.isNotEmpty) {
                          setState(() {
                            _selectedVehicleId = _controller.activeVehicles.first.id;
                            _prefillOdometer();
                          });
                        }
                      },
                      child: const Text('Add Vehicle'),
                    ),
                  ],
                ),
              ),
            ],
            // Vehicle & Category
            FormSectionCard(
              title: 'Note Information',
              icon: Icons.note_alt_rounded,
              iconColor: AppColors.insurance,
              children: [
                if (dropdownVehicles.isNotEmpty) ...[
                  CustomDropdown<String>(
                    label: 'Vehicle *',
                    value: dropdownVehicles.any((v) => v.id == _selectedVehicleId)
                        ? _selectedVehicleId
                        : dropdownVehicles.first.id,
                    items: dropdownVehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedVehicleId = val;
                          _prefillOdometer();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomTextField(
                  label: 'Note Title *',
                  hint: 'e.g. Roof Rack Installed, Weird Creak in Left Dash',
                  controller: _titleController,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Category *',
                  value: _selectedCategory,
                  items: AppConstants.vehicleNoteCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Note Date *',
                        controller: _dateController,
                        readOnly: true,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _noteDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (picked != null) {
                            setState(() {
                              _noteDate = picked;
                              _dateController.text = picked.toIso8601String().split('T').first;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Odometer (${AppFormatters.distanceUnit})',
                        hint: 'e.g. 52300',
                        controller: _odoController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'Odometer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Content & Tags
            FormSectionCard(
              title: 'Details & Thoughts',
              icon: Icons.article_outlined,
              iconColor: AppColors.accent,
              children: [
                CustomTextField(
                  label: 'Description / Activity Details *',
                  hint: 'Write your notes, test drive reflections, installation steps...',
                  controller: _descController,
                  maxLines: 4,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter note content' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Tags / Keywords (Comma separated)',
                  hint: 'e.g. diy, suspension, roadtrip, noise',
                  controller: _tagsController,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Additional Remarks (Optional)',
                  hint: 'Follow up required, next steps...',
                  controller: _additionalNotesController,
                  maxLines: 2,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Photo Attachments
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.photo_library_outlined, size: 17, color: AppColors.accent),
                          ),
                          const SizedBox(width: 10),
                          const Text('Photos (Optional)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final path = await ImagePickerService.instance.pickAndSaveImage(context, prefix: 'note');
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
                  const SizedBox(height: 10),
                  if (_photoPaths.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveSurfaceVariant(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                      ),
                      child: Text(
                        'Attach photos of parts, damage, dashboard lights, or upgrades.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _photoPaths.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final path = entry.value;
                        final file = File(path);
                        return Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (file.existsSync()) {
                                  showFullScreenImagePreview(context, file, title: 'Note Photo ${idx + 1}');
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
                                  height: 96,
                                  width: 96,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    height: 96,
                                    width: 96,
                                    color: AppColors.adaptiveSurfaceVariant(context),
                                    child: const Center(child: Icon(Icons.broken_image_outlined)),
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
                                  padding: const EdgeInsets.all(4),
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
              ),
            ),
            const SizedBox(height: 24),

            CustomButton(
              text: isEditing ? 'Update Note' : 'Save Note',
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _saveNote,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNote() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final odo = _odoController.text.trim().isNotEmpty ? double.tryParse(_odoController.text.trim()) : null;
      final n = widget.note ?? (Get.arguments is VehicleNoteModel ? Get.arguments as VehicleNoteModel : null);

      final success = await _controller.saveNote(
        id: n?.id,
        vehicleId: _selectedVehicleId,
        title: _titleController.text,
        category: _selectedCategory,
        noteDate: _dateController.text.trim(),
        odometer: odo,
        description: _descController.text,
        tags: _tagsController.text,
        additionalNotes: _additionalNotesController.text,
        photoPaths: _photoPaths.isNotEmpty ? _photoPaths.join(',') : null,
      );

      if (success && mounted) {
        Get.back();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
