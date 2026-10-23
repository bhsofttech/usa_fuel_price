import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Modal bottom sheet to record or edit an EV Charging session.
class AddEditChargingModal extends StatefulWidget {
  final EvChargingLogModel? existingLog;
  final String? preselectedVehicleId;

  const AddEditChargingModal({
    super.key,
    this.existingLog,
    this.preselectedVehicleId,
  });

  static Future<void> show(BuildContext context,
      {EvChargingLogModel? log, String? vehicleId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditChargingModal(
        existingLog: log,
        preselectedVehicleId: vehicleId,
      ),
    );
  }

  @override
  State<AddEditChargingModal> createState() => _AddEditChargingModalState();
}

class _AddEditChargingModalState extends State<AddEditChargingModal> {
  final GarageController controller = Get.find<GarageController>();

  String? _selectedVehicleId;
  late DateTime _chargingDateTime;
  late final TextEditingController _odometerController;
  late final TextEditingController _kwhController;
  late final TextEditingController _totalCostController;
  late final TextEditingController _feeController;
  late final TextEditingController _notesController;
  late EvChargingType _chargingType;

  double _derivedPricePerKwh = 0.0;
  String? _odometerError;
  String? _kwhError;
  String? _totalCostError;
  String? _feeError;

  @override
  void initState() {
    super.initState();
    final l = widget.existingLog;

    if (l != null) {
      _selectedVehicleId = l.vehicleId;
      _chargingDateTime = l.dateTime;
      _odometerController =
          TextEditingController(text: l.odometer.toStringAsFixed(1));
      _kwhController = TextEditingController(text: l.kwhAdded.toStringAsFixed(2));
      _totalCostController =
          TextEditingController(text: l.totalCost.toStringAsFixed(2));
      _feeController = TextEditingController(
          text: l.chargingFee != null ? l.chargingFee!.toStringAsFixed(2) : '');
      _notesController = TextEditingController(text: l.notes ?? '');
      _chargingType = l.chargingType;
      _derivedPricePerKwh = l.pricePerKwh;
    } else {
      _selectedVehicleId = widget.preselectedVehicleId ??
          controller.activeVehicleId.value ??
          (controller.activeVehicles.isNotEmpty
              ? controller.activeVehicles.first.id
              : null);
      _chargingDateTime = DateTime.now();
      _odometerController = TextEditingController();
      _kwhController = TextEditingController();
      _totalCostController = TextEditingController();
      _feeController = TextEditingController();
      _notesController = TextEditingController();
      _chargingType = EvChargingType.home;
    }

    _kwhController.addListener(_recalcPricePerKwh);
    _totalCostController.addListener(_recalcPricePerKwh);
  }

