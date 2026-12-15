import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_reminder_model.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/reminder_controller.dart';

class AddEditReminderView extends StatefulWidget {
  final MaintenanceReminderModel? reminder;

  const AddEditReminderView({super.key, this.reminder});

  @override
  State<AddEditReminderView> createState() => _AddEditReminderViewState();
}

class _AddEditReminderViewState extends State<AddEditReminderView> {
  final _formKey = GlobalKey<FormState>();
  final ReminderController _controller = Get.find<ReminderController>();

  late String _selectedVehicleId;
  late TextEditingController _titleController;
  late String _selectedCategory;
  late String _selectedReminderType;
  late String _selectedPriority;
  late TextEditingController _dueOdoController;
  late TextEditingController _descController;
  DateTime? _selectedDueDate;

  String _recurrenceOption = 'none';
  final TextEditingController _recurrenceIntervalController = TextEditingController();
  bool _notificationEnabled = true;
  bool _isSaving = false;
  bool _titleManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    final rem = widget.reminder ??
        (Get.arguments is MaintenanceReminderModel ? Get.arguments as MaintenanceReminderModel : null);
    _titleManuallyEdited = rem != null;

    if (rem != null) {
      _selectedVehicleId = rem.vehicleId;
      _titleController = TextEditingController(text: rem.title);
      _selectedCategory = rem.category;
      _selectedReminderType = _normalizeReminderType(rem.reminderType);
      _selectedPriority = rem.priority;
      _dueOdoController = TextEditingController(
        text: rem.dueOdometer != null ? rem.dueOdometer!.toStringAsFixed(0) : '',
      );
      _descController = TextEditingController(text: rem.description ?? '');
      _selectedDueDate = rem.dueDate != null ? DateTime.tryParse(rem.dueDate!) : null;
      _notificationEnabled = rem.notificationEnabled;

      if (rem.recurrenceInterval != null && rem.recurrenceUnit != null) {
        _recurrenceIntervalController.text = rem.recurrenceInterval.toString();
        _recurrenceOption = _normalizeRecurrenceUnit(rem.recurrenceUnit!);
      }
    } else {
      _selectedVehicleId = resolveDefaultVehicleId(
            _controller.activeVehicles,
            controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
          ) ??
          '';
      _selectedCategory = AppConstants.defaultServiceCategories.first['name'] as String;
      _titleController = TextEditingController(text: _selectedCategory);
      _selectedReminderType = 'Date and Mileage-Based Reminder';
      _selectedPriority = 'Medium';
      _dueOdoController = TextEditingController();
      _descController = TextEditingController();
      _selectedDueDate = DateTime.now().add(const Duration(days: 90));
    }
  }

  String _normalizeReminderType(String raw) {
    if (raw == 'Date' || raw == 'Date-Based Reminder') return 'Date-Based Reminder';
    if (raw == 'Mileage' || raw == 'Mileage-Based Reminder') return 'Mileage-Based Reminder';
    return 'Date and Mileage-Based Reminder';
  }

  String _normalizeRecurrenceUnit(String raw) {
    switch (raw.toLowerCase()) {
      case 'days':
        return 'Days';
      case 'weeks':
        return 'Weeks';
      case 'months':
      case 'both':
        return 'Months';
      case 'years':
        return 'Years';
      case 'miles':
      case 'mileage':
        return 'Miles';
      case 'kilometers':
        return 'Kilometers';
      default:
        return 'none';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dueOdoController.dispose();
    _descController.dispose();
    _recurrenceIntervalController.dispose();
    super.dispose();
  }

  double? _getCurrentVehicleOdometer() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
    return v?.currentOdometer;
  }

  bool get _usesDate =>
      _selectedReminderType == 'Date-Based Reminder' ||
      _selectedReminderType == 'Date and Mileage-Based Reminder';

  bool get _usesMileage =>
      _selectedReminderType == 'Mileage-Based Reminder' ||
      _selectedReminderType == 'Date and Mileage-Based Reminder';

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.reminder != null || Get.arguments is MaintenanceReminderModel;
    final maintCtrl = Get.isRegistered<MaintenanceController>()
        ? Get.find<MaintenanceController>()
        : Get.put(MaintenanceController());

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Reminder' : 'Add Service Reminder'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = _controller.activeVehicles;
          if (_selectedVehicleId.isEmpty && vehicles.isNotEmpty) {
            _selectedVehicleId = resolveDefaultVehicleId(
                  vehicles,
                  controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
                ) ??
                vehicles.first.id;
          }
          final currOdo = _getCurrentVehicleOdometer();
          final catNames = maintCtrl.categories.map((c) => c.name).toSet().toList();
          if (!catNames.contains(_selectedCategory)) {
            catNames.insert(0, _selectedCategory);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 36),
            children: [
              if (vehicles.isEmpty)
                EmptyVehicleBanner(
                  message: 'No active vehicles found. Add a vehicle first.',
                  onVehicleAdded: () => _controller.loadVehicles(),
                ),

              FormSectionCard(
                title: 'Vehicle & Service',
                icon: Icons.notifications_active_rounded,
                iconColor: AppColors.warning,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    isRequired: true,
                    value: _selectedVehicleId.isNotEmpty ? _selectedVehicleId : null,
                    items: vehicles
                        .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                        .toList(),
                    validator: (v) => (v == null || v.isEmpty) ? 'Please select a vehicle' : null,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedVehicleId = val);
                    },
                  ),
                  if (currOdo != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Current odometer: ${Formatters.distance(currOdo)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.adaptiveTextSecondary(context),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Service Category',
                    isRequired: true,
                    value: _selectedCategory,
                    items: catNames.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedCategory = val;
                          if (!_titleManuallyEdited || _titleController.text.trim().isEmpty) {
                            _titleController.text = val;
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Reminder Title',
                    isRequired: true,
                    hint: 'Auto-fills from category or type custom title',
                    controller: _titleController,
                    onChanged: (val) => _titleManuallyEdited = val.trim().isNotEmpty,
                    validator: (val) => AppValidators.required(val, 'Title'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'When Is It Due?',
                icon: Icons.event_available_rounded,
                children: [
                  CustomDropdown<String>(
                    label: 'Reminder Type',
                    isRequired: true,
                    value: _selectedReminderType,
                    items: const [
                      DropdownMenuItem(value: 'Date-Based Reminder', child: Text('By Date')),
                      DropdownMenuItem(value: 'Mileage-Based Reminder', child: Text('By Odometer')),
                      DropdownMenuItem(
                        value: 'Date and Mileage-Based Reminder',
                        child: Text('Date & Odometer (whichever comes first)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedReminderType = val);
                    },
                  ),
                  if (_usesDate) ...[
                    const SizedBox(height: 12),
                    SmartDateField(
                      label: 'Due Date',
                      hint: 'Select due date',
                      value: _selectedDueDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      isRequired: true,
                      quickDates: [
                        (label: '+1 Mo', date: DateTime.now().add(const Duration(days: 30))),
                        (label: '+3 Mo', date: DateTime.now().add(const Duration(days: 90))),
                        (label: '+6 Mo', date: DateTime.now().add(const Duration(days: 180))),
                        (label: '+1 Yr', date: DateTime.now().add(const Duration(days: 365))),
                      ],
                      onChanged: (picked) => setState(() => _selectedDueDate = picked),
                    ),
                  ],
                  if (_usesMileage) ...[
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Target Odometer (${AppFormatters.distanceUnit})',
                      isRequired: true,
                      hint: 'e.g. 60000',
                      controller: _dueOdoController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        if (_usesMileage) {
                          return AppValidators.positiveNumber(
                            val,
                            'Target odometer',
                            allowZero: false,
                          );
                        }
                        return null;
                      },
                    ),
                    QuickSuggestionChips(
                      options: [3000, 5000, 7500, 10000].map((offset) {
                        final base = currOdo ?? 0.0;
                        final target = (base + offset).round();
                        return QuickChipOption(
                          label: '+${offset ~/ 1000}${offset % 1000 == 0 ? 'k' : '.5k'} ($target)',
                          selected: _dueOdoController.text.trim() == target.toString(),
                          onTap: () => setState(() => _dueOdoController.text = target.toString()),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Priority',
                    isRequired: true,
                    value: _selectedPriority,
                    items: const [
                      DropdownMenuItem(value: 'Critical', child: Text('Critical (Urgent)')),
                      DropdownMenuItem(value: 'High', child: Text('High')),
                      DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'Low', child: Text('Low')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPriority = val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'Repeat & Notifications',
                icon: Icons.repeat_rounded,
                children: [
                  QuickSuggestionChips(
                    caption: 'Quick Repeat Presets',
                    options: [
                      QuickChipOption(
                        label: 'One-time',
                        selected: _recurrenceOption == 'none',
                        onTap: () => setState(() {
                          _recurrenceOption = 'none';
                          _recurrenceIntervalController.clear();
                        }),
                      ),
                      QuickChipOption(
                        label: '6 Mo',
                        selected: _recurrenceOption == 'Months' &&
                            _recurrenceIntervalController.text.trim() == '6',
                        onTap: () => setState(() {
                          _recurrenceOption = 'Months';
                          _recurrenceIntervalController.text = '6';
                        }),
                      ),
                      QuickChipOption(
                        label: '1 Yr',
                        selected: _recurrenceOption == 'Years' &&
                            _recurrenceIntervalController.text.trim() == '1',
                        onTap: () => setState(() {
                          _recurrenceOption = 'Years';
                          _recurrenceIntervalController.text = '1';
                        }),
                      ),
                      QuickChipOption(
                        label: '5,000 mi',
                        selected: _recurrenceOption == 'Miles' &&
                            _recurrenceIntervalController.text.trim() == '5000',
                        onTap: () => setState(() {
                          _recurrenceOption = 'Miles';
                          _recurrenceIntervalController.text = '5000';
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomDropdown<String>(
                    label: 'Repeat Rule',
                    value: _recurrenceOption,
                    items: const [
                      DropdownMenuItem(value: 'none', child: Text('One-time reminder')),
                      DropdownMenuItem(value: 'Days', child: Text('Every X Days')),
                      DropdownMenuItem(value: 'Weeks', child: Text('Every X Weeks')),
                      DropdownMenuItem(value: 'Months', child: Text('Every X Months')),
                      DropdownMenuItem(value: 'Years', child: Text('Every X Years')),
                      DropdownMenuItem(value: 'Miles', child: Text('Every X Miles')),
                      DropdownMenuItem(value: 'Kilometers', child: Text('Every X Kilometers')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _recurrenceOption = val);
                    },
                  ),
                  if (_recurrenceOption != 'none') ...[
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Repeat Every ($_recurrenceOption)',
                      isRequired: true,
                      hint: (_recurrenceOption == 'Miles' || _recurrenceOption == 'Kilometers')
                          ? 'e.g. 5000'
                          : 'e.g. 6',
                      controller: _recurrenceIntervalController,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (_recurrenceOption != 'none') {
                          return AppValidators.positiveNumber(
                            val,
                            'Repeat interval',
                            allowZero: false,
                          );
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Local Notification Alert',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Show reminder notifications on this device',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _notificationEnabled,
                    onChanged: (val) => setState(() => _notificationEnabled = val),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: const EdgeInsets.all(16),
                child: CustomTextField(
                  label: 'Notes (Optional)',
                  hint: 'Parts needed, oil grade, reminders...',
                  controller: _descController,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Reminder' : 'Save Reminder',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveReminder,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    if (_usesDate && _selectedDueDate == null) {
      AppFeedback.showWarning('Please select a due date.');
      return;
    }

    setState(() => _isSaving = true);
    final rem = widget.reminder ??
        (Get.arguments is MaintenanceReminderModel ? Get.arguments as MaintenanceReminderModel : null);

    final dueOdo = _usesMileage && _dueOdoController.text.trim().isNotEmpty
        ? double.tryParse(_dueOdoController.text.trim())
        : null;
    final recurrenceInterval =
        _recurrenceOption != 'none' && _recurrenceIntervalController.text.trim().isNotEmpty
            ? int.tryParse(_recurrenceIntervalController.text.trim())
            : null;

    final success = await _controller.saveReminder(
      id: rem?.id,
      vehicleId: _selectedVehicleId,
      title: _titleController.text,
      category: _selectedCategory,
      description: _descController.text,
      priority: _selectedPriority,
      dueDate: _usesDate ? _selectedDueDate?.toIso8601String().split('T').first : null,
      dueOdometer: dueOdo,
      reminderType: _selectedReminderType,
      recurrenceInterval: recurrenceInterval,
      recurrenceUnit: _recurrenceOption != 'none' ? _recurrenceOption : null,
      notificationEnabled: _notificationEnabled,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
