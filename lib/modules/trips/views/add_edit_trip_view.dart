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
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../controllers/trip_controller.dart';

class AddEditTripView extends StatefulWidget {
  final VehicleTripModel? trip;

  const AddEditTripView({super.key, this.trip});

  @override
  State<AddEditTripView> createState() => _AddEditTripViewState();
}

class _AddEditTripViewState extends State<AddEditTripView> {
  final _formKey = GlobalKey<FormState>();
  final TripController _controller = Get.find<TripController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _vehicleId;
  late TextEditingController _nameCtrl;
  late String _tripType;
  late TextEditingController _customTypeCtrl;
  late TextEditingController _startDateCtrl;
  late TextEditingController _startTimeCtrl;
  late TextEditingController _endDateCtrl;
  late TextEditingController _endTimeCtrl;
  late TextEditingController _startLocCtrl;
  late TextEditingController _destCtrl;
  late TextEditingController _startOdoCtrl;
  late TextEditingController _endOdoCtrl;
  late TextEditingController _distCtrl;
  String _distUnit = 'Miles';
  late TextEditingController _purposeCtrl;
  late TextEditingController _fuelCostCtrl;
  late TextEditingController _tollCostCtrl;
  late TextEditingController _parkingCostCtrl;
  late TextEditingController _otherCostCtrl;
  late TextEditingController _notesCtrl;

  String? _startTimeRaw;
  String? _endTimeRaw;
  String? _attachmentPath;
  String? _pmId;
  String? _pmName;
  List<PaymentMethodModel> _paymentMethods = [];
  bool _recordAsExpense = false;
  bool _isSaving = false;
  bool _nameManuallyEdited = false;
  bool _endOdoManuallyEdited = false;
  VehicleTripModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.trip ?? (Get.arguments is VehicleTripModel ? Get.arguments as VehicleTripModel : null);
    final t = _editRec;
    _nameManuallyEdited = t != null;
    _endOdoManuallyEdited = t?.endOdometer != null;

    _vehicleId = t?.vehicleId ??
        (resolveDefaultVehicleId(
              _controller.activeVehicles,
              controllerFilterVehicleId: _controller.selectedVehicleFilter.value,
            ) ??
            '');
    final veh = _controller.activeVehicles.firstWhereOrNull((v) => v.id == _vehicleId);