  @override
  void dispose() {
    _kwhController.removeListener(_recalcPricePerKwh);
    _totalCostController.removeListener(_recalcPricePerKwh);
    _odometerController.dispose();
    _kwhController.dispose();
    _totalCostController.dispose();
    _feeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _recalcPricePerKwh() {
    final kwh = double.tryParse(_kwhController.text.trim());
    final total = double.tryParse(_totalCostController.text.trim());
    if (kwh != null && kwh > 0 && total != null && total >= 0) {
      setState(() => _derivedPricePerKwh = total / kwh);
    } else {
      setState(() => _derivedPricePerKwh = 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingLog != null;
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
                    isEditing ? 'Edit EV Charging Log' : 'Record EV Charging',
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
                                const Icon(Icons.electric_bolt_rounded,
                                    size: 16, color: AppColors.sage),
                                const SizedBox(width: 8),
                                Text(
                                  v.nickname,
                                  style: AppTextStyles.body(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _selectedVehicleId = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Date & Time
                  Text('Charging Date & Time',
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
                            dateFormat.format(_chargingDateTime),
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

                  // Odometer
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
                      hintText: 'e.g. 18450',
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
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onChanged: (_) {
                      if (_odometerError != null) {
                        setState(() => _odometerError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Charging Type
                  Text('Charging Station Type',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: EvChargingType.values.map((type) {
                      final isSelected = _chargingType == type;
                      return ChoiceChip(
                        label: Text(type.displayName),
                        selected: isSelected,
                        selectedColor: AppColors.sage,
                        backgroundColor: AppColors.card,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _chargingType = type);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Energy Added & Total Paid Row (Aligned)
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
                                child: Text('Energy Added (kWh) *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _kwhController,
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
                                  hintText: 'e.g. 48.5',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  suffixText: 'kWh',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _kwhError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                onChanged: (_) {
                                  if (_kwhError != null) {
                                    setState(() => _kwhError = null);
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
                                child: Text('Total Cost (\$USD) *',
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
                                  hintText: 'e.g. 15.20',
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
                                      borderRadius: BorderRadius.circular(10)),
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

                  // Derived Rate Card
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
                        Text('Calculated Electricity Rate',
                            style: AppTextStyles.caption(fontSize: 11)),
                        Text(
                          _derivedPricePerKwh > 0
                              ? '\$${_derivedPricePerKwh.toStringAsFixed(3)} / kWh'
                              : '-- / kWh',
                          style: AppTextStyles.tabularPrice(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.sage,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Session Fee & Notes
                  Text('Session / Parking Fee (\$) (Optional)',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _feeController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    style: AppTextStyles.tabularPrice(
                        fontSize: 13, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: 'e.g. 1.00',
                      hintStyle: AppTextStyles.hint(fontSize: 12),
                      prefixText: '\$ ',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: AppColors.card,
                      errorText: _feeError,
                      errorMaxLines: 2,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onChanged: (_) {
                      if (_feeError != null) {
                        setState(() => _feeError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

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
                      hintText: 'Location, charger speed, state of charge',
                      hintStyle: AppTextStyles.hint(fontSize: 12),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(10),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saveChargingLog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isEditing
                            ? 'Update Charging Log'
                            : 'Save Charging Session',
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
      initialDate: _chargingDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_chargingDateTime),
      );
      if (pickedTime != null) {
        setState(() {
          _chargingDateTime = DateTime(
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

  void _saveChargingLog() async {
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a vehicle.')),
      );
      return;
    }

    final odoText = _odometerController.text.trim();
    final odo = double.tryParse(odoText);
    final kwhText = _kwhController.text.trim();
    final kwh = double.tryParse(kwhText);
    final totalText = _totalCostController.text.trim();
    final total = double.tryParse(totalText);
    final feeText = _feeController.text.trim();
    final fee = feeText.isNotEmpty ? double.tryParse(feeText) : null;

    bool hasError = false;
    String? odometerError;
    String? kwhError;
    String? totalCostError;
    String? feeError;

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

    if (kwhText.isEmpty) {
      kwhError = 'Please enter energy added.';
      hasError = true;
    } else if (kwh == null || kwh <= 0) {
      kwhError = 'Enter valid kWh (> 0).';
      hasError = true;
    } else if (kwh > 500) {
      kwhError = 'Energy cannot exceed 500 kWh.';
      hasError = true;
    }

    if (totalText.isEmpty) {
      totalCostError = 'Please enter total cost.';
      hasError = true;
    } else if (total == null || total < 0) {
      totalCostError = 'Enter valid cost (>= \$0).';
      hasError = true;
    }

    if (feeText.isNotEmpty && (fee == null || fee < 0)) {
      feeError = 'Fee must be >= \$0.';
      hasError = true;
    }

    setState(() {
      _odometerError = odometerError;
      _kwhError = kwhError;
      _totalCostError = totalCostError;
      _feeError = feeError;
    });

    if (hasError) return;

    final validOdo = odo!;
    final validKwh = kwh!;
    final validTotal = total!;

    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;

    if (widget.existingLog != null) {
      final updated = widget.existingLog!.copyWith(
        vehicleId: _selectedVehicleId,
        dateTime: _chargingDateTime,
        odometer: validOdo,
        kwhAdded: validKwh,
        totalCost: validTotal,
        pricePerKwh: validTotal / validKwh,
        chargingType: _chargingType,
        chargingFee: fee,
        notes: notes,
      );
      await controller.updateChargingLog(updated);
    } else {
      await controller.recordChargingLog(
        vehicleId: _selectedVehicleId!,
        dateTime: _chargingDateTime,
        odometer: validOdo,
        kwhAdded: validKwh,
        totalCost: validTotal,
        chargingType: _chargingType,
        chargingFee: fee,
        notes: notes,
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
