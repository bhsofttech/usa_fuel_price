import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/checklist_item_model.dart';
import '../../../data/models/vehicle_checklist_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/checklist_controller.dart';

class AddEditChecklistView extends StatefulWidget {
  final VehicleChecklistModel? checklist;

  const AddEditChecklistView({super.key, this.checklist});

  @override
  State<AddEditChecklistView> createState() => _AddEditChecklistViewState();
}

class _AddEditChecklistViewState extends State<AddEditChecklistView> {
  final _formKey = GlobalKey<FormState>();
  final ChecklistController _controller = Get.find<ChecklistController>();

  late String _selectedVehicleId;
  late TextEditingController _titleController;
  late String _selectedType;
  late TextEditingController _dateController;
  late TextEditingController _odoController;
  late String _overallCondition;
  late TextEditingController _overallNotesController;
  DateTime _inspectionDate = DateTime.now();

  List<ChecklistItemModel> _items = [];
  final Map<String, TextEditingController> _itemNoteControllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final chk = widget.checklist ??
        (Get.arguments is VehicleChecklistModel ? Get.arguments as VehicleChecklistModel : null);

    if (chk != null) {
      _selectedVehicleId = chk.vehicleId;
      _titleController = TextEditingController(text: chk.title);
      _selectedType = chk.inspectionType;
      _inspectionDate = DateTime.tryParse(chk.inspectionDate) ?? DateTime.now();
      _dateController = TextEditingController(text: chk.inspectionDate);
      _odoController = TextEditingController(text: chk.odometer.toStringAsFixed(0));
      _overallCondition = chk.overallCondition;
      _overallNotesController = TextEditingController(text: chk.overallNotes ?? '');
      _items = List.from(chk.items);
    } else {
      _selectedVehicleId =
          _controller.activeVehicles.isNotEmpty ? _controller.activeVehicles.first.id : '';
      _selectedType = 'Pre-Trip Inspection';
      _titleController = TextEditingController(text: 'Routine Pre-Trip Inspection');
      _dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
      _odoController = TextEditingController();
      _overallCondition = 'Good';
      _overallNotesController = TextEditingController();
      _items = _controller.createDefaultItems('');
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
    _overallNotesController.dispose();
    for (final c in _itemNoteControllers.values) {
      c.dispose();
    }
    _itemNoteControllers.clear();
    super.dispose();
  }

  TextEditingController _noteControllerFor(ChecklistItemModel item) {
    return _itemNoteControllers.putIfAbsent(
      item.id,
      () => TextEditingController(text: item.notes ?? ''),
    );
  }

  void _updateItemStatus(int index, String newStatus) {
    setState(() {
      _items[index] = _items[index].copyWith(status: newStatus);
      _overallCondition = _controller.computeOverallCondition(_items);
    });
  }

