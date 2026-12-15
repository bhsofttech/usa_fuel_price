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
import '../../../data/models/emergency_assistance_model.dart';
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
  final _evCostCtrl = TextEditingController();
  String? _evReceiptPath;
  bool _recordEventExpense = true;
  bool _isSavingEvent = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _vehicleId = resolveDefaultVehicleId(
          _controller.activeVehicles,
          controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
        ) ??
        '';
    _prefillEventOdo();
  }

  void _prefillEventOdo() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _vehicleId);
    if (v != null && v.currentOdometer > 0 && _evOdoCtrl.text.trim().isEmpty) {
      _evOdoCtrl.text = v.currentOdometer.toStringAsFixed(0);
    }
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

  Future<void> _savePlan() async {
    if (_vehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (_coverageCtrl.text.trim().isEmpty) {
      _coverageCtrl.text = 'Towing, jump-start, tire change, lockout & fuel delivery';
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
    return EmptyVehicleBanner(
      message: 'Add an active vehicle first to save roadside records.',
      onVehicleAdded: () async {
        await _controller.loadAll();
        if (mounted && _controller.activeVehicles.isNotEmpty) {
          setState(() {
            _vehicleId = _controller.activeVehicles.first.id;
            _prefillEventOdo();
          });
        }
      },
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
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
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
                      label: 'Provider Name',
                      isRequired: true,
                      hint: 'e.g. Auto Club Roadside, Insurance Roadside',
                      controller: _providerCtrl,
                      onChanged: (_) => setState(() {}),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    QuickSuggestionChips(
                      options: AppConstants.usRoadsideProviders
                          .map(
                            (p) => QuickChipOption(
                              label: p,
                              selected:
                                  _providerCtrl.text.trim().toLowerCase() == p.toLowerCase(),
                              onTap: () => setState(() => _providerCtrl.text = p),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Provider Phone',
                      isRequired: true,
                      hint: 'e.g. (800) 555-0199',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Coverage Details (Optional)',
                      hint: 'Defaults to towing, jump-start, tire change & lockout',
                      controller: _coverageCtrl,
                      maxLines: 2,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                OptionalFormSection(
                  title: 'Membership, Dates & Cost (Optional)',
                  subtitle: 'Member #, plan name, expiry, towing limit & cost',
                  icon: Icons.tune_rounded,
                  iconColor: AppColors.warning,
                  children: [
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
                          child: SmartDateField(
                            label: 'Start Date',
                            isoController: _startCtrl,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2060),
                            allowClear: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SmartDateField(
                            label: 'Expiry Date',
                            isoController: _expCtrl,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2060),
                            allowClear: true,
                            onChanged: (dt) {
                              if (dt == null) setState(() => _planReminder = false);
                            },
                          ),
                        ),
                      ],
                    ),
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
                            hint: '0.00',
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
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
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
                          if (v != null) {
                            setState(() {
                              _vehicleId = v;
                              _prefillEventOdo();
                            });
                          }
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
                    CustomTextField(
                      label: 'Provider Name',
                      isRequired: true,
                      hint: 'e.g. Auto Club, Local Towing',
                      controller: _evProvCtrl,
                      onChanged: (_) => setState(() {}),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    QuickSuggestionChips(
                      options: AppConstants.usRoadsideProviders
                          .take(4)
                          .map(
                            (p) => QuickChipOption(
                              label: p,
                              selected: _evProvCtrl.text.trim().toLowerCase() == p.toLowerCase(),
                              onTap: () => setState(() => _evProvCtrl.text = p),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SmartDateField(
                            label: 'Date',
                            isoController: _evDateCtrl,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2060),
                            isRequired: true,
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
                      hint: '0.00',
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
