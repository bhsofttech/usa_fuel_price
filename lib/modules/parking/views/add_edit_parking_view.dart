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
import '../../../data/models/parking_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/parking_controller.dart';

class AddEditParkingView extends StatefulWidget {
  final ParkingSessionModel? session;

  const AddEditParkingView({super.key, this.session});

  @override
  State<AddEditParkingView> createState() => _AddEditParkingViewState();
}

class _AddEditParkingViewState extends State<AddEditParkingView> {
  final _formKey = GlobalKey<FormState>();
  final ParkingController _controller = Get.find<ParkingController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _vehicleId;
  late TextEditingController _locCtrl;
  late TextEditingController _addrCtrl;
  late String _parkingType;
  late TextEditingController _startDateCtrl;
  late TextEditingController _startTimeCtrl;
  late TextEditingController _endDateCtrl;
  late TextEditingController _endTimeCtrl;
  late TextEditingController _durCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _refCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Completed';
  String? _pmId;
  String? _pmName;
  String? _receiptPath;
  bool _recordAsExpense = true;
  bool _isSaving = false;
  List<PaymentMethodModel> _paymentMethods = [];
  ParkingSessionModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.session ?? (Get.arguments is ParkingSessionModel ? Get.arguments as ParkingSessionModel : null);
    final s = _editRec;

