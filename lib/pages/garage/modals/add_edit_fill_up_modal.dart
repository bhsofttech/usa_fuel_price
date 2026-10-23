import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Modal bottom sheet to record or edit a fuel fill-up.
/// Zero dummy data, calculates $/gal deterministically from total paid / gallons.
class AddEditFillUpModal extends StatefulWidget {
  final FuelFillUpModel? existingFillUp;
  final String? preselectedVehicleId;

  const AddEditFillUpModal({
    super.key,
    this.existingFillUp,
    this.preselectedVehicleId,
  });

  static Future<void> show(BuildContext context,
      {FuelFillUpModel? fillUp, String? vehicleId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditFillUpModal(
        existingFillUp: fillUp,
        preselectedVehicleId: vehicleId,
      ),
    );
  }

  @override
  State<AddEditFillUpModal> createState() => _AddEditFillUpModalState();
}

class _AddEditFillUpModalState extends State<AddEditFillUpModal> {
  final GarageController controller = Get.find<GarageController>();

  String? _selectedVehicleId;
  late DateTime _fillUpDateTime;
  late final TextEditingController _odometerController;
  late final TextEditingController _gallonsController;
  late final TextEditingController _totalCostController;
  late final TextEditingController _stationController;
  late final TextEditingController _notesController;
  bool _isFullTank = true;

  double _derivedPricePerGallon = 0.0;
  String? _odometerWarning;
  String? _odometerError;
  String? _gallonsError;
  String? _totalCostError;

  @override
  void initState() {
    super.initState();
    final f = widget.existingFillUp;

    if (f != null) {
      _selectedVehicleId = f.vehicleId;
      _fillUpDateTime = f.dateTime;
      _odometerController =
          TextEditingController(text: f.odometer.toStringAsFixed(1));
      _gallonsController =
          TextEditingController(text: f.gallons.toStringAsFixed(3));
      _totalCostController =
          TextEditingController(text: f.totalCost.toStringAsFixed(2));
      _stationController = TextEditingController(text: f.stationName ?? '');
      _notesController = TextEditingController(text: f.notes ?? '');
      _isFullTank = f.isFullTank;
      _derivedPricePerGallon = f.pricePerGallon;
    } else {
      _selectedVehicleId = widget.preselectedVehicleId ??
          controller.activeVehicleId.value ??
          (controller.activeVehicles.isNotEmpty
              ? controller.activeVehicles.first.id
              : null);
      _fillUpDateTime = DateTime.now();
      _odometerController = TextEditingController();
      _gallonsController = TextEditingController();
      _totalCostController = TextEditingController();
      _stationController = TextEditingController();
      _notesController = TextEditingController();
      _isFullTank = true;
    }

    _gallonsController.addListener(_recalcPricePerGallon);
    _totalCostController.addListener(_recalcPricePerGallon);
    _odometerController.addListener(_checkOdometerWarning);
  }

