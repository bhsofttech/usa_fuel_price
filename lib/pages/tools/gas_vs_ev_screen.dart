import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/gas_vs_ev_controller.dart';
import 'package:usa_gas_price/model/gas_vs_ev_models.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Comprehensive Gasoline vs. Electric Vehicle Ownership Cost Calculator for US Users.
/// Follows strict principles: ZERO dummy data, ZERO prefilled values, deterministic formulas.
class GasVsEvComparisonScreen extends StatefulWidget {
  final bool showAppBar;
  const GasVsEvComparisonScreen({super.key, this.showAppBar = true});

  @override
  State<GasVsEvComparisonScreen> createState() => _GasVsEvComparisonScreenState();
}

class _GasVsEvComparisonScreenState extends State<GasVsEvComparisonScreen> {
  late final GasVsEvController controller;

  final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  final NumberFormat _compactCurrency =
      NumberFormat.compactSimpleCurrency(locale: 'en_US');
  final NumberFormat _numberFormat = NumberFormat('#,##0', 'en_US');
  final NumberFormat _decimalFormat = NumberFormat('#,##0.0', 'en_US');

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<GasVsEvController>()
        ? Get.find<GasVsEvController>()
        : Get.put(GasVsEvController());
  }

  @override
  Widget build(BuildContext context) {
    final content = Scaffold(
      backgroundColor: AppColors.cream,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: AppColors.ink,
              elevation: 0,
              centerTitle: false,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gas vs. EV Calculator',
                    style: AppTextStyles.display(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    'USA Vehicle Ownership & Trip Cost Analysis',
                    style: AppTextStyles.caption(
                      fontSize: 11,
                      color: AppColors.textOnInkSecondary,
                    ),
                  ),
                ],
              ),
              actions: [
                _buildSavedComparisonsButton(),
                IconButton(
                  tooltip: 'Save Comparison',
                  icon: const Icon(Icons.bookmark_add_outlined, color: AppColors.white),
                  onPressed: _showSaveComparisonDialog,
                ),
                IconButton(
                  tooltip: 'Copy Report',
                  icon: const Icon(Icons.copy_rounded, color: AppColors.white),
                  onPressed: _exportReport,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppColors.white),
                  onSelected: (val) {
                    if (val == 'reset') {
                      _showResetConfirmation();
                    } else if (val == 'info') {
                      _showFormulasInfo();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'info',
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, size: 18, color: AppColors.ink),
                          SizedBox(width: 8),
                          Text('Formulas & Sources'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'reset',
                      child: Row(
                        children: [
                          Icon(Icons.delete_sweep_outlined, size: 18, color: AppColors.negativeRed),
                          SizedBox(width: 8),
                          Text('Clear All Inputs', style: TextStyle(color: AppColors.negativeRed)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActiveSavedBanner(),
              _buildModeSelector(),
              const SizedBox(height: 14),
              _buildDistanceSection(),
              const SizedBox(height: 14),
              _buildVehicleComparisonSlots(),
              const SizedBox(height: 14),
              _buildOperatingCostsSection(),
              const SizedBox(height: 14),
              _buildTcoSection(),
              const SizedBox(height: 14),
              _buildEnvironmentalConfigSection(),
              const SizedBox(height: 20),
              _buildResultsAndAnalytics(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );

    return content;
  }

  // --- Header Action: Saved Comparisons Badge ---
  Widget _buildSavedComparisonsButton() {
    return Obx(() {
      final count = controller.savedComparisons.length;
      return Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            tooltip: 'Saved Comparisons ($count)',
            icon: const Icon(Icons.folder_open_rounded, color: AppColors.white),
            onPressed: _showSavedComparisonsBottomSheet,
          ),
          if (count > 0)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    });
  }

  // --- Active Loaded Comparison Banner ---
  Widget _buildActiveSavedBanner() {
    return Obx(() {
      final name = controller.currentSavedName.value;
      if (name.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.goldTint,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.bookmark_added_rounded, color: AppColors.ink, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Saved Comparison',
                    style: AppTextStyles.caption(fontSize: 11, color: AppColors.inkSoft),
                  ),
                  Text(
                    name,
                    style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                controller.currentSavedId.value = null;
                controller.currentSavedName.value = '';
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(40, 32),
              ),
              child: Text(
                'Unlink',
                style: AppTextStyles.caption(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brickDark,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // --- 1. Comparison Mode Selector ---
  Widget _buildModeSelector() {
    return Obx(() {
      final currentMode = controller.comparisonMode.value;
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildModeTab(
                label: 'Annual Ownership',
                icon: Icons.calendar_today_rounded,
                isSelected: currentMode == ComparisonMode.annual,
                onTap: () => controller.setComparisonMode(ComparisonMode.annual),
              ),
            ),
            Expanded(
              child: _buildModeTab(
                label: 'Single Trip',
                icon: Icons.route_rounded,
                isSelected: currentMode == ComparisonMode.singleTrip,
                onTap: () => controller.setComparisonMode(ComparisonMode.singleTrip),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.gold : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.body(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Validation Helpers ---
  static String? _validatePositiveRequired(String? val, String name, {double max = 1000000}) {
    if (val == null || val.trim().isEmpty) return 'Enter $name';
    final num? numVal = double.tryParse(val.trim());
    if (numVal == null || numVal <= 0) return '$name must be > 0';
    if (numVal > max) return '$name exceeds max ($max)';
    return null;
  }

  static String? _validateNonNegativeOptional(String? val, String name, {double max = 10000000}) {
    if (val == null || val.trim().isEmpty) return null;
    final num? numVal = double.tryParse(val.trim());
    if (numVal == null || numVal < 0) return '$name cannot be negative';
    if (numVal > max) return '$name exceeds reasonable amount';
    return null;
  }

  static String? _validatePercentageOptional(String? val, String name) {
    if (val == null || val.trim().isEmpty) return null;
    final num? numVal = double.tryParse(val.trim());
    if (numVal == null || numVal < 0 || numVal > 100) return '$name must be 0 - 100%';
    return null;
  }

  static String? _validateLoanTermOptional(String? val) {
    if (val == null || val.trim().isEmpty) return null;
    final int? intVal = int.tryParse(val.trim());
    if (intVal == null || intVal <= 0 || intVal > 120) return 'Term must be 1 - 120 mos';
    return null;
  }

  // --- 2. Driving Distance & Ownership Scope ---
  Widget _buildDistanceSection() {
    return Obx(() {
      final isAnnual = controller.comparisonMode.value == ComparisonMode.annual;
      return _buildCardContainer(
        title: isAnnual ? 'Annual Driving & Ownership Scope' : 'Trip Distance & Multiplier',
        subtitle: isAnnual
            ? 'Specify your yearly driving mileage and planned ownership horizon.'
            : 'Specify the distance and whether this trip is one-way or round-trip.',
        icon: isAnnual ? Icons.speed_rounded : Icons.map_outlined,
        accentColor: AppColors.ink,
        children: [
          if (isAnnual) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _buildNumericField(
                    controller: controller.annualMilesController,
                    label: 'Annual Miles',
                    suffixText: 'mi/yr',
                    icon: Icons.alt_route_rounded,
                    isRequired: true,
                    helperText: 'Miles driven each year',
                    validator: (v) => _validatePositiveRequired(v, 'Annual miles', max: 200000),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _buildNumericField(
                    controller: controller.ownershipYearsController,
                    label: 'Ownership',
                    suffixText: 'years',
                    icon: Icons.timelapse_rounded,
                    isRequired: true,
                    helperText: 'E.g. 3, 5, or 10 yrs',
                    allowDecimals: false,
                    maxLength: 2,
                    validator: (v) => _validatePositiveRequired(v, 'Ownership years', max: 30),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _buildNumericField(
                    controller: controller.tripMilesController,
                    label: 'Trip Distance',
                    suffixText: 'miles',
                    icon: Icons.straighten_rounded,
                    isRequired: true,
                    helperText: 'One-way distance',
                    validator: (v) => _validatePositiveRequired(v, 'Trip distance', max: 25000),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _buildNumericField(
                    controller: controller.additionalMilesController,
                    label: 'Extra Driving',
                    suffixText: 'miles',
                    icon: Icons.add_road_rounded,
                    helperText: 'Detours / local driving',
                    validator: (v) => _validateNonNegativeOptional(v, 'Extra driving', max: 5000),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'Round Trip (2x distance)',
                      style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    value: controller.isRoundTrip.value,
                    activeColor: AppColors.ink,
                    onChanged: (val) => controller.toggleRoundTrip(val ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    });
  }

  // --- Dynamic Multi-Fuel Comparison Slots Section ---
  Widget _buildVehicleComparisonSlots() {
    return Obx(() {
      final slots = controller.comparisonSlots;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.compare_arrows_rounded, size: 18, color: AppColors.ink),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Vehicle Comparison Slots',
                    style: AppTextStyles.body(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text(
                  '${slots.length} Vehicles',
                  style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Select any fuel types to compare costs across vehicles.',
            style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < slots.length; i++) ...[
            _buildSlotCard(slots[i], i),
            const SizedBox(height: 14),
          ],
          _buildAddSlotButton(),
        ],
      );
    });
  }

  Widget _buildSlotCard(SlotControllers slot, int index) {
    return Obx(() {
      final currentType = slot.fuelType.value;
      final accentColor = currentType?.color ?? AppColors.ink;

      return Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: currentType != null ? accentColor.withValues(alpha: 0.5) : AppColors.line,
            width: currentType != null ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Slot Header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      currentType?.icon ?? Icons.directions_car_outlined,
                      size: 18,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildTextField(
                      controller: slot.nameController,
                      label: 'Vehicle ${index + 1} Name (Optional)',
                      hintText: currentType != null
                          ? currentType.displayName
                          : 'e.g. Option ${index + 1}',
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  if (controller.comparisonSlots.length > 2) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Remove Vehicle',
                      icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.negativeRed),
                      onPressed: () => controller.removeComparisonSlot(slot.id),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.line),
            // Fuel Type Selector Chips
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fuel / Energy Type',
                    style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: 8),
                  _buildFuelTypeSelector(slot),
                ],
              ),
            ),
            // Primary Fuel Inputs
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: _buildSlotFuelInputs(slot),
            ),
            // Collapsible Advanced Settings
            _buildSlotAdvancedSection(slot),
          ],
        ),
      );
    });
  }

  Widget _buildFuelTypeSelector(SlotControllers slot) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: FuelTypeCategory.values.map((category) {
          final isSelected = slot.fuelType.value == category;

          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category.icon,
                    size: 14,
                    color: isSelected ? AppColors.white : category.color,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    category.displayName,
                    style: AppTextStyles.caption(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.white : AppColors.ink,
                    ),
                  ),
                ],
              ),
              selected: isSelected,
              selectedColor: category.color,
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected ? category.color : AppColors.line,
                ),
              ),
              onSelected: (selected) {
                if (selected) {
                  controller.setSlotFuelType(slot.id, category);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSlotFuelInputs(SlotControllers slot) {
    final type = slot.fuelType.value;
    if (type == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            const Icon(Icons.touch_app_outlined, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Select a fuel type above to enter pricing and fuel economy.',
                style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }

    switch (type) {
      case FuelTypeCategory.gasoline:
      case FuelTypeCategory.diesel:
      case FuelTypeCategory.hybrid:
      case FuelTypeCategory.lpg:
      case FuelTypeCategory.cng:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildNumericField(
                controller: slot.priceController,
                label: '${type.displayName} Price',
                prefixText: '\$',
                suffixText: type.priceUnit,
                isRequired: true,
                helperText: 'Price per ${type.fuelUnit}',
                validator: (v) => _validatePositiveRequired(v, '${type.displayName} price', max: 50),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildNumericField(
                controller: slot.efficiencyController,
                label: 'Fuel Economy',
                suffixText: type.efficiencyUnit,
                isRequired: true,
                helperText: 'Combined rating',
                validator: (v) => _validatePositiveRequired(v, 'Fuel economy', max: 300),
              ),
            ),
          ],
        );

      case FuelTypeCategory.electric:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildNumericField(
                    controller: slot.priceController,
                    label: 'Electricity Rate',
                    prefixText: '\$',
                    suffixText: '\$/kWh',
                    isRequired: true,
                    helperText: 'Rate per kWh (e.g. 0.16)',
                    validator: (v) => _validatePositiveRequired(v, 'Electricity rate', max: 5),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildNumericField(
                    controller: slot.efficiencyController,
                    label: 'EV Consumption',
                    suffixText: 'kWh/100mi',
                    isRequired: true,
                    helperText: 'EPA kWh per 100 miles',
                    validator: (v) => _validatePositiveRequired(v, 'EV consumption', max: 300),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Include AC Charging Losses (%)',
                style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              value: slot.chargingLossPercentController.text.isNotEmpty,
              activeColor: AppColors.sage,
              onChanged: (val) {
                if (val == true) {
                  slot.chargingLossPercentController.text = '10';
                } else {
                  slot.chargingLossPercentController.clear();
                }
                controller.recalculate();
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (slot.chargingLossPercentController.text.isNotEmpty) ...[
              _buildNumericField(
                controller: slot.chargingLossPercentController,
                label: 'Charging Loss %',
                suffixText: '%',
                helperText: 'Typical Level 2 AC loss is 10-12%',
                validator: (v) => _validatePercentageOptional(v, 'Charging loss'),
              ),
            ],
          ],
        );

      case FuelTypeCategory.phev:
        final rawElec = double.tryParse(slot.electricShareController.text.trim()) ?? 50.0;
        final rawGas = 100.0 - rawElec;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driving split indicator and slider
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Driving Split: ${rawElec.round()}% Electric',
                        style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.sage),
                      ),
                      Text(
                        '${rawGas.round()}% Gasoline',
                        style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.brick),
                      ),
                    ],
                  ),
                  Slider(
                    value: rawElec.clamp(0.0, 100.0),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    activeColor: AppColors.sage,
                    inactiveColor: AppColors.brick,
                    onChanged: (val) {
                      slot.electricShareController.text = val.round().toString();
                      slot.gasShareController.text = (100 - val.round()).toString();
                      controller.recalculate();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildNumericField(
                    controller: slot.priceController,
                    label: 'Gas Price',
                    prefixText: '\$',
                    suffixText: '/gal',
                    isRequired: true,
                    helperText: 'Gas pump price',
                    validator: (v) => _validatePositiveRequired(v, 'Gas price', max: 50),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildNumericField(
                    controller: slot.efficiencyController,
                    label: 'Gas Economy',
                    suffixText: 'MPG',
                    isRequired: true,
                    helperText: 'Gas mode MPG',
                    validator: (v) => _validatePositiveRequired(v, 'Gas economy', max: 200),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildNumericField(
                    controller: slot.secondaryPriceController,
                    label: 'Electricity Rate',
                    prefixText: '\$',
                    suffixText: '/kWh',
                    isRequired: true,
                    helperText: 'Electric charging rate',
                    validator: (v) => _validatePositiveRequired(v, 'Electricity rate', max: 5),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildNumericField(
                    controller: slot.secondaryEfficiencyController,
                    label: 'Electric Cons.',
                    suffixText: 'kWh/100mi',
                    isRequired: true,
                    helperText: 'Electric mode rating',
                    validator: (v) => _validatePositiveRequired(v, 'Electric consumption', max: 300),
                  ),
                ),
              ],
            ),
          ],
        );

      case FuelTypeCategory.other:
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: slot.customFuelUnitController,
                    label: 'Custom Unit',
                    hintText: 'e.g. kg, L, m³',
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildNumericField(
                    controller: slot.priceController,
                    label: 'Price per Unit',
                    prefixText: '\$',
                    isRequired: true,
                    validator: (v) => _validatePositiveRequired(v, 'Price per unit', max: 1000),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildNumericField(
              controller: slot.efficiencyController,
              label: 'Fuel Economy (miles per unit)',
              isRequired: true,
              helperText: 'Miles traveled per 1 fuel unit',
              validator: (v) => _validatePositiveRequired(v, 'Fuel economy', max: 1000),
            ),
          ],
        );
    }
  }

  Widget _buildSlotAdvancedSection(SlotControllers slot) {
    return Obx(() {
      final isOpen = slot.showAdvanced.value;

      return Column(
        children: [
          const Divider(height: 1, color: AppColors.line),
          InkWell(
            onTap: () => slot.showAdvanced.value = !isOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune_rounded, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Advanced Ownership Details (Optional)',
                        style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                  Icon(
                    isOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (isOpen) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.purchasePriceController,
                          label: 'Purchase Price',
                          prefixText: '\$',
                          helperText: 'MSRP or vehicle price',
                          validator: (v) => _validateNonNegativeOptional(v, 'Purchase price'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.downPaymentController,
                          label: 'Down Payment',
                          prefixText: '\$',
                          helperText: 'Cash down or trade-in',
                          validator: (v) => _validateNonNegativeOptional(v, 'Down payment'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.loanAprController,
                          label: 'Loan APR',
                          suffixText: '%',
                          helperText: 'Annual percentage rate',
                          validator: (v) => _validatePercentageOptional(v, 'Loan APR'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.loanTermController,
                          label: 'Loan Term',
                          suffixText: 'mos',
                          helperText: 'e.g. 48, 60, 72',
                          allowDecimals: false,
                          maxLength: 3,
                          validator: (v) => _validateLoanTermOptional(v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.annualMaintenanceController,
                          label: 'Annual Maint.',
                          prefixText: '\$',
                          suffixText: '/yr',
                          helperText: 'Service, brakes, oil/tires',
                          validator: (v) => _validateNonNegativeOptional(v, 'Annual maintenance'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.annualInsuranceController,
                          label: 'Annual Insur.',
                          prefixText: '\$',
                          suffixText: '/yr',
                          helperText: 'Policy premium',
                          validator: (v) => _validateNonNegativeOptional(v, 'Annual insurance'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.annualRegistrationController,
                          label: 'Registration & Taxes',
                          prefixText: '\$',
                          suffixText: '/yr',
                          validator: (v) => _validateNonNegativeOptional(v, 'Registration & taxes'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildNumericField(
                          controller: slot.resaleValueController,
                          label: 'Resale Value',
                          prefixText: '\$',
                          helperText: 'Estimated value at sale',
                          validator: (v) => _validateNonNegativeOptional(v, 'Resale value'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildNumericField(
                    controller: slot.verifiedEmissionsController,
                    label: 'Emissions Factor (Optional)',
                    suffixText: 'lbs CO₂/unit',
                    helperText: 'User-entered emissions factor',
                    validator: (v) => _validateNonNegativeOptional(v, 'Emissions factor'),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildAddSlotButton() {
    return InkWell(
      onTap: () => controller.addComparisonSlot(),
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.ink.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline_rounded, size: 18, color: AppColors.ink),
            const SizedBox(width: 8),
            Text(
              '+ Add Vehicle to Compare',
              style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
          ],
        ),
      ),
    );
  }

  // --- Multi-Fuel Ranking Section ---
  Widget _buildMultiFuelRankingSection(MultiFuelComparisonSummary summary) {
    if (summary.rankedResults.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Cost Comparison Ranking',
              style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            Text(
              'Ranked by Fuel Cost',
              style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < summary.rankedResults.length; i++) ...[
          _buildRankedResultCard(summary.rankedResults[i], i),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildRankedResultCard(SingleFuelCalculationResult res, int index) {
    final isWinner = index == 0;
    final color = res.fuelType.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isWinner ? AppColors.gold : AppColors.line,
          width: isWinner ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isWinner ? AppColors.gold : AppColors.cream,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isWinner ? '🥇 #1 Lowest' : '#${index + 1}',
                      style: AppTextStyles.caption(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isWinner ? AppColors.ink : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    res.name,
                    style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  res.fuelType.displayName,
                  style: AppTextStyles.caption(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Fuel Cost', style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      _currencyFormat.format(res.fuelCost),
                      style: AppTextStyles.displayTabular(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cost / Mile', style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      '${_currencyFormat.format(res.costPerMile)}/mi',
                      style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Energy Consumed', style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      '${_decimalFormat.format(res.primaryUnitsConsumed)} ${res.primaryUnitsLabel}',
                      style: AppTextStyles.caption(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isWinner && res.differenceVsLowest > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.negativeRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '+${_currencyFormat.format(res.differenceVsLowest)} more expensive than #1',
                style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.negativeRed),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- 5. Operating Expenses (Collapsible / Optional) ---
  Widget _buildOperatingCostsSection() {
    return Obx(() {
      final isOpen = controller.showOperatingCosts.value;
      return _buildCollapsibleCard(
        title: 'Operating & Maintenance Expenses',
        subtitle: 'Compare ongoing annual maintenance, insurance premiums, and registration.',
        badge: 'Optional',
        isOpen: isOpen,
        onToggle: () => controller.showOperatingCosts.value = !isOpen,
        icon: Icons.build_circle_outlined,
        accentColor: AppColors.inkSoft,
        children: [
          Text(
            'Leave blank any expenses you do not wish to model. Only user-entered numbers are calculated.',
            style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          _buildComparativeExpenseRow(
            label: 'Annual Maintenance & Repairs (\$/yr)',
            gasController: controller.gasAnnualMaintenanceController,
            evController: controller.evAnnualMaintenanceController,
            gasHint: 'Oil changes, brakes, fluids',
            evHint: 'Tires, wiper blades, filters',
            validator: (v) => _validateNonNegativeOptional(v, 'Maintenance'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Annual Insurance Premium (\$/yr)',
            gasController: controller.gasAnnualInsuranceController,
            evController: controller.evAnnualInsuranceController,
            gasHint: 'Comprehensive & collision',
            evHint: 'EV insurance rate',
            validator: (v) => _validateNonNegativeOptional(v, 'Insurance'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Annual Registration & Road Fees (\$/yr)',
            gasController: controller.gasAnnualRegistrationController,
            evController: controller.evAnnualRegistrationController,
            gasHint: 'State DMV registration',
            evHint: 'State EV road tax fee',
            validator: (v) => _validateNonNegativeOptional(v, 'Registration'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Annual State Inspection (\$/yr)',
            gasController: controller.gasAnnualInspectionController,
            evController: controller.evAnnualInspectionController,
            gasHint: 'Safety & emissions test',
            evHint: 'Safety test only',
            validator: (v) => _validateNonNegativeOptional(v, 'Inspection'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Other Annual Operating Costs (\$/yr)',
            gasController: controller.gasOtherAnnualCostsController,
            evController: controller.evOtherAnnualCostsController,
            gasHint: 'Tolls, parking, etc.',
            evHint: 'Tolls, parking, etc.',
            validator: (v) => _validateNonNegativeOptional(v, 'Other costs'),
          ),
          const Divider(height: 24, color: AppColors.line),
          Text(
            'Electric Vehicle Home Charging Setup (One-time Hardware & Install)',
            style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.sage),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildNumericField(
                  controller: controller.evChargerEquipCostController,
                  label: 'Hardware Cost',
                  prefixText: '\$',
                  helperText: 'Level 2 charger unit',
                  validator: (v) => _validateNonNegativeOptional(v, 'Hardware cost'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildNumericField(
                  controller: controller.evChargerInstallCostController,
                  label: 'Electrician Install',
                  prefixText: '\$',
                  helperText: 'Wiring & permit cost',
                  validator: (v) => _validateNonNegativeOptional(v, 'Install cost'),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildComparativeExpenseRow({
    required String label,
    required TextEditingController gasController,
    required TextEditingController evController,
    required String gasHint,
    required String evHint,
    String? prefixText = '\$',
    String? suffixText,
    bool allowDecimals = true,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildNumericField(
                controller: gasController,
                label: 'Gas Vehicle',
                prefixText: prefixText,
                suffixText: suffixText,
                helperText: gasHint,
                allowDecimals: allowDecimals,
                maxLength: maxLength,
                validator: validator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumericField(
                controller: evController,
                label: 'Electric Vehicle',
                prefixText: prefixText,
                suffixText: suffixText,
                helperText: evHint,
                allowDecimals: allowDecimals,
                maxLength: maxLength,
                validator: validator,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- 6. Vehicle Purchase & Financing (TCO) ---
  Widget _buildTcoSection() {
    return Obx(() {
      final isOpen = controller.showTcoInputs.value;
      return _buildCollapsibleCard(
        title: 'Vehicle Purchase, Financing & Incentives (TCO)',
        subtitle: 'Model upfront purchase prices, financing APR, tax credits, and resale depreciation.',
        badge: 'Optional',
        isOpen: isOpen,
        onToggle: () => controller.showTcoInputs.value = !isOpen,
        icon: Icons.account_balance_outlined,
        accentColor: AppColors.gold,
        children: [
          Text(
            'Enables Total Cost of Ownership (TCO) calculations and Break-Even timeline modeling.',
            style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          _buildComparativeExpenseRow(
            label: 'Purchase Price / MSRP (\$) [Required for TCO]',
            gasController: controller.gasPurchasePriceController,
            evController: controller.evPurchasePriceController,
            gasHint: 'Negotiated price or MSRP',
            evHint: 'Negotiated price or MSRP',
            validator: (v) => _validateNonNegativeOptional(v, 'Purchase price'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Down Payment (\$) (Optional)',
            gasController: controller.gasDownPaymentController,
            evController: controller.evDownPaymentController,
            gasHint: 'Cash down or trade equity',
            evHint: 'Cash down or trade equity',
            validator: (v) => _validateNonNegativeOptional(v, 'Down payment'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Financing APR (%) (Optional)',
            gasController: controller.gasLoanAprController,
            evController: controller.evLoanAprController,
            gasHint: 'e.g. 5.5% loan APR',
            evHint: 'e.g. 4.9% loan APR',
            prefixText: null,
            suffixText: '%',
            validator: (v) => _validatePercentageOptional(v, 'Loan APR'),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Loan Term (Months) (Optional)',
            gasController: controller.gasLoanTermController,
            evController: controller.evLoanTermController,
            gasHint: 'e.g. 48, 60, 72 months',
            evHint: 'e.g. 48, 60, 72 months',
            prefixText: null,
            suffixText: 'mos',
            allowDecimals: false,
            maxLength: 3,
            validator: (v) => _validateLoanTermOptional(v),
          ),
          const SizedBox(height: 12),
          _buildComparativeExpenseRow(
            label: 'Estimated Resale Value at End of Horizon (\$) (Optional)',
            gasController: controller.gasResaleValueController,
            evController: controller.evResaleValueController,
            gasHint: 'Expected value at sale',
            evHint: 'Expected value at sale',
            validator: (v) => _validateNonNegativeOptional(v, 'Resale value'),
          ),
          const SizedBox(height: 12),
          _buildNumericField(
            controller: controller.evIncentivesController,
            label: 'EV Federal & State Incentives / Tax Credits (\$) (Optional)',
            prefixText: '\$',
            icon: Icons.card_giftcard_rounded,
            helperText: 'e.g. up to \$7,500 Clean Vehicle Credit + state rebate',
            validator: (v) => _validateNonNegativeOptional(v, 'Incentives'),
          ),
        ],
      );
    });
  }

  // --- 7. Environmental Impact Section ---
  Widget _buildEnvironmentalConfigSection() {
    return Obx(() {
      final isOpen = controller.showEnvironmentalInputs.value;
      return _buildCollapsibleCard(
        title: 'Environmental & Carbon Emissions',
        subtitle: 'EPA combustion standard (19.64 lbs CO₂/gal) and local utility electric grid intensity.',
        badge: 'EPA Standard',
        isOpen: isOpen,
        onToggle: () => controller.showEnvironmentalInputs.value = !isOpen,
        icon: Icons.eco_outlined,
        accentColor: AppColors.sage,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.sage.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.sage, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Gasoline combustion emissions are deterministic: EPA standard 40 CFR Part 98 establishes 19.64 lbs CO₂ emitted per gallon of E10 gasoline. To assess EV grid emissions, enter your electric utility grid emissions factor below.',
                    style: AppTextStyles.caption(fontSize: 11, height: 1.4, color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildNumericField(
            controller: controller.gridEmissionsController,
            label: 'Local Electric Grid Emissions Intensity (Optional)',
            suffixText: 'lbs CO₂ / kWh',
            icon: Icons.power_rounded,
            helperText: 'US grid regional intensity typically ranges from 0.40 to 1.10 lbs CO₂/kWh',
            validator: (v) => _validateNonNegativeOptional(v, 'Grid emissions'),
          ),
        ],
      );
    });
  }

  // --- 8. Results, Charts, Sensitivity, and Break-Even ---
  Widget _buildResultsAndAnalytics() {
    return Obx(() {
      final res = controller.calculationResult.value;
      final multiRes = controller.multiFuelSummary.value;

      final isAnyValid = res.isValid || multiRes.isComparisonReady;

      if (!isAnyValid) {
        final missingList = <String>[];
        if (res.missingFields.isNotEmpty) {
          missingList.addAll(res.missingFields);
        } else {
          for (final entry in multiRes.missingFieldsBySlotId.entries) {
            missingList.addAll(entry.value.map((f) => '${entry.key}: $f'));
          }
        }
        if (missingList.isEmpty) {
          missingList.add('Annual driving distance (miles/year)');
        }
        return _buildMissingFieldsGuidanceCard(missingList);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPrimaryResultsHero(res),
          const SizedBox(height: 16),
          _buildCostPerMileComparisonCard(res),
          const SizedBox(height: 16),
          if (multiRes.isComparisonReady) ...[
            _buildMultiFuelRankingSection(multiRes),
            const SizedBox(height: 16),
          ],
          if (res.hasOperatingExpenses || res.hasTcoData) ...[
            _buildOperatingAndTcoCard(res),
            const SizedBox(height: 16),
          ],
          if (res.isBreakEvenApplicable) ...[
            _buildBreakEvenCard(res),
            const SizedBox(height: 16),
          ],
          _buildChartsSection(res),
          const SizedBox(height: 16),
          _buildSensitivitySlidersSection(),
          const SizedBox(height: 16),
          _buildEnvironmentalImpactCard(res),
        ],
      );
    });
  }

  // --- Missing Fields Guidance Card ---
  Widget _buildMissingFieldsGuidanceCard(List<String> missing) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.goldTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.playlist_add_check_rounded, color: AppColors.ink, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ready to Calculate',
                      style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    Text(
                      'Complete the required fields above to see instant results',
                      style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'To calculate accurate, personalized ownership costs without dummy data, please enter:',
            style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
          const SizedBox(height: 8),
          ...missing.map(
            (field) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  const Icon(Icons.circle_outlined, size: 12, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      field,
                      style: AppTextStyles.caption(fontSize: 12, color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Primary Results Hero Card ---
  Widget _buildPrimaryResultsHero(ComparisonCalculationResult res) {
    final isEvCheaper = res.netFuelSavings >= 0;
    final isAnnual = res.mode == ComparisonMode.annual;
    final winnerColor = isEvCheaper ? AppColors.sage : AppColors.brick;
    final savingsAbs = res.netFuelSavings.abs();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Savings Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line.withValues(alpha: 0.15))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: winnerColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isEvCheaper ? Icons.electric_bolt_rounded : Icons.local_gas_station_rounded,
                    color: isEvCheaper ? AppColors.navSelected : AppColors.goldTint,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEvCheaper ? 'EV ENERGY SAVINGS' : 'GASOLINE SAVINGS',
                        style: AppTextStyles.eyebrow(fontSize: 11, color: AppColors.textOnInkSecondary),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _currencyFormat.format(savingsAbs),
                            style: AppTextStyles.displayTabular(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAnnual ? 'over ${res.ownershipYears} yrs' : 'this trip',
                            style: AppTextStyles.caption(fontSize: 12, color: AppColors.textOnInkMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (res.fuelCostPercentDifference != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: winnerColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${res.fuelCostPercentDifference!.abs().toStringAsFixed(0)}% Less',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Side-by-side fuel comparison
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // Gas Vehicle Summary
                Expanded(
                  child: _buildHeroVehicleTile(
                    title: controller.gasNameController.text.trim().isNotEmpty
                        ? controller.gasNameController.text.trim()
                        : 'Gas Vehicle',
                    fuelLabel: 'Gasoline Fuel Cost',
                    cost: res.gasFuelCost,
                    unitsLabel: '${_decimalFormat.format(res.gasGallonsConsumed)} gal',
                    color: AppColors.goldTint,
                    icon: Icons.local_gas_station_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 70,
                  color: AppColors.line.withValues(alpha: 0.2),
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                ),
                // EV Summary
                Expanded(
                  child: _buildHeroVehicleTile(
                    title: controller.evNameController.text.trim().isNotEmpty
                        ? controller.evNameController.text.trim()
                        : 'Electric Vehicle',
                    fuelLabel: 'EV Charging Cost',
                    cost: res.evChargingCost,
                    unitsLabel: '${_decimalFormat.format(res.evEnergyPurchasedKwh)} kWh',
                    color: AppColors.navSelected,
                    icon: Icons.bolt_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroVehicleTile({
    required String title,
    required String fuelLabel,
    required double cost,
    required String unitsLabel,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnInkSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _currencyFormat.format(cost),
          style: AppTextStyles.displayTabular(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white),
        ),
        const SizedBox(height: 2),
        Text(
          unitsLabel,
          style: AppTextStyles.caption(fontSize: 11, color: AppColors.textOnInkMuted),
        ),
      ],
    );
  }

  // --- Cost Per Mile Comparison Card ---
  Widget _buildCostPerMileComparisonCard(ComparisonCalculationResult res) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Energy Cost per Mile',
                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              Text(
                'Evaluated over ${_numberFormat.format(res.evaluationMiles)} miles',
                style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricMiniCard(
                  title: 'Gasoline',
                  primaryVal: '${_currencyFormat.format(res.gasFuelCostPerMile)} / mi',
                  secondaryVal: '${_currencyFormat.format(res.gasFuelCostPer100Miles)} / 100 mi',
                  color: AppColors.brick,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricMiniCard(
                  title: 'Electricity',
                  primaryVal: '${_currencyFormat.format(res.evElectricityCostPerMile)} / mi',
                  secondaryVal: '${_currencyFormat.format(res.evElectricityCostPer100Miles)} / 100 mi',
                  color: AppColors.sage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricMiniCard({
    required String title,
    required String primaryVal,
    required String secondaryVal,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.body(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 4),
          Text(
            primaryVal,
            style: AppTextStyles.tabularPrice(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
          const SizedBox(height: 2),
          Text(
            secondaryVal,
            style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  // --- Operating & TCO Card ---
  Widget _buildOperatingAndTcoCard(ComparisonCalculationResult res) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Full Ownership & Operating Analysis',
                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              if (res.hasTcoData)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.goldTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'TCO Modeled',
                    style: AppTextStyles.caption(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (res.hasOperatingExpenses) ...[
            _buildComparisonRow(
              label: 'Total Operating Cost (Fuel + Maint + Ins + Taxes)',
              gasVal: _currencyFormat.format(res.gasTotalOperatingCost),
              evVal: _currencyFormat.format(res.evTotalOperatingCost),
              isGasHigher: res.gasTotalOperatingCost > res.evTotalOperatingCost,
            ),
            const SizedBox(height: 6),
            _buildComparisonRow(
              label: 'Annual Operating Cost',
              gasVal: '${_currencyFormat.format(res.gasAnnualOperatingCost)}/yr',
              evVal: '${_currencyFormat.format(res.evAnnualOperatingCost)}/yr',
              isGasHigher: res.gasAnnualOperatingCost > res.evAnnualOperatingCost,
            ),
          ],
          if (res.hasTcoData) ...[
            const Divider(height: 20, color: AppColors.line),
            _buildComparisonRow(
              label: 'Purchase & Financing Total Outlay',
              gasVal: _currencyFormat.format(res.gasTotalPurchaseLoanCost),
              evVal: _currencyFormat.format(res.evTotalPurchaseLoanCost),
              isGasHigher: res.gasTotalPurchaseLoanCost > res.evTotalPurchaseLoanCost,
            ),
            if (res.evIncentives > 0) ...[
              const SizedBox(height: 6),
              _buildComparisonRow(
                label: 'Incentives & Tax Credits Applied',
                gasVal: '\$0.00',
                evVal: '-${_currencyFormat.format(res.evIncentives)}',
                isGasHigher: false,
              ),
            ],
            if (res.gasResaleValue > 0 || res.evResaleValue > 0) ...[
              const SizedBox(height: 6),
              _buildComparisonRow(
                label: 'Estimated Resale Residual',
                gasVal: '-${_currencyFormat.format(res.gasResaleValue)}',
                evVal: '-${_currencyFormat.format(res.evResaleValue)}',
                isGasHigher: false,
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _buildComparisonRow(
                label: 'Net Total Cost of Ownership (TCO)',
                gasVal: _currencyFormat.format(res.gasNetTco),
                evVal: _currencyFormat.format(res.evNetTco),
                isGasHigher: res.gasNetTco > res.evNetTco,
                isBold: true,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildComparisonRow({
    required String label,
    required String gasVal,
    required String evVal,
    required bool isGasHigher,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: isBold
                ? AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)
                : AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            gasVal,
            textAlign: TextAlign.right,
            style: AppTextStyles.tabularPrice(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.brick,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            evVal,
            textAlign: TextAlign.right,
            style: AppTextStyles.tabularPrice(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.sage,
            ),
          ),
        ),
      ],
    );
  }

  // --- Break-Even Card ---
  Widget _buildBreakEvenCard(ComparisonCalculationResult res) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart_rounded, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Break-Even Timeline & Payback',
                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            res.breakEvenStatusMessage ?? '',
            style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildBreakEvenStat(
                  label: 'Upfront Net Premium',
                  value: _currencyFormat.format(res.upfrontCostDifference),
                  subtitle: res.upfrontCostDifference > 0 ? 'EV costs more upfront' : 'EV costs less upfront',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBreakEvenStat(
                  label: 'Annual Operating Savings',
                  value: _currencyFormat.format(res.annualOperatingSavings),
                  subtitle: 'Recovered per year',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakEvenStat({
    required String label,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.tabularPrice(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.caption(fontSize: 9, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  // --- Interactive Charts Section ---
  Widget _buildChartsSection(ComparisonCalculationResult res) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Visual Comparison & 10-Year Trajectory',
            style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 14),
          // Chart 1: Bar chart comparing gas vs ev costs
          _buildOperatingCostBarChart(res),
          const SizedBox(height: 24),
          // Chart 2: 10-Year Cumulative Cost Projection (showing intersection)
          if (res.mode == ComparisonMode.annual && res.gasCumulativeCostsByYear.isNotEmpty) ...[
            _build10YearCumulativeLineChart(res),
            const SizedBox(height: 20),
          ],
          // Chart 3: Charging Mix Pie Chart (if detailed mix)
          if (controller.chargingMixMode.value == ChargingMixMode.detailed) ...[
            _buildChargingMixPieChart(),
          ],
        ],
      ),
    );
  }

  Widget _buildOperatingCostBarChart(ComparisonCalculationResult res) {
    final multiSummary = controller.multiFuelSummary.value;
    final isMulti = multiSummary.isComparisonReady && multiSummary.rankedResults.length > 2;

    if (isMulti) {
      final ranked = multiSummary.rankedResults;
      final maxCost = ranked.map((r) => r.fuelCost).reduce((a, b) => a > b ? a : b);
      final chartMaxY = maxCost > 0 ? maxCost * 1.25 : 100.0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Multi-Fuel Cost Comparison',
                style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
              ),
              Text(
                '${ranked.length} Vehicles',
                style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: chartMaxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: AppColors.line.withValues(alpha: 0.4),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (val, meta) {
                        if (val == 0) return const SizedBox();
                        return Text(
                          _compactCurrency.format(val),
                          style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= ranked.length) return const SizedBox();
                        final r = ranked[idx];
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            r.fuelType.displayName.split(' ').first,
                            style: AppTextStyles.caption(fontSize: 10, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(ranked.length, (idx) {
                  final r = ranked[idx];
                  return BarChartGroupData(
                    x: idx,
                    barRods: [
                      BarChartRodData(
                        toY: r.fuelCost,
                        color: r.fuelType.color,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      );
    }

    final maxCost = [
      res.gasFuelCost,
      res.evChargingCost,
      res.gasTotalOperatingCost,
      res.evTotalOperatingCost,
    ].reduce((a, b) => a > b ? a : b);

    final chartMaxY = maxCost > 0 ? maxCost * 1.25 : 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fuel & Operating Costs Comparison',
              style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
            ),
            Row(
              children: [
                _buildLegendItem('Gasoline', AppColors.brick),
                const SizedBox(width: 10),
                _buildLegendItem('Electric', AppColors.sage),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 170,
          child: BarChart(
            BarChartData(
              maxY: chartMaxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (val) => FlLine(
                  color: AppColors.line.withValues(alpha: 0.4),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (val, meta) {
                      if (val == 0) return const SizedBox();
                      return Text(
                        _compactCurrency.format(val),
                        style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    getTitlesWidget: (val, meta) {
                      final idx = val.toInt();
                      String label = '';
                      if (idx == 0) label = 'Fuel / Energy';
                      if (idx == 1) label = 'Total Operating';
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          label,
                          style: AppTextStyles.caption(fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barsSpace: 8,
                  barRods: [
                    BarChartRodData(
                      toY: res.gasFuelCost,
                      color: AppColors.brick,
                      width: 22,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                    BarChartRodData(
                      toY: res.evChargingCost,
                      color: AppColors.sage,
                      width: 22,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                ),
                if (res.hasOperatingExpenses)
                  BarChartGroupData(
                    x: 1,
                    barsSpace: 8,
                    barRods: [
                      BarChartRodData(
                        toY: res.gasTotalOperatingCost,
                        color: AppColors.brickDark,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                      BarChartRodData(
                        toY: res.evTotalOperatingCost,
                        color: AppColors.sage,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _build10YearCumulativeLineChart(ComparisonCalculationResult res) {
    final gasSpots = List.generate(
      res.gasCumulativeCostsByYear.length,
      (i) => FlSpot((i + 1).toDouble(), res.gasCumulativeCostsByYear[i]),
    );

    final evSpots = List.generate(
      res.evCumulativeCostsByYear.length,
      (i) => FlSpot((i + 1).toDouble(), res.evCumulativeCostsByYear[i]),
    );

    final allCosts = [...res.gasCumulativeCostsByYear, ...res.evCumulativeCostsByYear];
    final maxY = allCosts.isNotEmpty ? allCosts.reduce((a, b) => a > b ? a : b) * 1.15 : 1000.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '10-Year Cumulative Cost Projection',
              style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
            ),
            Row(
              children: [
                _buildLegendItem('Gas Curve', AppColors.brick),
                const SizedBox(width: 10),
                _buildLegendItem('EV Curve', AppColors.sage),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minX: 1,
              maxX: 10,
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (val) => FlLine(
                  color: AppColors.line.withValues(alpha: 0.4),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (val, meta) {
                      if (val == 0) return const SizedBox();
                      return Text(
                        _compactCurrency.format(val),
                        style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 1,
                    getTitlesWidget: (val, meta) {
                      final yr = val.toInt();
                      if (yr % 2 != 0 && yr != 10) return const SizedBox();
                      return Text(
                        'Yr $yr',
                        style: AppTextStyles.caption(fontSize: 9),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: gasSpots,
                  isCurved: false,
                  color: AppColors.brick,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                ),
                LineChartBarData(
                  spots: evSpots,
                  isCurved: false,
                  color: AppColors.sage,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChargingMixPieChart() {
    final h = double.tryParse(controller.evHomePercentController.text.trim()) ?? 0.0;
    final ac = double.tryParse(controller.evPublicAcPercentController.text.trim()) ?? 0.0;
    final dc = double.tryParse(controller.evDcFastPercentController.text.trim()) ?? 0.0;

    if (h == 0 && ac == 0 && dc == 0) return const SizedBox.shrink();

    final sections = <PieChartSectionData>[];
    if (h > 0) {
      sections.add(
        PieChartSectionData(
          value: h,
          color: AppColors.sage,
          radius: 32,
          showTitle: false,
        ),
      );
    }
    if (ac > 0) {
      sections.add(
        PieChartSectionData(
          value: ac,
          color: AppColors.gold,
          radius: 32,
          showTitle: false,
        ),
      );
    }
    if (dc > 0) {
      sections.add(
        PieChartSectionData(
          value: dc,
          color: AppColors.brick,
          radius: 32,
          showTitle: false,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24, color: AppColors.line),
        Text(
          'Configured Charging Mix Distribution',
          style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              height: 100,
              width: 100,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 28,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPieLegendRow('Home Charging', '${h.toStringAsFixed(0)}%', AppColors.sage),
                  const SizedBox(height: 4),
                  _buildPieLegendRow('Public AC (Level 2)', '${ac.toStringAsFixed(0)}%', AppColors.gold),
                  const SizedBox(height: 4),
                  _buildPieLegendRow('DC Fast Charging', '${dc.toStringAsFixed(0)}%', AppColors.brick),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPieLegendRow(String title, String pct, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: AppTextStyles.caption(fontSize: 11, color: AppColors.ink))),
        Text(pct, style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(title, style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
      ],
    );
  }

  // --- Sensitivity Sliders (What-If Scenarios) ---
  Widget _buildSensitivitySlidersSection() {
    return Obx(() {
      final gasDelta = controller.gasPriceDelta.value;
      final elecDelta = controller.electricityPriceDelta.value;
      final milesDelta = controller.annualMilesDelta.value;
      final hasActive = controller.hasActiveSensitivityDeltas;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: hasActive ? AppColors.gold : AppColors.line,
            width: hasActive ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune_rounded, color: AppColors.ink, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'What-If Sensitivity Analysis',
                      style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ],
                ),
                if (hasActive)
                  TextButton.icon(
                    onPressed: controller.resetSensitivity,
                    icon: const Icon(Icons.refresh_rounded, size: 14, color: AppColors.negativeRed),
                    label: Text(
                      'Reset',
                      style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.negativeRed),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(40, 28),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Simulate price spikes or mileage fluctuations without altering your base configuration.',
              style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            // Gas Price Slider
            _buildSensitivitySlider(
              label: 'Gasoline Price Shift',
              value: gasDelta,
              min: -2.0,
              max: 2.0,
              divisions: 40,
              displayVal: '${gasDelta >= 0 ? '+' : ''}${_currencyFormat.format(gasDelta)}/gal',
              onChanged: (val) => controller.updateGasPriceDelta(val),
              color: AppColors.brick,
            ),
            const SizedBox(height: 10),
            // Electricity Rate Slider
            _buildSensitivitySlider(
              label: 'Electricity Rate Shift',
              value: elecDelta,
              min: -0.15,
              max: 0.15,
              divisions: 30,
              displayVal: '${elecDelta >= 0 ? '+' : ''}${_currencyFormat.format(elecDelta)}/kWh',
              onChanged: (val) => controller.updateElectricityPriceDelta(val),
              color: AppColors.sage,
            ),
            if (controller.comparisonMode.value == ComparisonMode.annual) ...[
              const SizedBox(height: 10),
              // Annual Mileage Slider
              _buildSensitivitySlider(
                label: 'Annual Mileage Shift',
                value: milesDelta,
                min: -5000,
                max: 5000,
                divisions: 20,
                displayVal: '${milesDelta >= 0 ? '+' : ''}${_numberFormat.format(milesDelta)} mi/yr',
                onChanged: (val) => controller.updateAnnualMilesDelta(val),
                color: AppColors.ink,
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSensitivitySlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String displayVal,
    required ValueChanged<double> onChanged,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.caption(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.ink)),
            Text(
              displayVal,
              style: AppTextStyles.tabularPrice(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: value != 0 ? color : AppColors.textMuted,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: color.withValues(alpha: 0.15),
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.1),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  // --- Environmental Impact Card ---
  Widget _buildEnvironmentalImpactCard(ComparisonCalculationResult res) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.forest_rounded, color: AppColors.sage, size: 20),
              const SizedBox(width: 8),
              Text(
                'Environmental & Carbon Impact',
                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricMiniCard(
                  title: 'Gasoline Displaced',
                  primaryVal: '${_decimalFormat.format(res.gasGallonsConsumed)} gal',
                  secondaryVal: 'Not burned at tailpipe',
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricMiniCard(
                  title: 'Combustion Emissions',
                  primaryVal: '${_numberFormat.format(res.gasCo2Lbs)} lbs',
                  secondaryVal: 'EPA: 19.64 lbs CO₂/gal',
                  color: AppColors.brick,
                ),
              ),
            ],
          ),
          if (res.hasEnvironmentalData && res.netCo2SavedLbs != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.sage.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.sage.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.park_rounded, color: AppColors.sage, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_numberFormat.format(res.netCo2SavedLbs)} lbs Net CO₂ Avoided',
                          style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        if (res.treesEquivalent != null && res.treesEquivalent! > 0)
                          Text(
                            'Equivalent to ~${res.treesEquivalent!.toStringAsFixed(0)} mature trees absorbing CO₂ per year (EPA: 48 lbs/tree)',
                            style: AppTextStyles.caption(fontSize: 11, color: AppColors.sage),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- Saved Comparisons Bottom Sheet ---
  void _showSavedComparisonsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Bottom Sheet Grab Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Saved Comparisons',
                      style: AppTextStyles.display(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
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
                child: Obx(() {
                  final list = controller.savedComparisons;
                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.folder_open_rounded, size: 48, color: AppColors.line),
                          const SizedBox(height: 12),
                          Text(
                            'No Saved Comparisons Yet',
                            style: AppTextStyles.body(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Save your current comparison using the bookmark button above.',
                            style: AppTextStyles.caption(fontSize: 12, color: AppColors.textMuted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = list[index];
                      final isCurrent = item.id == controller.currentSavedId.value;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          border: Border.all(
                            color: isCurrent ? AppColors.gold : AppColors.line,
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: AppTextStyles.body(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.distance.mode.displayName,
                                    style: AppTextStyles.caption(fontSize: 10, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.local_gas_station_rounded, size: 14, color: AppColors.brick),
                                const SizedBox(width: 4),
                                Text(
                                  item.gasVehicle.mpg != null ? '${item.gasVehicle.mpg!.toStringAsFixed(1)} MPG' : 'Gas',
                                  style: AppTextStyles.caption(fontSize: 11),
                                ),
                                const SizedBox(width: 12),
                                const Icon(Icons.bolt_rounded, size: 14, color: AppColors.sage),
                                const SizedBox(width: 4),
                                Text(
                                  item.evVehicle.kwhPer100Miles != null
                                      ? '${item.evVehicle.kwhPer100Miles!.toStringAsFixed(1)} kWh/100mi'
                                      : 'EV',
                                  style: AppTextStyles.caption(fontSize: 11),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    controller.loadComparison(item);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Loaded "${item.name}"')),
                                    );
                                  },
                                  icon: const Icon(Icons.upload_rounded, size: 16),
                                  label: const Text('Load'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.ink,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => controller.duplicateComparison(item),
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  label: const Text('Duplicate'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.inkSoft,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.negativeRed),
                                  onPressed: () => controller.deleteComparison(item.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Save Comparison Dialog ---
  void _showSaveComparisonDialog() {
    final nameCtrl = TextEditingController(
      text: controller.currentSavedName.value.isNotEmpty
          ? controller.currentSavedName.value
          : '${controller.gasNameController.text.trim().isNotEmpty ? controller.gasNameController.text.trim() : "Gas"} vs ${controller.evNameController.text.trim().isNotEmpty ? controller.evNameController.text.trim() : "EV"}',
    );
    String? titleError;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          title: Text(
            'Save Comparison',
            style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Give this comparison a memorable name to access it anytime.',
                style: AppTextStyles.caption(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.words,
                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                decoration: InputDecoration(
                  labelText: 'Comparison Title *',
                  labelStyle: AppTextStyles.caption(fontSize: 12, color: AppColors.textMuted),
                  hintText: 'e.g. Model 3 vs Camry Hybrid',
                  hintStyle: AppTextStyles.hint(fontSize: 12),
                  errorText: titleError,
                  errorStyle: AppTextStyles.caption(fontSize: 10, color: AppColors.negativeRed),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  filled: true,
                  fillColor: AppColors.cream.withValues(alpha: 0.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.negativeRed),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.negativeRed, width: 1.5),
                  ),
                ),
                onChanged: (val) {
                  if (titleError != null) {
                    setDialogState(() {
                      titleError = null;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) {
                  setDialogState(() {
                    titleError = 'Please enter a comparison title';
                  });
                  return;
                }
                await controller.saveCurrentMultiFuelComparison(name: name);
                await controller.saveCurrentComparison(name: name);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved "$name" successfully.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Reset All Inputs Confirmation ---
  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(
          'Clear All Inputs?',
          style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        content: Text(
          'This will clear all entered values on the screen back to empty. Saved comparisons will not be deleted.',
          style: AppTextStyles.body(fontSize: 13, color: AppColors.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              controller.clearAllInputs();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All inputs cleared.')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negativeRed,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  // --- Export Report Action ---
  Future<void> _exportReport() async {
    final String report;
    if (controller.multiFuelSummary.value.isComparisonReady) {
      report = await controller.exportMultiFuelReportToClipboard();
    } else {
      report = await controller.exportReportToClipboard();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.calculationResult.value.isValid || controller.multiFuelSummary.value.isComparisonReady
                ? 'Full cost report copied to clipboard!'
                : 'Incomplete comparison summary copied to clipboard.',
          ),
          action: SnackBarAction(
            label: 'View',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppColors.card,
                  title: const Text('Clipboard Report Preview'),
                  content: SingleChildScrollView(
                    child: Text(
                      report,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }
  }

  // --- Formulas and Sources Dialog ---
  void _showFormulasInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(
          'Formulas & Calculation Principles',
          style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormulaItem(
                title: 'Gasoline Fuel Consumption',
                formula: 'Gallons = Miles / MPG\nCost = Gallons × Gas Price (\$/gal)',
              ),
              const SizedBox(height: 10),
              _buildFormulaItem(
                title: 'EV Electricity Consumption',
                formula:
                    'Purchased kWh = (Miles / 100) × (kWh/100mi) × (1 + Charging Loss %)\nCost = Purchased kWh × Effective Rate (\$/kWh)',
              ),
              const SizedBox(height: 10),
              _buildFormulaItem(
                title: 'Break-Even Payback Analysis',
                formula:
                    'Net Upfront Premium = (EV Price + Charger - Incentives) - Gas Price\nAnnual Operating Savings = Gas Annual OpCost - EV Annual OpCost\nBreak-Even Years = Upfront Premium / Annual Savings',
              ),
              const SizedBox(height: 10),
              _buildFormulaItem(
                title: 'EPA Combustion Emissions',
                formula:
                    'Gasoline CO₂ = Gallons × 19.64 lbs CO₂/gal (EPA 40 CFR Part 98)\nTree Absorption Equivalent = Avoided CO₂ / 48 lbs CO₂/tree/yr',
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaItem({required String title, required String formula}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.body(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 2),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            formula,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.inkSoft),
          ),
        ),
      ],
    );
  }

  // --- Common Reusable UI Builders ---
  Widget _buildCardContainer({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildCollapsibleCard({
    required String title,
    required String subtitle,
    required String badge,
    required bool isOpen,
    required VoidCallback onToggle,
    required IconData icon,
    required Color accentColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 18, color: accentColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                badge,
                                style: AppTextStyles.caption(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.textMuted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (isOpen) ...[
            const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNumericField({
    required TextEditingController controller,
    required String label,
    String? prefixText,
    String? suffixText,
    String? hintText,
    IconData? icon,
    bool isRequired = false,
    String? helperText,
    String? errorText,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
    bool allowDecimals = true,
    int? maxLength,
  }) {
    return _ValidatedNumericField(
      controller: controller,
      label: label,
      prefixText: prefixText,
      suffixText: suffixText,
      hintText: hintText,
      icon: icon,
      isRequired: isRequired,
      helperText: helperText,
      errorText: errorText,
      validator: validator,
      onChanged: onChanged,
      allowDecimals: allowDecimals,
      maxLength: maxLength,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    IconData? icon,
    bool isRequired = false,
    String? helperText,
    String? errorText,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.words,
    int? maxLength,
  }) {
    return _ValidatedTextField(
      controller: controller,
      label: label,
      hintText: hintText,
      icon: icon,
      isRequired: isRequired,
      helperText: helperText,
      errorText: errorText,
      validator: validator,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
    );
  }
}

class _ValidatedNumericField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? prefixText;
  final String? suffixText;
  final String? hintText;
  final IconData? icon;
  final bool isRequired;
  final String? helperText;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool allowDecimals;
  final int? maxLength;

  const _ValidatedNumericField({
    required this.controller,
    required this.label,
    this.prefixText,
    this.suffixText,
    this.hintText,
    this.icon,
    this.isRequired = false,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.allowDecimals = true,
    this.maxLength,
  });

  @override
  State<_ValidatedNumericField> createState() => _ValidatedNumericFieldState();
}

class _ValidatedNumericFieldState extends State<_ValidatedNumericField> {
  String? _inlineError;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChange);
    super.dispose();
  }

  void _handleControllerChange() {
    if (_touched) {
      _validate(widget.controller.text);
    }
  }

  void _validate(String text) {
    if (widget.validator != null) {
      final err = widget.validator!(text);
      if (err != _inlineError) {
        setState(() {
          _inlineError = err;
        });
      }
    } else if (widget.isRequired && _touched && text.trim().isEmpty) {
      if (_inlineError != 'This field is required') {
        setState(() {
          _inlineError = 'This field is required';
        });
      }
    } else if (_inlineError != null) {
      setState(() {
        _inlineError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveError = widget.errorText ?? _inlineError;

    return TextField(
      controller: widget.controller,
      keyboardType: widget.allowDecimals
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: [
        if (widget.allowDecimals)
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
        else
          FilteringTextInputFormatter.digitsOnly,
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
      onChanged: (val) {
        _touched = true;
        _validate(val);
        widget.onChanged?.call(val);
      },
      decoration: InputDecoration(
        labelText: widget.isRequired ? '${widget.label} *' : widget.label,
        labelStyle: AppTextStyles.caption(fontSize: 12, color: AppColors.textMuted),
        hintText: widget.hintText,
        hintStyle: AppTextStyles.hint(fontSize: 12),
        prefixText: widget.prefixText != null ? '${widget.prefixText} ' : null,
        prefixStyle: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
        suffixText: widget.suffixText,
        suffixStyle: AppTextStyles.caption(fontSize: 11, color: AppColors.textMuted),
        prefixIcon: widget.icon != null ? Icon(widget.icon, size: 18, color: AppColors.textMuted) : null,
        prefixIconConstraints: widget.icon != null ? const BoxConstraints(minWidth: 36, minHeight: 24) : null,
        helperText: effectiveError == null ? widget.helperText : null,
        helperStyle: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
        helperMaxLines: 2,
        errorText: effectiveError,
        errorStyle: AppTextStyles.caption(fontSize: 10, color: AppColors.negativeRed),
        errorMaxLines: 2,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        filled: true,
        fillColor: AppColors.cream.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.negativeRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.negativeRed, width: 1.5),
        ),
      ),
    );
  }
}

class _ValidatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hintText;
  final IconData? icon;
  final bool isRequired;
  final String? helperText;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  const _ValidatedTextField({
    required this.controller,
    required this.label,
    this.hintText,
    this.icon,
    this.isRequired = false,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.words,
    this.maxLength,
  });

  @override
  State<_ValidatedTextField> createState() => _ValidatedTextFieldState();
}

class _ValidatedTextFieldState extends State<_ValidatedTextField> {
  String? _inlineError;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChange);
    super.dispose();
  }

  void _handleControllerChange() {
    if (_touched) {
      _validate(widget.controller.text);
    }
  }

  void _validate(String text) {
    if (widget.validator != null) {
      final err = widget.validator!(text);
      if (err != _inlineError) {
        setState(() {
          _inlineError = err;
        });
      }
    } else if (widget.isRequired && _touched && text.trim().isEmpty) {
      if (_inlineError != 'This field is required') {
        setState(() {
          _inlineError = 'This field is required';
        });
      }
    } else if (_inlineError != null) {
      setState(() {
        _inlineError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveError = widget.errorText ?? _inlineError;

    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization,
      inputFormatters: [
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
      onChanged: (val) {
        _touched = true;
        _validate(val);
        widget.onChanged?.call(val);
      },
      decoration: InputDecoration(
        labelText: widget.isRequired ? '${widget.label} *' : widget.label,
        labelStyle: AppTextStyles.caption(fontSize: 12, color: AppColors.textMuted),
        hintText: widget.hintText,
        hintStyle: AppTextStyles.hint(fontSize: 12),
        prefixIcon: widget.icon != null ? Icon(widget.icon, size: 18, color: AppColors.textMuted) : null,
        prefixIconConstraints: widget.icon != null ? const BoxConstraints(minWidth: 36, minHeight: 24) : null,
        helperText: effectiveError == null ? widget.helperText : null,
        helperStyle: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
        helperMaxLines: 2,
        errorText: effectiveError,
        errorStyle: AppTextStyles.caption(fontSize: 10, color: AppColors.negativeRed),
        errorMaxLines: 2,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        filled: true,
        fillColor: AppColors.cream.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.negativeRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.negativeRed, width: 1.5),
        ),
      ),
    );
  }
}
