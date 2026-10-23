import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Modal bottom sheet to record or edit a business mileage trip.
/// Zero dummy data, zero assumed IRS rates.
class AddEditBusinessTripModal extends StatefulWidget {
  final BusinessTripModel? existingTrip;
  final String? preselectedVehicleId;

  const AddEditBusinessTripModal({
    super.key,
    this.existingTrip,
    this.preselectedVehicleId,
  });

  static Future<void> show(BuildContext context,
      {BusinessTripModel? trip, String? vehicleId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditBusinessTripModal(
        existingTrip: trip,
        preselectedVehicleId: vehicleId,
      ),
    );
  }

  @override
  State<AddEditBusinessTripModal> createState() =>
      _AddEditBusinessTripModalState();
}

class _AddEditBusinessTripModalState extends State<AddEditBusinessTripModal> {
  final GarageController controller = Get.find<GarageController>();

  String? _selectedVehicleId;
  late DateTime _tripDateTime;
  late final TextEditingController _startOdometerController;
  late final TextEditingController _endOdometerController;
  late final TextEditingController _clientController;
  late final TextEditingController _startLocationController;
  late final TextEditingController _destinationController;
  late final TextEditingController _notesController;

  late BusinessTripPurpose _purpose;
  late MileageCategory _category;
  double _businessUsePercent = 100.0;

  double _calculatedDistance = 0.0;
  String? _conflictWarning;
  String? _startOdoError;
  String? _endOdoError;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTrip;

    if (t != null) {
      _selectedVehicleId = t.vehicleId;
      _tripDateTime = t.dateTime;
      _startOdometerController =
          TextEditingController(text: t.startOdometer.toStringAsFixed(1));
      _endOdometerController =
          TextEditingController(text: t.endOdometer.toStringAsFixed(1));
      _clientController =
          TextEditingController(text: t.clientOrBusinessName ?? '');
      _startLocationController =
          TextEditingController(text: t.startLocation ?? '');
      _destinationController =
          TextEditingController(text: t.destination ?? '');
      _notesController = TextEditingController(text: t.notes ?? '');
      _purpose = t.purpose;
      _category = t.category;
      _businessUsePercent = t.businessUsePercentage;
      _calculatedDistance = t.businessMiles;
    } else {
      _selectedVehicleId = widget.preselectedVehicleId ??
          controller.activeVehicleId.value ??
          (controller.activeVehicles.isNotEmpty
              ? controller.activeVehicles.first.id
              : null);
      _tripDateTime = DateTime.now();

      // If vehicle has odometer, initialize start odometer cleanly
      final v = controller.vehicles
          .firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
      final startOdo = v != null && v.currentOdometer > 0
          ? v.currentOdometer.toStringAsFixed(0)
          : '';

      _startOdometerController = TextEditingController(text: startOdo);
      _endOdometerController = TextEditingController();
      _clientController = TextEditingController();
      _startLocationController = TextEditingController();
      _destinationController = TextEditingController();
      _notesController = TextEditingController();
      _purpose = BusinessTripPurpose.clientMeeting;
      _category = MileageCategory.business;
      _businessUsePercent = 100.0;
    }