  Future<void> _addItemToSection(String section) async {
    final itemName = await showDialog<String>(
      context: context,
      builder: (_) => _AddChecklistItemDialog(sectionName: section),
    );
    if (itemName != null && itemName.isNotEmpty) {
      setState(() {
        _items.add(
          ChecklistItemModel(
            id: IdGenerator.generate('citem'),
            checklistId: '',
            sectionName: section,
            itemName: itemName,
            status: 'Good',
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.checklist != null || Get.arguments is VehicleChecklistModel;

    final sections = <String, List<MapEntry<int, ChecklistItemModel>>>{};
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      sections.putIfAbsent(item.sectionName, () => []).add(MapEntry(i, item));
    }

    final vehicles =
        _controller.activeVehicles.isNotEmpty ? _controller.activeVehicles : _controller.allVehicles;
    final dropdownVehicles =
        vehicles.any((v) => v.id == _selectedVehicleId) || _selectedVehicleId.isEmpty
            ? vehicles
            : [
                ...vehicles,
                ..._controller.allVehicles.where((v) => v.id == _selectedVehicleId),
              ];

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Inspection' : 'Vehicle Inspection Checklist'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            if (dropdownVehicles.isEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveTintBg(
                    context,
                    AppColors.warningLight,
                    AppColors.warning,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_outlined, color: AppColors.warning, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Add an active vehicle first to save this inspection.',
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
            FormSectionCard(
              title: 'Inspection Details',
              icon: Icons.fact_check_rounded,
              iconColor: AppColors.success,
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
                  label: 'Checklist Title *',
                  hint: 'e.g. 50-Point Roadtrip Inspection',
                  controller: _titleController,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Inspection Type *',
                  value: _selectedType,
                  items: AppConstants.inspectionTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Inspection Date *',
                        controller: _dateController,
                        readOnly: true,
                        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _inspectionDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (picked != null) {
                            setState(() {
                              _inspectionDate = picked;
                              _dateController.text = picked.toIso8601String().split('T').first;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        label: 'Odometer (${AppFormatters.distanceUnit}) *',
                        hint: 'e.g. 48000',
                        controller: _odoController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Required';
                          if (double.tryParse(val.trim()) == null) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            const SectionHeader(title: 'Inspection Sections & Items'),
            const SizedBox(height: 8),

            ...sections.entries.toList().asMap().entries.map((mapEntry) {
              final sectionIndex = mapEntry.key;
              final entry = mapEntry.value;
              final sectionName = entry.key;
              final sectionItems = entry.value;

              final passCount = sectionItems.where((e) => e.value.status == 'Good').length;
              final failCount = sectionItems
                  .where((e) => e.value.status == 'Critical' || e.value.status == 'Needs Attention')
                  .length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      initiallyExpanded: sectionIndex == 0 || failCount > 0,
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              sectionName,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (failCount > 0)
                            StatusPill(
                              label: '$failCount issues',
                              color: AppColors.danger,
                              compact: true,
                            )
                          else
                            StatusPill(
                              label: '$passCount/${sectionItems.length} passed',
                              color: AppColors.success,
                              compact: true,
                            ),
                        ],
                      ),
                      children: [
                        Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                        const SizedBox(height: 8),
                        ...sectionItems.map((itemEntry) {
                          final idx = itemEntry.key;
                          final item = itemEntry.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.itemName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    _buildItemStatusButtons(idx, item.status),
                                  ],
                                ),
                                if (item.status == 'Needs Attention' ||
                                    item.status == 'Critical') ...[
                                  const SizedBox(height: 6),
                                  TextField(
                                    decoration: const InputDecoration(
                                      hintText: 'Note symptom / issue details...',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      hintStyle: TextStyle(fontSize: 12),
                                    ),
                                    style: const TextStyle(fontSize: 12.5),
                                    controller: _noteControllerFor(item),
                                    onChanged: (val) {
                                      _items[idx] = _items[idx].copyWith(notes: val);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => _addItemToSection(sectionName),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: Text(
                              'Add Item to $sectionName',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            FormSectionCard(
              title: 'Overall Condition Assessment',
              icon: Icons.verified_outlined,
              children: [
                CustomDropdown<String>(
                  label: 'Overall Condition Rating',
                  value: _overallCondition,
                  items: AppConstants.overallVehicleConditions
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _overallCondition = val);
                  },
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Overall Notes / Recommendations (Optional)',
                  hint: 'Upcoming repairs recommended, roadworthiness summary...',
                  controller: _overallNotesController,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 22),

            CustomButton(
              text: isEditing ? 'Update Checklist' : 'Save Inspection Checklist',
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _saveChecklist,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemStatusButtons(int index, String currentStatus) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMiniStatusChip(
          index,
          'Good',
          Icons.check_circle_rounded,
          AppColors.success,
          currentStatus == 'Good',
        ),
        const SizedBox(width: 5),
        _buildMiniStatusChip(
          index,
          'Needs Attention',
          Icons.warning_rounded,
          AppColors.warning,
          currentStatus == 'Needs Attention',
        ),
        const SizedBox(width: 5),
        _buildMiniStatusChip(
          index,
          'Critical',
          Icons.cancel_rounded,
          AppColors.danger,
          currentStatus == 'Critical',
        ),
        const SizedBox(width: 5),
        _buildMiniStatusChip(
          index,
          'Not Applicable',
          Icons.do_not_disturb_on_rounded,
          AppColors.textTertiary,
          currentStatus == 'Not Applicable',
        ),
      ],
    );
  }

  Widget _buildMiniStatusChip(
    int index,
    String status,
    IconData icon,
    Color color,
    bool isSelected,
  ) {
    return Builder(
      builder: (context) => InkWell(
        onTap: () => _updateItemStatus(index, status),
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.16) : AppColors.adaptiveSurface(context),
            border: Border.all(
              color: isSelected ? color : AppColors.adaptiveBorder(context),
              width: isSelected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 16,
            color: isSelected ? color : AppColors.adaptiveTextMuted(context),
          ),
        ),
      ),
    );
  }

  Future<void> _saveChecklist() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final odo = double.tryParse(_odoController.text.trim()) ?? 0.0;
      final chk = widget.checklist ??
          (Get.arguments is VehicleChecklistModel ? Get.arguments as VehicleChecklistModel : null);

      final success = await _controller.saveChecklist(
        id: chk?.id,
        vehicleId: _selectedVehicleId,
        title: _titleController.text,
        inspectionDate: _dateController.text.trim(),
        odometer: odo,
        inspectionType: _selectedType,
        overallCondition: _overallCondition,
        overallNotes: _overallNotesController.text,
        items: _items,
      );

      if (success && mounted) {
        Get.back();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _AddChecklistItemDialog extends StatefulWidget {
  final String sectionName;
  const _AddChecklistItemDialog({required this.sectionName});

  @override
  State<_AddChecklistItemDialog> createState() => _AddChecklistItemDialogState();
}

class _AddChecklistItemDialogState extends State<_AddChecklistItemDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Item to ${widget.sectionName}'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Item Name',
          hintText: 'e.g. Spare Tire Pressure',
        ),
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (val) {
          if (val.trim().isNotEmpty) Navigator.pop(context, val.trim());
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(context, name);
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
