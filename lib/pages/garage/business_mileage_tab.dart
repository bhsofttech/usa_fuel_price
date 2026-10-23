import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_business_trip_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/configure_tax_rate_modal.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// US Business Mileage & Tax Deduction Tracker Tab.
/// Tracks business vs. personal miles, odometer intervals, and user-configured IRS rates.
/// Zero dummy data, zero prefilled values, 100% offline.
class BusinessMileageTab extends StatefulWidget {
  const BusinessMileageTab({super.key});

  @override
  State<BusinessMileageTab> createState() => _BusinessMileageTabState();
}

class _BusinessMileageTabState extends State<BusinessMileageTab> {
  final GarageController controller = Get.find<GarageController>();

  final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  final NumberFormat _numFormat = NumberFormat('#,##0.0', 'en_US');
  final DateFormat _dateFormat = DateFormat('MMM dd, yyyy · hh:mm a');

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicles = controller.vehicles;
      final trips = controller.filteredBusinessTrips;
      final selectedVehicleId = controller.filterVehicleId.value;
      final selectedYear = controller.selectedTaxYear.value;
      final rateConfig = controller.getRateConfigForYear(selectedYear);

      // Compute summary metrics for selected year & vehicle
      final summary = FuelAndMileageCalculatorService.calculateTaxYearSummary(
        taxYear: selectedYear,
        trips: controller.businessTrips,
        rateConfig: rateConfig,
        vehicleId: selectedVehicleId,
      );