    if (t != null && !AppConstants.tripTypes.contains(t.tripType)) {
      _tripType = 'Other';
      _customTypeCtrl = TextEditingController(text: t.tripType);
    } else {
      _tripType = t?.tripType ?? AppConstants.tripTypes.first;
      _customTypeCtrl = TextEditingController();
    }
    _nameCtrl = TextEditingController(text: t?.tripName ?? '');
    final now = DateTime.now();
    _startDateCtrl = TextEditingController(text: t?.startDate ?? AppFormatters.dateToIso(now));
    _startTimeRaw = t?.startTime ?? '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _startTimeCtrl = TextEditingController(text: AppFormatters.formatTime(_startTimeRaw));
    _endDateCtrl = TextEditingController(text: t?.endDate ?? AppFormatters.dateToIso(now));
    _endTimeRaw = t?.endTime;
    _endTimeCtrl = TextEditingController(text: AppFormatters.formatTime(_endTimeRaw));
    _startLocCtrl = TextEditingController(text: t?.startLocation ?? '');
    _destCtrl = TextEditingController(text: t?.destination ?? '');
    final startOdo = t?.startOdometer ?? veh?.currentOdometer ?? 0;
    _startOdoCtrl = TextEditingController(text: startOdo > 0 ? startOdo.toStringAsFixed(0) : '');
    _endOdoCtrl = TextEditingController(text: t?.endOdometer?.toStringAsFixed(0) ?? '');
    _distCtrl = TextEditingController(text: t != null ? t.totalDistance.toStringAsFixed(1) : '');
    _distUnit = t?.distanceUnit ?? (AppFormatters.distanceUnit == 'km' ? 'Kilometers' : 'Miles');
    _purposeCtrl = TextEditingController(text: t?.purpose ?? '');
    _fuelCostCtrl = TextEditingController(text: t != null && t.fuelCost > 0 ? t.fuelCost.toStringAsFixed(2) : '');
    _tollCostCtrl = TextEditingController(text: t != null && t.tollCost > 0 ? t.tollCost.toStringAsFixed(2) : '');
    _parkingCostCtrl = TextEditingController(text: t != null && t.parkingCost > 0 ? t.parkingCost.toStringAsFixed(2) : '');
    _otherCostCtrl = TextEditingController(text: t != null && t.otherCost > 0 ? t.otherCost.toStringAsFixed(2) : '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _attachmentPath = t?.attachmentPath;
    _pmId = t?.paymentMethodId;
    _pmName = t?.paymentMethodName;
    _recordAsExpense = t?.expenseId != null;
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
    _nameCtrl.dispose();
    _customTypeCtrl.dispose();
    _startDateCtrl.dispose();
    _startTimeCtrl.dispose();
    _endDateCtrl.dispose();
    _endTimeCtrl.dispose();
    _startLocCtrl.dispose();
    _destCtrl.dispose();
    _startOdoCtrl.dispose();
    _endOdoCtrl.dispose();
    _distCtrl.dispose();
    _purposeCtrl.dispose();
    _fuelCostCtrl.dispose();
    _tollCostCtrl.dispose();
    _parkingCostCtrl.dispose();
    _otherCostCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncAutoTripName() {
    if (_nameManuallyEdited) return;
    final start = _startLocCtrl.text.trim();
    final dest = _destCtrl.text.trim();
    if (start.isNotEmpty && dest.isNotEmpty) {
      _nameCtrl.text = '$start -> $dest';
    } else if (dest.isNotEmpty) {
      _nameCtrl.text = '$_tripType: $dest';
    } else if (start.isNotEmpty) {
      _nameCtrl.text = '$_tripType from $start';
    }
  }

  void _recalcDistance() {
    final start = double.tryParse(_startOdoCtrl.text.trim());
    final end = double.tryParse(_endOdoCtrl.text.trim());
    if (start != null && end != null && end >= start) {
      _distCtrl.text = (end - start).toStringAsFixed(1);
    }
    setState(() {});
  }

  void _onDistanceChanged() {
    if (!_endOdoManuallyEdited) {
      final start = double.tryParse(_startOdoCtrl.text.trim());
      final dist = double.tryParse(_distCtrl.text.trim());
      if (start != null && dist != null && dist > 0) {
        _endOdoCtrl.text = (start + dist).toStringAsFixed(0);
      }
    }
    setState(() {});
  }

  double get _totalCost {
    final f = double.tryParse(_fuelCostCtrl.text.trim()) ?? 0.0;
    final t = double.tryParse(_tollCostCtrl.text.trim()) ?? 0.0;
    final p = double.tryParse(_parkingCostCtrl.text.trim()) ?? 0.0;
    final o = double.tryParse(_otherCostCtrl.text.trim()) ?? 0.0;
    return f + t + p + o;
  }

  Future<void> _pickTime(TextEditingController ctrl, {required bool isStart}) async {
    final raw = isStart ? _startTimeRaw : _endTimeRaw;
    final parts = (raw ?? '').split(':');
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
      final rawStr = '$hh:$mm';
      setState(() {
        if (isStart) {
          _startTimeRaw = rawStr;
        } else {
          _endTimeRaw = rawStr;
        }
        ctrl.text = AppFormatters.formatTime(rawStr);
      });
    }
  }