    _vehicleId = s?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _locCtrl = TextEditingController(text: s?.locationName ?? '');
    _addrCtrl = TextEditingController(text: s?.address ?? '');
    _parkingType = s?.parkingType ?? AppConstants.parkingTypes.first;
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: s?.startDate ?? AppFormatters.dateToIso(now));
    _startTimeCtrl = TextEditingController(text: s?.startTime ?? '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}');
    _endDateCtrl = TextEditingController(text: s?.endDate ?? AppFormatters.dateToIso(now));
    _endTimeCtrl = TextEditingController(text: s?.endTime ?? '');
    _durCtrl = TextEditingController(text: (s?.durationMinutes ?? 60).toString());
    _costCtrl = TextEditingController(text: s != null ? s.cost.toStringAsFixed(2) : '0.00');
    _refCtrl = TextEditingController(text: s?.referenceNumber ?? '');
    _notesCtrl = TextEditingController(text: s?.notes ?? '');
    _status = s?.status ?? 'Completed';
    _pmId = s?.paymentMethodId;
    _pmName = s?.paymentMethodName;
    _receiptPath = s?.receiptPath;
    _recordAsExpense = s == null || s.expenseId != null;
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
    _locCtrl.dispose();
    _addrCtrl.dispose();
    _startDateCtrl.dispose();
    _startTimeCtrl.dispose();
    _endDateCtrl.dispose();
    _endTimeCtrl.dispose();
    _durCtrl.dispose();
    _costCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(ctrl.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      setState(() {
        ctrl.text = AppFormatters.dateToIso(picked);
        _recalcDuration();
      });
    }
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final parts = ctrl.text.split(':');
    final initial = parts.length == 2
        ? TimeOfDay(
            hour: (int.tryParse(parts[0]) ?? 9).clamp(0, 23),
            minute: (int.tryParse(parts[1]) ?? 0).clamp(0, 59),
          )
        : TimeOfDay.now();
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        ctrl.text = '$hh:$mm';
        _recalcDuration();
      });
    }
  }

  void _recalcDuration() {
    if (_endDateCtrl.text.trim().isEmpty || _endTimeCtrl.text.trim().isEmpty) return;
    final start = DateTime.tryParse('${_startDateCtrl.text.trim()} ${_startTimeCtrl.text.trim()}:00');
    final end = DateTime.tryParse('${_endDateCtrl.text.trim()} ${_endTimeCtrl.text.trim()}:00');
    if (start != null && end != null && end.isAfter(start)) {
      _durCtrl.text = end.difference(start).inMinutes.toString();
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
    final model = ParkingSessionModel(
      id: _editRec?.id ?? IdGenerator.generate('park'),
      vehicleId: _vehicleId,
      locationName: _locCtrl.text.trim(),
      address: _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
      parkingType: _parkingType,
      startDate: _startDateCtrl.text.trim(),
      startTime: _startTimeCtrl.text.trim(),
      endDate: _status == 'Active' ? null : (_endDateCtrl.text.trim().isEmpty ? null : _endDateCtrl.text.trim()),
      endTime: _status == 'Active' ? null : (_endTimeCtrl.text.trim().isEmpty ? null : _endTimeCtrl.text.trim()),
      durationMinutes: _status == 'Active' ? 0 : (int.tryParse(_durCtrl.text.trim()) ?? 0),
      cost: double.tryParse(_costCtrl.text.trim()) ?? 0.0,
      paymentMethodId: _pmId,
      paymentMethodName: _pmName,
      referenceNumber: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
      receiptPath: _receiptPath,
      status: _status,
      reminderId: _editRec?.reminderId,
      expenseId: _editRec?.expenseId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveSession(model, isEdit: _editRec != null, recordAsExpense: _recordAsExpense && _status == 'Completed');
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
      appBar: AppBar(title: Text(isEdit ? 'Edit Parking Session' : 'Add Parking Session')),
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
                      child: Text('Add an active vehicle first to log a parking session.', style: TextStyle(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addVehicle);
                        await _controller.loadVehicles();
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
              title: 'Parking Session Details',
              icon: Icons.local_parking_rounded,
              iconColor: AppColors.accent,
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
                ],
                if (_controller.locations.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Pick Saved Location (Optional)'),
                    items: _controller.locations.map((l) => DropdownMenuItem(value: l.id, child: Text(l.locationName))).toList(),
                    onChanged: (id) {
                      final loc = _controller.locations.firstWhereOrNull((l) => l.id == id);
                      if (loc != null) {
                        setState(() {
                          _locCtrl.text = loc.locationName;
                          _addrCtrl.text = loc.address ?? '';
                          _parkingType = loc.parkingType;
                        });
                      }
                    },
                  ),
                ],
                const SizedBox(height: 12),
                CustomTextField(label: 'Location Name *', controller: _locCtrl, validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
                const SizedBox(height: 12),
                CustomTextField(label: 'Address (Optional)', controller: _addrCtrl),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Parking Type',
                        value: _parkingType,
                        items: AppConstants.parkingTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _parkingType = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Session Status',
                        value: _status,
                        items: const [
                          DropdownMenuItem(value: 'Active', child: Text('Active (Ongoing)')),
                          DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                        ],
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
                        label: 'Start Time *',
                        controller: _startTimeCtrl,
                        readOnly: true,
                        onTap: () => _pickTime(_startTimeCtrl),
                      ),
                    ),
                  ],
                ),
                if (_status == 'Completed') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'End Date',
                          controller: _endDateCtrl,
                          readOnly: true,
                          suffixIcon: _endDateCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () => setState(() => _endDateCtrl.clear()),
                                )
                              : null,
                          onTap: () => _pickDate(_endDateCtrl),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'End Time',
                          controller: _endTimeCtrl,
                          readOnly: true,
                          suffixIcon: _endTimeCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () => setState(() => _endTimeCtrl.clear()),
                                )
                              : null,
                          onTap: () => _pickTime(_endTimeCtrl),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Duration (Minutes)',
                          controller: _durCtrl,
                          keyboardType: TextInputType.number,
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Duration'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Parking Cost (${AppFormatters.currencySymbol})',
                          controller: _costCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Cost'),
                        ),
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
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    value: _recordAsExpense,
                    onChanged: (v) => setState(() => _recordAsExpense = v),
                  ),
                ],
                const SizedBox(height: 10),
                CustomTextField(label: 'Reference # (Opt)', controller: _refCtrl),
                const SizedBox(height: 12),
                AttachmentPickerWidget(label: 'Parking Receipt', filePath: _receiptPath, prefix: 'park', onChanged: (p) => setState(() => _receiptPath = p)),
                const SizedBox(height: 12),
                CustomTextField(label: 'Notes (Opt)', controller: _notesCtrl, maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Session' : 'Save Session',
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