  @override
  void dispose() {
    _gallonsController.removeListener(_recalcPricePerGallon);
    _totalCostController.removeListener(_recalcPricePerGallon);
    _odometerController.removeListener(_checkOdometerWarning);
    _odometerController.dispose();
    _gallonsController.dispose();
    _totalCostController.dispose();
    _stationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _recalcPricePerGallon() {
    final gallons = double.tryParse(_gallonsController.text.trim());
    final total = double.tryParse(_totalCostController.text.trim());
    if (gallons != null && gallons > 0 && total != null && total >= 0) {
      setState(() {
        _derivedPricePerGallon = total / gallons;
      });
    } else {
      setState(() {
        _derivedPricePerGallon = 0.0;
      });
    }
  }

  void _checkOdometerWarning() {
    final enteredOdo = double.tryParse(_odometerController.text.trim());
    if (enteredOdo == null || _selectedVehicleId == null) {
      setState(() => _odometerWarning = null);
      return;
    }

    // Find highest previous odometer for this vehicle
    final vehicleFillUps = controller.fillUps
        .where((f) => f.vehicleId == _selectedVehicleId)
        .toList();
    if (widget.existingFillUp != null) {
      vehicleFillUps.removeWhere((f) => f.id == widget.existingFillUp!.id);
    }

    if (vehicleFillUps.isNotEmpty) {
      final maxOdo = vehicleFillUps
          .map((f) => f.odometer)
          .reduce((a, b) => a > b ? a : b);
      if (enteredOdo < maxOdo) {
        setState(() {
          _odometerWarning =
              'Notice: Reading (${enteredOdo.toStringAsFixed(0)} mi) is lower than previous fill-up (${maxOdo.toStringAsFixed(0)} mi).';
        });
        return;
      }
    }
    setState(() => _odometerWarning = null);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingFillUp != null;
    final availableVehicles = controller.vehicles.toList();
    final dateFormat = DateFormat('MMM dd, yyyy · hh:mm a');

    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final availableHeight = screenHeight - viewInsets - safeAreaTop;
    final modalHeight = (availableHeight * 0.94).clamp(280.0, screenHeight * 0.90);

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
          // Grab handle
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
          // Title row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Edit Fuel Fill-Up' : 'Record Fuel Fill-Up',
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
                        hint: const Text('Select a vehicle'),
                        items: availableVehicles.map((v) {
                          return DropdownMenuItem<String>(
                            value: v.id,
                            child: Row(
                              children: [
                                Icon(
                                  v.isElectric
                                      ? Icons.electric_bolt_rounded
                                      : Icons.local_gas_station_rounded,
                                  size: 16,
                                  color: v.isElectric
                                      ? AppColors.sage
                                      : AppColors.brick,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  v.nickname,
                                  style: AppTextStyles.body(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '(${v.category.displayName})',
                                  style: AppTextStyles.caption(fontSize: 11),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedVehicleId = val;
                            _checkOdometerWarning();
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Date and Time picker
                  Text('Fill-Up Date & Time',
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
                            dateFormat.format(_fillUpDateTime),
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
                  // Odometer Reading
                  Text('Current Odometer (Miles) *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _odometerController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    style: AppTextStyles.tabularPrice(
                        fontSize: 14, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'e.g. 45280',
                      hintStyle: AppTextStyles.hint(fontSize: 12.5),
                      suffixText: 'miles',
                      prefixIcon: const Icon(Icons.speed_rounded,
                          size: 18, color: AppColors.textMuted),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 36, minHeight: 24),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      filled: true,
                      fillColor: AppColors.card,
                      errorText: _odometerError,
                      errorMaxLines: 2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                    onChanged: (_) {
                      if (_odometerError != null) {
                        setState(() => _odometerError = null);
                      }
                    },
                  ),
                  if (_odometerWarning != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 14, color: AppColors.warningGold),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _odometerWarning!,
                            style: AppTextStyles.caption(
                                fontSize: 11, color: AppColors.warningGold),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),

                  // Gallons & Total Paid Row (Aligned)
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
                                child: Text('Gallons Purchased *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _gallonsController,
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
                                  hintText: 'e.g. 12.450',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  suffixText: 'gal',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _gallonsError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: AppColors.line),
                                  ),
                                ),
                                onChanged: (_) {
                                  if (_gallonsError != null) {
                                    setState(() => _gallonsError = null);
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
                                child: Text('Total Amount Paid *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _totalCostController,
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
                                  hintText: 'e.g. 42.50',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  prefixText: '\$ ',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _totalCostError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: AppColors.line),
                                  ),
                                ),
                                onChanged: (_) {
                                  if (_totalCostError != null) {
                                    setState(() => _totalCostError = null);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Calculated Price per Gallon Display Card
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
                            Text('Calculated Pump Price',
                                style: AppTextStyles.caption(fontSize: 11)),
                            Text('Total Paid ÷ Gallons',
                                style: AppTextStyles.caption(
                                    fontSize: 9, color: AppColors.textMuted)),
                          ],
                        ),
                        Text(
                          _derivedPricePerGallon > 0
                              ? '\$${_derivedPricePerGallon.toStringAsFixed(3)} / gal'
                              : '-- / gal',
                          style: AppTextStyles.tabularPrice(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brick,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Full Tank Switch
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        'Full Tank Fill-Up',
                        style: AppTextStyles.body(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        _isFullTank
                            ? 'Reliable MPG requires consecutive full-tank fill-ups.'
                            : 'Partial fill-up: gallons will accumulate toward the next full tank.',
                        style: AppTextStyles.caption(fontSize: 11),
                      ),
                      value: _isFullTank,
                      activeThumbColor: AppColors.positiveGreen,
                      onChanged: (val) => setState(() => _isFullTank = val),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Optional Gas Station Name
                  Text('Fuel Station / Brand (Optional)',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _stationController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                    style: AppTextStyles.body(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'e.g. Local Station, Corner Pump, Highway Stop',
                      hintStyle: AppTextStyles.hint(fontSize: 12.5),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Optional Notes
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
                      hintText: 'Grade, tire pressure, or road conditions',
                      hintStyle: AppTextStyles.hint(fontSize: 12),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(10),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saveFillUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isEditing ? 'Update Fill-Up' : 'Save Fill-Up Record',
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
      initialDate: _fillUpDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_fillUpDateTime),
      );
      if (pickedTime != null) {
        setState(() {
          _fillUpDateTime = DateTime(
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

  void _saveFillUp() async {
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a vehicle first.')),
      );
      return;
    }

    final odoText = _odometerController.text.trim();
    final odo = double.tryParse(odoText);
    final gallonsText = _gallonsController.text.trim();
    final gallons = double.tryParse(gallonsText);
    final totalText = _totalCostController.text.trim();
    final total = double.tryParse(totalText);

    bool hasError = false;
    String? odometerError;
    String? gallonsError;
    String? totalCostError;

    if (odoText.isEmpty) {
      odometerError = 'Please enter odometer reading.';
      hasError = true;
    } else if (odo == null || odo < 0) {
      odometerError = 'Please enter valid odometer (>= 0).';
      hasError = true;
    } else if (odo > 2000000) {
      odometerError = 'Odometer reading cannot exceed 2,000,000 miles.';
      hasError = true;
    }

    if (gallonsText.isEmpty) {
      gallonsError = 'Please enter gallons.';
      hasError = true;
    } else if (gallons == null || gallons <= 0) {
      gallonsError = 'Enter valid gallons (> 0).';
      hasError = true;
    } else if (gallons > 300) {
      gallonsError = 'Gallons cannot exceed 300 gal.';
      hasError = true;
    }

    if (totalText.isEmpty) {
      totalCostError = 'Please enter total amount.';
      hasError = true;
    } else if (total == null || total <= 0) {
      totalCostError = 'Enter valid amount paid (> \$0).';
      hasError = true;
    }

    setState(() {
      _odometerError = odometerError;
      _gallonsError = gallonsError;
      _totalCostError = totalCostError;
    });

    if (hasError) return;

    final validOdo = odo!;
    final validGallons = gallons!;
    final validTotal = total!;

    final station = _stationController.text.trim().isNotEmpty
        ? _stationController.text.trim()
        : null;
    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;

    if (widget.existingFillUp != null) {
      final updated = widget.existingFillUp!.copyWith(
        vehicleId: _selectedVehicleId,
        dateTime: _fillUpDateTime,
        odometer: validOdo,
        gallons: validGallons,
        totalCost: validTotal,
        pricePerGallon: validTotal / validGallons,
        isFullTank: _isFullTank,
        stationName: station,
        notes: notes,
      );
      await controller.updateFillUp(updated);
    } else {
      await controller.recordFillUp(
        vehicleId: _selectedVehicleId!,
        dateTime: _fillUpDateTime,
        odometer: validOdo,
        gallons: validGallons,
        totalCost: validTotal,
        isFullTank: _isFullTank,
        stationName: station,
        notes: notes,
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