      return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'log_business_trip_fab',
          onPressed: () {
            AddEditBusinessTripModal.show(context, vehicleId: selectedVehicleId);
          },
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_road_rounded, size: 20),
          label: Text(
            'Log Trip',
            style: AppTextStyles.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          children: [
            // Vehicle Filter Chips
            _buildVehicleFilterRow(vehicles, selectedVehicleId),
            const SizedBox(height: 12),

            // Tax Year & Rate Header Row
            _buildTaxYearAndRateBar(selectedYear, rateConfig),
            const SizedBox(height: 14),

            // Summary Deduction Card
            _buildSummaryCard(summary, rateConfig),
            const SizedBox(height: 16),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Trip Log',
                      style: AppTextStyles.display(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        '${trips.length}',
                        style: AppTextStyles.eyebrow(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    AddEditBusinessTripModal.show(context,
                        vehicleId: selectedVehicleId);
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Trip'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    textStyle: AppTextStyles.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Trip Cards or Empty State
            if (trips.isEmpty)
              _buildEmptyState(selectedVehicleId)
            else
              ...trips.map((trip) => _buildTripCard(trip, rateConfig)),

            const SizedBox(height: 18),

            // IRS Disclaimer Card
            _buildDisclaimerCard(),
            const SizedBox(height: 80),
          ],
        ),
      );
    });
  }

  // --- VEHICLE FILTER CHIPS ---
  Widget _buildVehicleFilterRow(
      List<VehicleProfile> vehicles, String? selectedVehicleId) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: 'All Vehicles',
            isSelected: selectedVehicleId == null,
            onTap: () => controller.filterVehicleId.value = null,
          ),
          ...vehicles.map(
            (v) => Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _buildFilterChip(
                label: v.displayName,
                isSelected: selectedVehicleId == v.id,
                isArchived: v.isArchived,
                onTap: () => controller.filterVehicleId.value = v.id,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    bool isArchived = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.ink : AppColors.line,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isArchived) ...[
              Icon(
                Icons.archive_outlined,
                size: 13,
                color: isSelected ? Colors.white70 : AppColors.textMuted,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.body(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TAX YEAR SELECTOR & RATE BANNER ---
  Widget _buildTaxYearAndRateBar(
      int selectedYear, TaxYearRateConfig? rateConfig) {
    final currentYear = DateTime.now().year;
    final availableYears = <int>{
      currentYear,
      currentYear - 1,
      currentYear - 2,
      selectedYear,
      ...controller.taxRates.map((r) => r.taxYear),
      ...controller.businessTrips.map((t) => t.dateTime.year),
    }.toList()
      ..sort((a, b) => b.compareTo(a));

    final hasRate = rateConfig != null && rateConfig.ratePerMile > 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 16, color: AppColors.ink),
                  const SizedBox(width: 6),
                  Text(
                    'Tax Year:',
                    style: AppTextStyles.eyebrow(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedYear,
                      isDense: true,
                      borderRadius: BorderRadius.circular(8),
                      icon: const Icon(Icons.arrow_drop_down,
                          color: AppColors.ink, size: 20),
                      items: availableYears.map((yr) {
                        return DropdownMenuItem<int>(
                          value: yr,
                          child: Text(
                            '$yr Tax Year',
                            style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedTaxYear.value = val;
                        }
                      },
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ConfigureTaxRateModal.show(context, taxYear: selectedYear);
                },
                icon: Icon(
                  hasRate ? Icons.tune_rounded : Icons.add_circle_outline,
                  size: 14,
                ),
                label: Text(hasRate ? 'Edit Rate' : 'Set IRS Rate'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.line),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: AppTextStyles.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: hasRate
                  ? AppColors.correctBg
                  : AppColors.goldTint.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasRate
                    ? AppColors.sage.withValues(alpha: 0.3)
                    : AppColors.gold.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasRate
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  size: 16,
                  color: hasRate ? AppColors.sage : AppColors.gold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasRate
                        ? 'User Standard Rate: \$${rateConfig.ratePerMile.toStringAsFixed(3)} / mile'
                            '${rateConfig.sourceNote != null && rateConfig.sourceNote!.isNotEmpty ? ' (${rateConfig.sourceNote})' : ''}'
                        : 'No rate configured for $selectedYear. Set your user-verified standard rate to calculate dollar deductions.',
                    style: AppTextStyles.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: hasRate ? AppColors.sage : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SUMMARY CARD ---
  Widget _buildSummaryCard(
      TaxYearMileageSummary summary, TaxYearRateConfig? rateConfig) {
    final hasRate = rateConfig != null && rateConfig.ratePerMile > 0;
    final totalMiles = summary.totalBusinessMiles + summary.totalPersonalMiles;
    final businessPct =
        totalMiles > 0 ? (summary.totalBusinessMiles / totalMiles) * 100 : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${summary.taxYear} TAX MILEAGE DEDUCTION',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOnInkMuted,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.inkSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${summary.businessTripCount} Business Trips',
                  style: AppTextStyles.eyebrow(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnInkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                hasRate && summary.totalEstimatedDeduction != null
                    ? _currencyFormat.format(summary.totalEstimatedDeduction)
                    : '--',
                style: AppTextStyles.display(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navSelected,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hasRate ? 'est. deduction' : '(Set rate to calculate)',
                style: AppTextStyles.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textOnInkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'BUSINESS MILES',
                  value: '${_numFormat.format(summary.totalBusinessMiles)} mi',
                  color: Colors.white,
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildMetricTile(
                    label: 'PERSONAL MILES',
                    value: '${_numFormat.format(summary.totalPersonalMiles)} mi',
                    color: AppColors.textOnInkSecondary,
                  ),
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildMetricTile(
                    label: 'BUSINESS USE',
                    value: totalMiles > 0
                        ? '${businessPct.toStringAsFixed(1)}%'
                        : '0.0%',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          // Purpose pills breakdown if business miles exist
          if (summary.milesByPurpose.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 10),
            Text(
              'MILEAGE BY PURPOSE',
              style: AppTextStyles.eyebrow(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.textOnInkMuted,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: summary.milesByPurpose.entries.map((entry) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.inkSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${entry.key.displayName}: ${_numFormat.format(entry.value)} mi',
                    style: AppTextStyles.eyebrow(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOnInkSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.eyebrow(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnInkMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // --- TRIP CARD ---
  Widget _buildTripCard(BusinessTripModel trip, TaxYearRateConfig? rateConfig) {
    final vehicle = controller.vehicleMap[trip.vehicleId];
    final isBusiness = trip.category == MileageCategory.business;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBusiness ? AppColors.line : AppColors.line.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Date + Badges + Menu
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isBusiness
                                ? Icons.business_center_rounded
                                : Icons.directions_car_rounded,
                            size: 15,
                            color: isBusiness ? AppColors.ink : AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _dateFormat.format(trip.dateTime),
                            style: AppTextStyles.eyebrow(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Vehicle badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              vehicle?.displayName ?? 'Vehicle',
                              style: AppTextStyles.eyebrow(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Category badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isBusiness
                                  ? AppColors.ink
                                  : AppColors.cream,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              trip.category.displayName.toUpperCase(),
                              style: AppTextStyles.eyebrow(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: isBusiness ? Colors.white : AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Purpose badge
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.goldTint.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                trip.purpose.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.eyebrow(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      size: 20, color: AppColors.textMuted),
                  borderRadius: BorderRadius.circular(10),
                  onSelected: (val) {
                    if (val == 'edit') {
                      AddEditBusinessTripModal.show(context, trip: trip);
                    } else if (val == 'delete') {
                      _showDeleteTripDialog(trip);
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined,
                              size: 16, color: AppColors.ink),
                          const SizedBox(width: 8),
                          Text('Edit Trip',
                              style: AppTextStyles.body(
                                  fontSize: 13, color: AppColors.ink)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete_outline,
                              size: 16, color: AppColors.brick),
                          const SizedBox(width: 8),
                          Text('Delete Trip',
                              style: AppTextStyles.body(
                                  fontSize: 13, color: AppColors.brick)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(color: AppColors.line, height: 1),

          // Main Stats Row: Distance & Deduction
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISTANCE LOGGED',
                        style: AppTextStyles.eyebrow(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_numFormat.format(trip.businessMiles)} mi',
                        style: AppTextStyles.display(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Odo: ${_numFormat.format(trip.startOdometer)} → ${_numFormat.format(trip.endOdometer)}',
                        style: AppTextStyles.body(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isBusiness && trip.estimatedDeduction != null
                        ? AppColors.correctBg
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isBusiness && trip.estimatedDeduction != null
                          ? AppColors.sage.withValues(alpha: 0.3)
                          : AppColors.line,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        isBusiness ? 'EST. DEDUCTION' : 'NON-DEDUCTIBLE',
                        style: AppTextStyles.eyebrow(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isBusiness && trip.estimatedDeduction != null
                              ? AppColors.sage
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isBusiness
                            ? (trip.estimatedDeduction != null
                                ? _currencyFormat.format(trip.estimatedDeduction)
                                : 'No Rate Set')
                            : '--',
                        style: AppTextStyles.body(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isBusiness && trip.estimatedDeduction != null
                              ? AppColors.sage
                              : AppColors.textMuted,
                        ),
                      ),
                      if (isBusiness && trip.businessUsePercentage < 100) ...[
                        Text(
                          '${trip.businessUsePercentage.toStringAsFixed(0)}% business',
                          style: AppTextStyles.eyebrow(
                            fontSize: 9,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Origin / Destination / Client row if present
          if ((trip.clientOrBusinessName != null &&
                  trip.clientOrBusinessName!.isNotEmpty) ||
              (trip.startLocation != null && trip.startLocation!.isNotEmpty) ||
              (trip.destination != null && trip.destination!.isNotEmpty)) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cream.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (trip.clientOrBusinessName != null &&
                      trip.clientOrBusinessName!.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.apartment_rounded,
                            size: 13, color: AppColors.inkSoft),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            trip.clientOrBusinessName!,
                            style: AppTextStyles.body(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  if ((trip.startLocation != null &&
                          trip.startLocation!.isNotEmpty) ||
                      (trip.destination != null &&
                          trip.destination!.isNotEmpty)) ...[
                    Row(
                      children: [
                        const Icon(Icons.route_outlined,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${trip.startLocation ?? 'Origin'} → ${trip.destination ?? 'Destination'}',
                            style: AppTextStyles.body(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (trip.notes != null && trip.notes!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(
                'Note: ${trip.notes}',
                style: AppTextStyles.body(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- EMPTY STATE ---
  Widget _buildEmptyState(String? selectedVehicleId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_road_rounded,
              size: 36,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No Mileage Trips Logged',
            style: AppTextStyles.display(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Log business trips with starting and ending odometer readings to maintain an IRS-compliant log and track your estimated mileage deductions.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () {
              AddEditBusinessTripModal.show(context,
                  vehicleId: selectedVehicleId);
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Log First Business Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: AppTextStyles.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- DISCLAIMER CARD ---
  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.gavel_rounded, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tax Disclaimer: This application provides calculation estimates based strictly on user-entered mileage records and user-configured tax rates for general recordkeeping. It does not provide formal tax, accounting, or legal advice. Refer to official IRS publications (e.g., Publication 463 / Notice 2024-08) or a certified tax professional for filing requirements.',
              style: AppTextStyles.body(
                fontSize: 10,
                color: AppColors.textMuted,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- DELETE CONFIRMATION DIALOG ---
  void _showDeleteTripDialog(BusinessTripModel trip) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Trip Record?',
          style: AppTextStyles.display(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.brick,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this trip record (${trip.businessMiles.toStringAsFixed(1)} miles on ${_dateFormat.format(trip.dateTime)})? This action cannot be undone.',
          style: AppTextStyles.body(fontSize: 13, color: AppColors.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: AppTextStyles.body(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await controller.deleteBusinessTrip(trip.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Delete',
              style: AppTextStyles.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
