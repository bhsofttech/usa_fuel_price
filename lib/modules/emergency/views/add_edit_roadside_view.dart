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
import '../../../routes/app_routes.dart';
import '../controllers/emergency_assistance_controller.dart';

class AddEditRoadsideView extends StatefulWidget {
  const AddEditRoadsideView({super.key});

  @override
  State<AddEditRoadsideView> createState() => _AddEditRoadsideViewState();
}

class _AddEditRoadsideViewState extends State<AddEditRoadsideView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _planFormKey = GlobalKey<FormState>();
  final _eventFormKey = GlobalKey<FormState>();
  final EmergencyAssistanceController _controller = Get.find<EmergencyAssistanceController>();

  late String _vehicleId;

  // Plan controllers
  final _providerCtrl = TextEditingController();
  final _memberCtrl = TextEditingController();
  final _planNameCtrl = TextEditingController();
  final _startCtrl = TextEditingController(text: AppFormatters.dateToIso(DateTime.now()));
  final _expCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _coverageCtrl = TextEditingController();
  final _towingLimitCtrl = TextEditingController();
  final _planCostCtrl = TextEditingController();
  String? _planDocPath;
  bool _planReminder = false;
  bool _recordPlanExpense = true;
  bool _isSavingPlan = false;

  // Event controllers
  final _evProvCtrl = TextEditingController();
  final _evDateCtrl = TextEditingController(text: AppFormatters.dateToIso(DateTime.now()));
  final _evOdoCtrl = TextEditingController();
  String _evType = AppConstants.assistanceTypes.first;
  final _evLocCtrl = TextEditingController();
  final _evDescCtrl = TextEditingController();
  final _evCostCtrl = TextEditingController(text: '0.00');
  String? _evReceiptPath;
  bool _recordEventExpense = true;
  bool _isSavingEvent = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _vehicleId = _controller.activeVehicles.isNotEmpty
        ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
        : '';
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _providerCtrl.dispose();
    _memberCtrl.dispose();
    _planNameCtrl.dispose();
    _startCtrl.dispose();
    _expCtrl.dispose();
    _phoneCtrl.dispose();
    _coverageCtrl.dispose();
    _towingLimitCtrl.dispose();
    _planCostCtrl.dispose();
    _evProvCtrl.dispose();
    _evDateCtrl.dispose();
    _evOdoCtrl.dispose();
    _evLocCtrl.dispose();
    _evDescCtrl.dispose();
    _evCostCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(ctrl.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2060),
    );
    if (picked != null) setState(() => ctrl.text = AppFormatters.dateToIso(picked));
  }

  Future<void> _savePlan() async {
    if (_vehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_planFormKey.currentState!.validate()) return;
    setState(() => _isSavingPlan = true);
    final now = DateTime.now().toIso8601String();
    final plan = RoadsideAssistancePlanModel(
      id: IdGenerator.generate('rplan'),
      vehicleId: _vehicleId,
      providerName: _providerCtrl.text.trim(),
      membershipNumber: _memberCtrl.text.trim().isEmpty ? null : _memberCtrl.text.trim(),
      planName: _planNameCtrl.text.trim().isEmpty ? null : _planNameCtrl.text.trim(),
      startDate: _startCtrl.text.trim().isEmpty ? null : _startCtrl.text.trim(),
      expiryDate: _expCtrl.text.trim().isEmpty ? null : _expCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      coverageDetails: _coverageCtrl.text.trim(),
      towingLimit: double.tryParse(_towingLimitCtrl.text.trim()),
      planCost: double.tryParse(_planCostCtrl.text.trim()),
      documentPath: _planDocPath,
      reminderEnabled: _planReminder,
      createdAt: now,
      updatedAt: now,
    );
    final ok = await _controller.savePlan(plan, recordAsExpense: _recordPlanExpense);
    if (mounted) {
      setState(() => _isSavingPlan = false);
      if (ok) Get.back();
    }
  }

  Future<void> _saveEvent() async {
    if (_vehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_eventFormKey.currentState!.validate()) return;
    setState(() => _isSavingEvent = true);
    final now = DateTime.now().toIso8601String();
    final ev = RoadsideAssistanceEventModel(
      id: IdGenerator.generate('rev'),
      vehicleId: _vehicleId,
      providerName: _evProvCtrl.text.trim(),
      assistanceDate: _evDateCtrl.text.trim(),
      odometer: double.tryParse(_evOdoCtrl.text.trim()),
      assistanceType: _evType,
      location: _evLocCtrl.text.trim(),
      description: _evDescCtrl.text.trim(),
      serviceCost: double.tryParse(_evCostCtrl.text.trim()) ?? 0.0,
      receiptPath: _evReceiptPath,
      createdAt: now,
      updatedAt: now,
    );
    final ok = await _controller.saveEvent(ev, recordAsExpense: _recordEventExpense);
    if (mounted) {
      setState(() => _isSavingEvent = false);
      if (ok) Get.back();
    }
  }

  Widget _emptyVehicleBanner() {
    if (_controller.activeVehicles.isNotEmpty) return const SizedBox.shrink();
    return Container(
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
            child: Text('Add an active vehicle first to save roadside records.', style: TextStyle(fontSize: 13)),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _controller.activeVehicles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Roadside Assistance'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [Tab(text: 'Assistance Plan'), Tab(text: 'Assistance Event')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          Form(
            key: _planFormKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _emptyVehicleBanner(),
                FormSectionCard(
                  title: 'Roadside Plan Details',
                  icon: Icons.support_agent_rounded,
                  iconColor: AppColors.warning,
                  children: [
                    if (vehicles.isNotEmpty) ...[
                      CustomDropdown<String>(
                        label: 'Vehicle *',
                        value: vehicles.any((v) => v.id == _vehicleId) ? _vehicleId : vehicles.first.id,
                        items: vehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _vehicleId = v);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    CustomTextField(
                      label: 'Provider Name *',
                      hint: 'e.g. AAA, Allstate Motor Club, GEICO',
                      controller: _providerCtrl,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: AppConstants.usRoadsideProviders
                          .map(
                            (p) => ActionChip(
                              label: Text(p, style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(() => _providerCtrl.text = p),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Provider Phone *',
                      hint: 'e.g. (800) 222-4357',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(label: 'Membership #', controller: _memberCtrl)),
                        const SizedBox(width: 12),
                        Expanded(child: CustomTextField(label: 'Plan Name', controller: _planNameCtrl)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Start Date',
                            controller: _startCtrl,
                            readOnly: true,
                            suffixIcon: _startCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, size: 18),
                                    onPressed: () => setState(() => _startCtrl.clear()),
                                  )
                                : null,
                            onTap: () => _pickDate(_startCtrl),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Expiry Date',
                            controller: _expCtrl,
                            readOnly: true,
                            suffixIcon: _expCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, size: 18),
                                    onPressed: () => setState(() {
                                      _expCtrl.clear();
                                      _planReminder = false;
                                    }),
                                  )
                                : null,
                            onTap: () => _pickDate(_expCtrl),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Coverage Details *', controller: _coverageCtrl, maxLines: 2, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Towing Limit (${AppFormatters.distanceUnit})',
                            controller: _towingLimitCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) => AppValidators.optionalPositiveNumber(v, 'Towing limit'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Plan Cost (${AppFormatters.currencySymbol})',
                            controller: _planCostCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) => AppValidators.optionalPositiveNumber(v, 'Plan cost'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(label: 'Plan Document', filePath: _planDocPath, prefix: 'rplan', onChanged: (p) => setState(() => _planDocPath = p)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Renewal Reminder', style: TextStyle(fontSize: 13)),
                      subtitle: Text(
                        _expCtrl.text.trim().isEmpty ? 'Set an Expiry Date above to enable' : 'Remind before expiry',
                        style: const TextStyle(fontSize: 11),
                      ),
                      value: _planReminder,
                      onChanged: (v) {
                        if (v && _expCtrl.text.trim().isEmpty) {
                          AppFeedback.showWarning('Set an Expiry Date first to enable renewal reminders.');
                          return;
                        }
                        setState(() => _planReminder = v);
                      },
                    ),
                    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13)), value: _recordPlanExpense, onChanged: (v) => setState(() => _recordPlanExpense = v)),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Save Roadside Plan',
                  isLoading: _isSavingPlan,
                  isFullWidth: true,
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: _savePlan,
                ),
              ],
            ),
          ),
          Form(
            key: _eventFormKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _emptyVehicleBanner(),
                FormSectionCard(
                  title: 'Roadside Assistance Event',
                  icon: Icons.car_repair_rounded,
                  iconColor: AppColors.accent,
                  children: [
                    if (vehicles.isNotEmpty) ...[
                      CustomDropdown<String>(
                        label: 'Vehicle *',
                        value: vehicles.any((v) => v.id == _vehicleId) ? _vehicleId : vehicles.first.id,
                        items: vehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _vehicleId = v);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    CustomDropdown<String>(
                      label: 'Assistance Type *',
                      value: _evType,
                      items: AppConstants.assistanceTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _evType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Provider Name *', controller: _evProvCtrl, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Date *',
                            controller: _evDateCtrl,
                            readOnly: true,
                            onTap: () => _pickDate(_evDateCtrl),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Odometer (${AppFormatters.distanceUnit})',
                            controller: _evOdoCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) => AppValidators.optionalPositiveNumber(v, 'Odometer'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Location *', controller: _evLocCtrl, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Description *', controller: _evDescCtrl, maxLines: 2, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Service Cost (${AppFormatters.currencySymbol})',
                      controller: _evCostCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => AppValidators.optionalPositiveNumber(v, 'Service cost'),
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(label: 'Receipt Attachment', filePath: _evReceiptPath, prefix: 'rev', onChanged: (p) => setState(() => _evReceiptPath = p)),
                    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13)), value: _recordEventExpense, onChanged: (v) => setState(() => _recordEventExpense = v)),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Save Assistance Event',
                  isLoading: _isSavingEvent,
                  isFullWidth: true,
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: _saveEvent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
