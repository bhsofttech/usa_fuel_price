import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Modal bottom sheet to add or edit a generic vehicle profile in user's garage.
/// Zero dummy data, zero manufacturer or proprietary vehicle presets.
class AddEditVehicleModal extends StatefulWidget {
  final VehicleProfile? existingVehicle;
  const AddEditVehicleModal({super.key, this.existingVehicle});

  static Future<void> show(BuildContext context, {VehicleProfile? vehicle}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditVehicleModal(existingVehicle: vehicle),
    );
  }

  @override
  State<AddEditVehicleModal> createState() => _AddEditVehicleModalState();
}

class _AddEditVehicleModalState extends State<AddEditVehicleModal> {
  final GarageController controller = Get.find<GarageController>();

  late final TextEditingController _nicknameController;
  late final TextEditingController _odometerController;
  late final TextEditingController _yearController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _mpgController;
  late final TextEditingController _kwhController;
  late final TextEditingController _tankCapacityController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _notesController;

  late VehicleCategory _selectedCategory;
  late VehicleFuelTypeConfig _selectedFuelType;
  DateTime? _purchaseDate;

  bool _showAdvanced = false;

  String? _nicknameError;
  String? _odometerError;
  String? _yearError;
  String? _mpgError;
  String? _tankCapacityError;
  String? _kwhError;
  String? _purchasePriceError;