    _startOdometerController.addListener(_recalcDistanceAndCheckConflicts);
    _endOdometerController.addListener(_recalcDistanceAndCheckConflicts);
  }

  @override
  void dispose() {
    _startOdometerController.removeListener(_recalcDistanceAndCheckConflicts);
    _endOdometerController.removeListener(_recalcDistanceAndCheckConflicts);
    _startOdometerController.dispose();
    _endOdometerController.dispose();
    _clientController.dispose();
    _startLocationController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _recalcDistanceAndCheckConflicts() {
    final start = double.tryParse(_startOdometerController.text.trim());
    final end = double.tryParse(_endOdometerController.text.trim());

    if (start != null && end != null) {
      final diff = end - start;
      setState(() {
        _calculatedDistance = diff >= 0 ? diff : 0.0;
      });

      if (diff < 0) {
        setState(() {
          _conflictWarning = 'End odometer cannot be lower than start odometer.';
        });
        return;
      }

      if (_selectedVehicleId != null && diff > 0) {
        final hasConflict =
            FuelAndMileageCalculatorService.hasOdometerConflict(
          vehicleId: _selectedVehicleId!,
          startOdo: start,
          endOdo: end,
          existingTrips: controller.businessTrips,
          excludeTripId: widget.existingTrip?.id,
        );

        setState(() {
          _conflictWarning = hasConflict
              ? 'Warning: Odometer interval [$start - $end] overlaps with an existing trip recorded for this vehicle.'
              : null;
        });
        return;
      }
    } else {
      setState(() {
        _calculatedDistance = 0.0;
        _conflictWarning = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTrip != null;
    final availableVehicles = controller.vehicles.toList();
    final dateFormat = DateFormat('MMM dd, yyyy · hh:mm a');
    final rateConfig =
        controller.getRateConfigForYear(_tripDateTime.year);

    final double? estimatedDeduction =
        rateConfig != null && _category == MileageCategory.business
            ? _calculatedDistance *
                (_businessUsePercent / 100.0) *
                rateConfig.ratePerMile
            : null;

    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final availableHeight = screenHeight - viewInsets - safeAreaTop;
    final modalHeight = (availableHeight * 0.94).clamp(280.0, screenHeight * 0.92);

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SizedBox(
        height: modalHeight,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Edit Mileage Record' : 'Record Business Trip',
                    style: AppTextStyles.display(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.ink),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vehicle Selector
                  Text('Vehicle *', style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedVehicleId,
                        isExpanded: true,
                        hint: const Text('Select vehicle'),
                        items: availableVehicles.map((v) {
                          return DropdownMenuItem<String>(
                            value: v.id,
                            child: Row(
                              children: [
                                const Icon(Icons.directions_car_filled_outlined,
                                    size: 16, color: AppColors.ink),
                                const SizedBox(width: 8),
                                Text(v.nickname,
                                    style: AppTextStyles.body(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedVehicleId = val;
                            _recalcDistanceAndCheckConflicts();
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Trip Date & Time
                  Text('Trip Date & Time',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateFormat.format(_tripDateTime),
                            style: AppTextStyles.body(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const Icon(Icons.calendar_today_rounded,
                              size: 16, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Category Selector (Business vs Personal)
                  Text('Trip Classification *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: MileageCategory.values.map((cat) {
                      final isSelected = _category == cat;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Center(
                              child: Text(
                                cat.displayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.ink,
                                ),
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: cat == MileageCategory.business
                                ? AppColors.positiveGreen
                                : AppColors.inkSoft,
                            backgroundColor: AppColors.card,
                            onSelected: (val) {
                              if (val) setState(() => _category = cat);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Trip Purpose
                  Text('Trip Purpose *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BusinessTripPurpose.values.map((p) {
                      final isSelected = _purpose == p;
                      return ChoiceChip(
                        label: Text(p.displayName),
                        selected: isSelected,
                        selectedColor: AppColors.ink,
                        backgroundColor: AppColors.card,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _purpose = p);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Odometer Readings Row (Aligned)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 28,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('Start Odometer *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _startOdometerController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*')),
                                ],
                                style: AppTextStyles.tabularPrice(
                                    fontSize: 14, fontWeight: FontWeight.w700),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 10420',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  suffixText: 'mi',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _startOdoError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                onChanged: (_) {
                                  if (_startOdoError != null) {
                                    setState(() => _startOdoError = null);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 28,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('End Odometer *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _endOdometerController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*')),
                                ],
                                style: AppTextStyles.tabularPrice(
                                    fontSize: 14, fontWeight: FontWeight.w700),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 10462',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  suffixText: 'mi',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _endOdoError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                onChanged: (_) {
                                  if (_endOdoError != null) {
                                    setState(() => _endOdoError = null);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_conflictWarning != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 14, color: AppColors.negativeRed),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _conflictWarning!,
                            style: AppTextStyles.caption(
                                fontSize: 11, color: AppColors.negativeRed),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Live Distance & Deduction Badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Calculated Distance: ${_calculatedDistance.toStringAsFixed(1)} miles',
                              style: AppTextStyles.body(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink),
                            ),
                            Text(
                              rateConfig != null
                                  ? 'Applied Rate: \$${rateConfig.ratePerMile.toStringAsFixed(3)}/mi (${_tripDateTime.year})'
                                  : 'No rate configured for ${_tripDateTime.year}',
                              style: AppTextStyles.caption(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        if (estimatedDeduction != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.correctBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+\$${estimatedDeduction.toStringAsFixed(2)}',
                              style: AppTextStyles.tabularPrice(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.positiveGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Business-Use Percentage Slider
                  if (_category == MileageCategory.business) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Business-Use Percentage',
                            style: AppTextStyles.eyebrow(fontSize: 11)),
                        Text('${_businessUsePercent.toStringAsFixed(0)}%',
                            style: AppTextStyles.tabularPrice(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.positiveGreen,
                        thumbColor: AppColors.positiveGreen,
                        trackHeight: 3,
                      ),
                      child: Slider(
                        value: _businessUsePercent,
                        min: 0,
                        max: 100,
                        divisions: 20,
                        onChanged: (val) =>
                            setState(() => _businessUsePercent = val),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Client / Business Name
                  Text('Client or Business Name (Optional)',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _clientController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                    style: AppTextStyles.body(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'e.g. Apex Consulting, Client Project A',
                      hintStyle: AppTextStyles.hint(fontSize: 12.5),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Origin & Destination Row (Aligned)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 24,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('Starting Location',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 42),
                              child: TextField(
                                controller: _startLocationController,
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.words,
                                style: AppTextStyles.body(fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Office / Home',
                                  hintStyle: AppTextStyles.hint(fontSize: 12),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.all(10),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 24,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('Destination',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 42),
                              child: TextField(
                                controller: _destinationController,
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.words,
                                style: AppTextStyles.body(fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Downtown Office',
                                  hintStyle: AppTextStyles.hint(fontSize: 12),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.all(10),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text('Notes (Optional)',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _notesController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                    style: AppTextStyles.body(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Trip purpose notes, toll receipts, or parking',
                      hintStyle: AppTextStyles.hint(fontSize: 12),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(10),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saveTrip,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isEditing ? 'Update Trip Record' : 'Save Mileage Trip',
                        style: AppTextStyles.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _tripDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_tripDateTime),
      );
      if (pickedTime != null) {
        setState(() {
          _tripDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _saveTrip() async {
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a vehicle.')),
      );
      return;
    }

    final startText = _startOdometerController.text.trim();
    final start = double.tryParse(startText);
    final endText = _endOdometerController.text.trim();
    final end = double.tryParse(endText);

    bool hasError = false;
    String? startOdoError;
    String? endOdoError;

    if (startText.isEmpty) {
      startOdoError = 'Please enter start odometer.';
      hasError = true;
    } else if (start == null || start < 0) {
      startOdoError = 'Enter valid start odometer (>= 0).';
      hasError = true;
    } else if (start > 2000000) {
      startOdoError = 'Odometer reading cannot exceed 2,000,000.';
      hasError = true;
    }

    if (endText.isEmpty) {
      endOdoError = 'Please enter end odometer.';
      hasError = true;
    } else if (end == null) {
      endOdoError = 'Enter valid end odometer.';
      hasError = true;
    } else if (start != null && end < start) {
      endOdoError = 'End odometer must be >= start odometer.';
      hasError = true;
    } else if (end > 2000000) {
      endOdoError = 'Odometer reading cannot exceed 2,000,000.';
      hasError = true;
    }

    setState(() {
      _startOdoError = startOdoError;
      _endOdoError = endOdoError;
    });

    if (hasError) return;

    final validStart = start!;
    final validEnd = end!;

    final client = _clientController.text.trim().isNotEmpty
        ? _clientController.text.trim()
        : null;
    final startLoc = _startLocationController.text.trim().isNotEmpty
        ? _startLocationController.text.trim()
        : null;
    final dest = _destinationController.text.trim().isNotEmpty
        ? _destinationController.text.trim()
        : null;
    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;

    if (widget.existingTrip != null) {
      final updated = widget.existingTrip!.copyWith(
        vehicleId: _selectedVehicleId,
        dateTime: _tripDateTime,
        startOdometer: validStart,
        endOdometer: validEnd,
        businessMiles: validEnd - validStart,
        purpose: _purpose,
        category: _category,
        clientOrBusinessName: client,
        startLocation: startLoc,
        destination: dest,
        notes: notes,
        businessUsePercentage: _businessUsePercent,
      );
      await controller.updateBusinessTrip(updated);
    } else {
      await controller.recordBusinessTrip(
        vehicleId: _selectedVehicleId!,
        dateTime: _tripDateTime,
        startOdometer: validStart,
        endOdometer: validEnd,
        purpose: _purpose,
        category: _category,
        clientOrBusinessName: client,
        startLocation: startLoc,
        destination: dest,
        notes: notes,
        businessUsePercentage: _businessUsePercent,
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