  Future<void> _save() async {
    if (_vehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      _syncAutoTripName();
      if (_nameCtrl.text.trim().isEmpty) {
        _nameCtrl.text = '$_tripType Trip';
      }
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final effectiveType = (_tripType == 'Other' && _customTypeCtrl.text.trim().isNotEmpty)
        ? _customTypeCtrl.text.trim()
        : _tripType;

    final startOdo = double.tryParse(_startOdoCtrl.text.trim()) ?? 0.0;
    final endOdo = double.tryParse(_endOdoCtrl.text.trim());
    final dist = double.tryParse(_distCtrl.text.trim()) ??
        (endOdo != null && endOdo >= startOdo ? endOdo - startOdo : 0.0);

    final model = VehicleTripModel(
      id: _editRec?.id ?? IdGenerator.generate('trip'),
      vehicleId: _vehicleId,
      tripName: _nameCtrl.text.trim(),
      tripType: effectiveType,
      startDate: _startDateCtrl.text.trim(),
      startTime: (_startTimeRaw == null || _startTimeRaw!.isEmpty) ? null : _startTimeRaw,
      endDate: _endDateCtrl.text.trim().isEmpty ? null : _endDateCtrl.text.trim(),
      endTime: (_endTimeRaw == null || _endTimeRaw!.isEmpty) ? null : _endTimeRaw,
      startLocation: _startLocCtrl.text.trim(),
      destination: _destCtrl.text.trim(),
      startOdometer: startOdo,
      endOdometer: endOdo,
      totalDistance: dist,
      distanceUnit: _distUnit,
      purpose: _purposeCtrl.text.trim().isEmpty ? null : _purposeCtrl.text.trim(),
      fuelCost: double.tryParse(_fuelCostCtrl.text.trim()) ?? 0.0,
      tollCost: double.tryParse(_tollCostCtrl.text.trim()) ?? 0.0,
      parkingCost: double.tryParse(_parkingCostCtrl.text.trim()) ?? 0.0,
      otherCost: double.tryParse(_otherCostCtrl.text.trim()) ?? 0.0,
      totalCost: _totalCost,
      paymentMethodId: _pmId,
      paymentMethodName: _pmName,
      attachmentPath: _attachmentPath,
      expenseId: _editRec?.expenseId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.saveTrip(model, isEdit: _editRec != null, recordAsExpense: _recordAsExpense);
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
    final hasExtraCostsOrNotes = _totalCost > 0 ||
        _purposeCtrl.text.isNotEmpty ||
        _notesCtrl.text.isNotEmpty ||
        _attachmentPath != null ||
        _recordAsExpense;
    final recentLocations = <String>[
      ..._controller.trips.map((tr) => tr.startLocation.trim()),
      ..._controller.trips.map((tr) => tr.destination.trim()),
      'Home',
      'Work',
      'Airport',
      'Client Site',
    ].where((s) => s.isNotEmpty).toSet().take(6).toList();

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Trip' : 'Add Trip')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          children: [
            if (dropdownVehicles.isEmpty)
              EmptyVehicleBanner(
                message: 'Add an active vehicle first to log a trip.',
                onVehicleAdded: () async {
                  await _controller.loadVehicles();
                  if (mounted && _controller.activeVehicles.isNotEmpty) {
                    setState(() => _vehicleId = _controller.activeVehicles.first.id);
                  }
                },
              ),
            FormSectionCard(
              title: 'Trip & Route Details',
              icon: Icons.route_rounded,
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
                      if (v != null) {
                        final matched = dropdownVehicles.firstWhereOrNull((x) => x.id == v);
                        setState(() {
                          _vehicleId = v;
                          if (matched != null && matched.currentOdometer > 0 && !isEdit) {
                            _startOdoCtrl.text = matched.currentOdometer.toStringAsFixed(0);
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomDropdown<String>(
                  label: 'Trip Type',
                  isRequired: true,
                  value: _tripType,
                  items: AppConstants.tripTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _tripType = v;
                        _syncAutoTripName();
                      });
                    }
                  },
                ),
                if (!isEdit)
                  QuickSuggestionChips(
                    options: ['Personal', 'Business', 'Commute', 'Medical', 'Road Trip']
                        .where((t) => AppConstants.tripTypes.contains(t))
                        .map(
                          (t) => QuickChipOption(
                            label: t,
                            selected: _tripType == t,
                            onTap: () => setState(() {
                              _tripType = t;
                              _syncAutoTripName();
                            }),
                          ),
                        )
                        .toList(),
                  ),
                if (_tripType == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Trip Type', controller: _customTypeCtrl),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Location',
                        isRequired: true,
                        hint: 'e.g. Home',
                        controller: _startLocCtrl,
                        onChanged: (_) => setState(() => _syncAutoTripName()),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Destination',
                        isRequired: true,
                        hint: 'e.g. Work, Client',
                        controller: _destCtrl,
                        onChanged: (_) => setState(() => _syncAutoTripName()),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                if (!isEdit && recentLocations.isNotEmpty)
                  QuickSuggestionChips(
                    caption: 'Quick Route Points (Tap to fill Start -> Dest)',
                    options: recentLocations.map((loc) {
                      return QuickChipOption(
                        label: loc,
                        onTap: () => setState(() {
                          if (_startLocCtrl.text.trim().isEmpty) {
                            _startLocCtrl.text = loc;
                          } else {
                            _destCtrl.text = loc;
                          }
                          _syncAutoTripName();
                        }),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Trip Name',
                  isRequired: true,
                  hint: 'Auto-fills from Start -> Destination',
                  controller: _nameCtrl,
                  onChanged: (v) => _nameManuallyEdited = v.trim().isNotEmpty,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SmartDateField(
                        label: 'Start Date',
                        isoController: _startDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2050),
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Time',
                        controller: _startTimeCtrl,
                        readOnly: true,
                        suffixIcon: _startTimeCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () => setState(() {
                                  _startTimeRaw = null;
                                  _startTimeCtrl.clear();
                                }),
                              )
                            : null,
                        onTap: () => _pickTime(_startTimeCtrl, isStart: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SmartDateField(
                        label: 'End Date',
                        isoController: _endDateCtrl,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2050),
                        allowClear: true,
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
                                onPressed: () => setState(() {
                                  _endTimeRaw = null;
                                  _endTimeCtrl.clear();
                                }),
                              )
                            : null,
                        onTap: () => _pickTime(_endTimeCtrl, isStart: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start Odometer *',
                        hint: '0',
                        controller: _startOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? null
                            : AppValidators.positiveNumber(v, 'Start odometer', allowZero: true),
                        onChanged: (_) => _recalcDistance(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'End Odometer',
                        hint: 'Auto or enter',
                        controller: _endOdoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.optionalPositiveNumber(v, 'End odometer'),
                        onChanged: (v) {
                          _endOdoManuallyEdited = v.trim().isNotEmpty;
                          _recalcDistance();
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
                        label: 'Total Distance',
                        isRequired: true,
                        hint: 'e.g. 24.5',
                        controller: _distCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Total distance'),
                        onChanged: (_) => _onDistanceChanged(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Unit',
                        value: _distUnit,
                        items: const [
                          DropdownMenuItem(value: 'Miles', child: Text('Miles')),
                          DropdownMenuItem(value: 'Kilometers', child: Text('Kilometers')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _distUnit = v);
                        },
                      ),
                    ),
                  ],
                ),
                if (_tripType == 'Business' || _tripType == 'Medical' || _tripType == 'Charity') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.request_quote_outlined, color: AppColors.success, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Est. IRS Deduction: ${Formatters.currency(AppFormatters.estimateIrsDeduction(distance: double.tryParse(_distCtrl.text.trim()) ?? 0, distanceUnit: _distUnit, tripType: _tripType))} (add Purpose & End Odometer for audit logs)',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.success),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: hasExtraCostsOrNotes,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Trip Costs, Purpose & Notes (Optional)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_totalCost > 0)
                      Text(
                        Formatters.currency(_totalCost),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.adaptivePrimaryIcon(context)),
                      ),
                  ],
                ),
                children: [
                  const SizedBox(height: 6),
                  CustomTextField(
                    label: (_tripType == 'Business' || _tripType == 'Medical' || _tripType == 'Charity')
                        ? 'Trip Purpose (Recommended for IRS Log)'
                        : 'Trip Purpose (Optional)',
                    hint: 'e.g. Client site visit, delivery route, clinic appointment',
                    controller: _purposeCtrl,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Fuel (${AppFormatters.currencySymbol})',
                          hint: '0.00',
                          controller: _fuelCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Fuel cost'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Tolls (${AppFormatters.currencySymbol})',
                          hint: '0.00',
                          controller: _tollCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Toll cost'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Parking (${AppFormatters.currencySymbol})',
                          hint: '0.00',
                          controller: _parkingCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Parking cost'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Other (${AppFormatters.currencySymbol})',
                          hint: '0.00',
                          controller: _otherCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Other cost'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Total Trip Cost: ${Formatters.currency(_totalCost)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Record Total Trip Cost as Expense', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    value: _recordAsExpense,
                    onChanged: (v) => setState(() => _recordAsExpense = v),
                  ),
                  if (_recordAsExpense && _paymentMethods.isNotEmpty) ...[
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 12),
                  ],
                  AttachmentPickerWidget(label: 'Trip Attachment', filePath: _attachmentPath, prefix: 'trip', onChanged: (p) => setState(() => _attachmentPath = p)),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Notes (Opt)', controller: _notesCtrl, maxLines: 2),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Trip' : 'Save Trip',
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