  @override
  void initState() {
    super.initState();
    final v = widget.existingVehicle;

    _nicknameController = TextEditingController(text: v?.nickname ?? '');
    _odometerController =
        TextEditingController(text: v?.currentOdometer.toStringAsFixed(0) ?? '');
    _yearController = TextEditingController(text: v?.year ?? '');
    _descriptionController =
        TextEditingController(text: v?.customDescription ?? '');
    _mpgController = TextEditingController(
        text: v?.baselineMpg != null ? v!.baselineMpg.toString() : '');
    _kwhController = TextEditingController(
        text: v?.evKwhPer100Miles != null ? v!.evKwhPer100Miles.toString() : '');
    _tankCapacityController = TextEditingController(
        text: v?.fuelTankCapacityGallons != null
            ? v!.fuelTankCapacityGallons.toString()
            : '');
    _purchasePriceController = TextEditingController(
        text: v?.purchasePrice != null ? v!.purchasePrice.toString() : '');
    _notesController = TextEditingController(text: v?.notes ?? '');

    _selectedCategory = v?.category ?? VehicleCategory.sedan;
    _selectedFuelType = v?.fuelType ?? VehicleFuelTypeConfig.gasoline;
    _purchaseDate = v?.purchaseDate;

    if (v != null &&
        (v.baselineMpg != null ||
            v.evKwhPer100Miles != null ||
            v.fuelTankCapacityGallons != null ||
            v.purchasePrice != null)) {
      _showAdvanced = true;
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _odometerController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    _mpgController.dispose();
    _kwhController.dispose();
    _tankCapacityController.dispose();
    _purchasePriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _isElectric =>
      _selectedFuelType == VehicleFuelTypeConfig.electric ||
      _selectedCategory == VehicleCategory.electricVehicle;

  bool get _isHybrid =>
      _selectedFuelType == VehicleFuelTypeConfig.hybrid ||
      _selectedCategory == VehicleCategory.hybridVehicle;

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingVehicle != null;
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
          // Drag handle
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
          // App bar row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Edit Vehicle Profile' : 'Add Vehicle to Garage',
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
                  // Vehicle Nickname (Required)
                  Text('Vehicle Nickname *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _nicknameController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                    style: AppTextStyles.body(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: 'e.g. Work Van, Family SUV, Vehicle 1',
                      hintStyle: AppTextStyles.hint(fontSize: 12.5),
                      prefixIcon: const Icon(Icons.directions_car_outlined,
                          size: 18, color: AppColors.textMuted),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      filled: true,
                      fillColor: AppColors.card,
                      errorText: _nicknameError,
                      errorMaxLines: 2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                    onChanged: (_) {
                      if (_nicknameError != null) {
                        setState(() => _nicknameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Category Selector (Required)
                  Text('Vehicle Category *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: VehicleCategory.values.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat.displayName),
                        selected: isSelected,
                        selectedColor: AppColors.ink,
                        backgroundColor: AppColors.card,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedCategory = cat;
                              if (cat == VehicleCategory.electricVehicle) {
                                _selectedFuelType =
                                    VehicleFuelTypeConfig.electric;
                              } else if (cat ==
                                  VehicleCategory.hybridVehicle) {
                                _selectedFuelType =
                                    VehicleFuelTypeConfig.hybrid;
                              }
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Fuel / Energy Type Selector (Required)
                  Text('Fuel or Energy Type *',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: VehicleFuelTypeConfig.values.map((fuel) {
                      final isSelected = _selectedFuelType == fuel;
                      return ChoiceChip(
                        label: Text(fuel.displayName),
                        selected: isSelected,
                        selectedColor: fuel == VehicleFuelTypeConfig.electric
                            ? AppColors.sage
                            : (fuel == VehicleFuelTypeConfig.diesel
                                ? AppColors.gold
                                : AppColors.inkSoft),
                        backgroundColor: AppColors.card,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedFuelType = fuel;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Current Odometer & Model Year Row (Aligned)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 28,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('Current Odometer (Miles) *',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _odometerController,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*')),
                                ],
                                style: AppTextStyles.tabularPrice(
                                    fontSize: 14, fontWeight: FontWeight.w700),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 45200',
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
                                    borderSide:
                                        const BorderSide(color: AppColors.line),
                                  ),
                                ),
                                onChanged: (_) {
                                  if (_odometerError != null) {
                                    setState(() => _odometerError = null);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 28,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text('Model Year',
                                    style: AppTextStyles.eyebrow(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              child: TextField(
                                controller: _yearController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                style: AppTextStyles.body(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 2024',
                                  hintStyle: AppTextStyles.hint(fontSize: 12.5),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  errorText: _yearError,
                                  errorMaxLines: 2,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: AppColors.line),
                                  ),
                                ),
                                onChanged: (_) {
                                  if (_yearError != null) {
                                    setState(() => _yearError = null);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Custom description
                  Text('Custom Description (Optional)',
                      style: AppTextStyles.eyebrow(fontSize: 11)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _descriptionController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppTextStyles.body(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'e.g. Blue trim, all-wheel drive, company car',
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
                  const SizedBox(height: 16),

                  // Expandable Advanced Specs
                  InkWell(
                    onTap: () => setState(() => _showAdvanced = !_showAdvanced),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            _showAdvanced
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: AppColors.ink,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Specifications & Purchase Details (Optional)',
                              style: AppTextStyles.body(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_showAdvanced) ...[
                    const SizedBox(height: 10),
                    if (!_isElectric)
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
                                    child: Text('Rated Fuel Economy (MPG)',
                                        style: AppTextStyles.eyebrow(fontSize: 10)),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  constraints: const BoxConstraints(minHeight: 42),
                                  child: TextField(
                                    controller: _mpgController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d*')),
                                    ],
                                    style: AppTextStyles.tabularPrice(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 28.0',
                                      hintStyle: AppTextStyles.hint(fontSize: 12),
                                      suffixText: 'MPG',
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      filled: true,
                                      fillColor: AppColors.card,
                                      errorText: _mpgError,
                                      errorMaxLines: 2,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    onChanged: (_) {
                                      if (_mpgError != null) {
                                        setState(() => _mpgError = null);
                                      }
                                    },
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
                                    child: Text('Tank Capacity (Gal)',
                                        style: AppTextStyles.eyebrow(fontSize: 10)),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  constraints: const BoxConstraints(minHeight: 42),
                                  child: TextField(
                                    controller: _tankCapacityController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d*')),
                                    ],
                                    style: AppTextStyles.tabularPrice(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 14.5',
                                      hintStyle: AppTextStyles.hint(fontSize: 12),
                                      suffixText: 'gal',
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      filled: true,
                                      fillColor: AppColors.card,
                                      errorText: _tankCapacityError,
                                      errorMaxLines: 2,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    onChanged: (_) {
                                      if (_tankCapacityError != null) {
                                        setState(() => _tankCapacityError = null);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    if (_isElectric || _isHybrid) ...[
                      const SizedBox(height: 10),
                      Text('EV Energy Consumption (kWh / 100 miles)',
                          style: AppTextStyles.eyebrow(fontSize: 10)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _kwhController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        style: AppTextStyles.tabularPrice(
                            fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: 'e.g. 30.0',
                          hintStyle: AppTextStyles.hint(fontSize: 12),
                          suffixText: 'kWh/100mi',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          filled: true,
                          fillColor: AppColors.card,
                          errorText: _kwhError,
                          errorMaxLines: 2,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onChanged: (_) {
                          if (_kwhError != null) {
                            setState(() => _kwhError = null);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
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
                                  child: Text('Purchase Price (\$)',
                                      style: AppTextStyles.eyebrow(fontSize: 10)),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                constraints: const BoxConstraints(minHeight: 42),
                                child: TextField(
                                  controller: _purchasePriceController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d*')),
                                  ],
                                  style: AppTextStyles.tabularPrice(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. 25000',
                                    hintStyle: AppTextStyles.hint(fontSize: 12),
                                    prefixText: '\$ ',
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    filled: true,
                                    fillColor: AppColors.card,
                                    errorText: _purchasePriceError,
                                    errorMaxLines: 2,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onChanged: (_) {
                                    if (_purchasePriceError != null) {
                                      setState(() => _purchasePriceError = null);
                                    }
                                  },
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
                                  child: Text('Purchase Date',
                                      style: AppTextStyles.eyebrow(fontSize: 10)),
                                ),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                height: 42,
                                child: InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _purchaseDate ?? DateTime.now(),
                                      firstDate: DateTime(1990),
                                      lastDate: DateTime.now(),
                                    );
                                    if (picked != null) {
                                      setState(() => _purchaseDate = picked);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.card,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: AppColors.line),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _purchaseDate != null
                                              ? '${_purchaseDate!.month}/${_purchaseDate!.day}/${_purchaseDate!.year}'
                                              : 'Select Date',
                                          style: AppTextStyles.caption(
                                              fontSize: 12),
                                        ),
                                        const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 14,
                                            color: AppColors.textMuted),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('Notes', style: AppTextStyles.eyebrow(fontSize: 10)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _notesController,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                      style: AppTextStyles.body(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Additional details or maintenance schedule',
                        hintStyle: AppTextStyles.hint(fontSize: 12),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(10),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saveVehicle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isEditing ? 'Save Changes' : 'Add Vehicle to Garage',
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

  void _saveVehicle() async {
    final nickname = _nicknameController.text.trim();
    final odoText = _odometerController.text.trim();
    final odo = double.tryParse(odoText);
    final yearText = _yearController.text.trim();
    final mpgText = _mpgController.text.trim();
    final tankText = _tankCapacityController.text.trim();
    final kwhText = _kwhController.text.trim();
    final priceText = _purchasePriceController.text.trim();

    bool hasError = false;
    String? nicknameError;
    String? odometerError;
    String? yearError;
    String? mpgError;
    String? tankError;
    String? kwhError;
    String? priceError;

    if (nickname.isEmpty) {
      nicknameError = 'Please enter a vehicle nickname.';
      hasError = true;
    } else if (nickname.length < 2) {
      nicknameError = 'Nickname must be at least 2 characters.';
      hasError = true;
    }

    if (odoText.isEmpty) {
      odometerError = 'Please enter current odometer.';
      hasError = true;
    } else if (odo == null || odo < 0) {
      odometerError = 'Please enter a valid odometer (>= 0).';
      hasError = true;
    } else if (odo > 2000000) {
      odometerError = 'Odometer reading cannot exceed 2,000,000 miles.';
      hasError = true;
    }

    if (yearText.isNotEmpty) {
      final y = int.tryParse(yearText);
      final currentYear = DateTime.now().year;
      if (y == null || y < 1900 || y > currentYear + 2) {
        yearError = 'Enter a valid year (1900-${currentYear + 2}).';
        hasError = true;
      }
    }

    if (mpgText.isNotEmpty) {
      final mpg = double.tryParse(mpgText);
      if (mpg == null || mpg <= 0 || mpg > 250) {
        mpgError = 'Enter valid MPG (1-250).';
        hasError = true;
      }
    }

    if (tankText.isNotEmpty) {
      final tank = double.tryParse(tankText);
      if (tank == null || tank <= 0 || tank > 200) {
        tankError = 'Enter valid capacity (1-200 gal).';
        hasError = true;
      }
    }

    if (kwhText.isNotEmpty) {
      final kwh = double.tryParse(kwhText);
      if (kwh == null || kwh <= 0 || kwh > 200) {
        kwhError = 'Enter valid kWh/100mi (1-200).';
        hasError = true;
      }
    }

    if (priceText.isNotEmpty) {
      final p = double.tryParse(priceText);
      if (p == null || p < 0) {
        priceError = 'Enter valid price (>= \$0).';
        hasError = true;
      }
    }

    setState(() {
      _nicknameError = nicknameError;
      _odometerError = odometerError;
      _yearError = yearError;
      _mpgError = mpgError;
      _tankCapacityError = tankError;
      _kwhError = kwhError;
      _purchasePriceError = priceError;
    });

    if (hasError) {
      if (mpgError != null ||
          tankError != null ||
          kwhError != null ||
          priceError != null) {
        setState(() => _showAdvanced = true);
      }
      return;
    }

    final year = yearText.isNotEmpty ? yearText : null;
    final desc = _descriptionController.text.trim().isNotEmpty
        ? _descriptionController.text.trim()
        : null;
    final baselineMpg = double.tryParse(mpgText);
    final evKwh = double.tryParse(kwhText);
    final tankCapacity = double.tryParse(tankText);
    final price = double.tryParse(priceText);
    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;

    if (widget.existingVehicle != null) {
      final updated = widget.existingVehicle!.copyWith(
        nickname: nickname,
        category: _selectedCategory,
        fuelType: _selectedFuelType,
        currentOdometer: odo!,
        year: year,
        customDescription: desc,
        baselineMpg: baselineMpg,
        evKwhPer100Miles: evKwh,
        fuelTankCapacityGallons: tankCapacity,
        purchasePrice: price,
        purchaseDate: _purchaseDate,
        notes: notes,
      );
      await controller.updateVehicle(updated);
    } else {
      await controller.addVehicle(
        nickname: nickname,
        category: _selectedCategory,
        fuelType: _selectedFuelType,
        currentOdometer: odo!,
        year: year,
        customDescription: desc,
        baselineMpg: baselineMpg,
        evKwhPer100Miles: evKwh,
        fuelTankCapacityGallons: tankCapacity,
        purchasePrice: price,
        purchaseDate: _purchaseDate,
        notes: notes,
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
