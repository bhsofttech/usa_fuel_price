import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/trip_controller.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/pages/tools/create_edit_trip_screen.dart';
import 'package:usa_gas_price/pages/tools/trip_analytics_screen.dart';
import 'package:usa_gas_price/services/trip_date_formatter.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class RouteTripCalculatorScreen extends StatefulWidget {
  const RouteTripCalculatorScreen({super.key});

  @override
  State<RouteTripCalculatorScreen> createState() =>
      _RouteTripCalculatorScreenState();
}

class _RouteTripCalculatorScreenState extends State<RouteTripCalculatorScreen> {
  late final TripController _tripController;

  @override
  void initState() {
    super.initState();
    // Ensure TripController is initialized
    _tripController = Get.isRegistered<TripController>()
        ? Get.find<TripController>()
        : Get.put(TripController());
  }

  void _openCreateTrip() {
    Get.to(() => const CreateEditTripScreen());
  }

  void _openEditTrip(TripModel trip) {
    Get.to(() => CreateEditTripScreen(existingTrip: trip));
  }

  void _confirmDeleteTrip(TripModel trip) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            side: const BorderSide(color: AppColors.line),
          ),
          title: Text(
            'Delete Trip?',
            style: AppTextStyles.display(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${trip.title}"? This trip record will be permanently removed from your device.',
            style: AppTextStyles.body(
              fontSize: 14,
              color: AppColors.inkSoft,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: AppTextStyles.body(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brick,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(this.context);
                Navigator.of(context).pop();
                final success = await _tripController.deleteTrip(trip.id);
                if (success && mounted) {
                  HapticFeedback.lightImpact();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Trip deleted successfully.'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppColors.brickDark,
                    ),
                  );
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTripDetails(TripModel trip) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      trip.title,
                      style: AppTextStyles.display(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.brick),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _openEditTrip(trip);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Created ${TripDateFormatter.formatTripDateTime(trip.createdAt, timeZoneName: _tripController.userTimezone.value)}',
                    style: AppTextStyles.caption(fontSize: 12),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Route Display
              Row(
                children: [
                  const Icon(Icons.trip_origin_rounded,
                      color: AppColors.sage, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${trip.fromCity.name}, ${trip.fromCity.state}',
                    style: AppTextStyles.body(fontWeight: FontWeight.w700),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward_rounded,
                        size: 16, color: AppColors.textMuted),
                  ),
                  const Icon(Icons.location_on_rounded,
                      color: AppColors.brick, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${trip.toCity.name}, ${trip.toCity.state}',
                    style: AppTextStyles.body(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Breakdown Grid
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Trip Type',
                      trip.isRoundTrip ? 'Round Trip (Return)' : 'One-Way',
                    ),
                    _buildDetailRow(
                      'Approx. Distance',
                      '${trip.effectiveDistanceMiles.toStringAsFixed(1)} miles (straight-line)',
                      isBold: true,
                    ),
                    if (trip.vehicleName != null && trip.vehicleName!.trim().isNotEmpty)
                      _buildDetailRow(
                        'Vehicle',
                        trip.vehicleName!,
                      ),
                    _buildDetailRow(
                      'Fuel Type',
                      trip.fuelType.displayName,
                    ),
                    _buildDetailRow(
                      'Vehicle Efficiency',
                      '${trip.fuelEfficiency} ${trip.fuelType.efficiencyUnit}',
                    ),
                    _buildDetailRow(
                      'Price per Unit',
                      '${currency.format(trip.fuelPrice)} ${trip.fuelType.priceUnit.replaceAll("\$ / ", "/")}',
                    ),
                    _buildDetailRow(
                      'Energy / Fuel Needed',
                      '${trip.energyNeeded.toStringAsFixed(1)} ${trip.fuelType.consumptionUnitName}',
                    ),
                    if (trip.tolls > 0)
                      _buildDetailRow(
                        'Highway Tolls',
                        currency.format(trip.effectiveTolls),
                      ),
                    const Divider(height: 14),
                    _buildDetailRow(
                      'Total Estimated Cost',
                      currency.format(trip.totalTripCost),
                      highlight: true,
                    ),
                    if (trip.hasActualExpense)
                      _buildDetailRow(
                        'Actual Logged Expense',
                        currency.format(trip.actualExpense!),
                        highlight: true,
                      ),
                    if (trip.passengerCount > 1)
                      _buildDetailRow(
                        'Cost per Person (${trip.passengerCount} travelers)',
                        currency.format(trip.costPerPerson),
                        highlight: true,
                      ),
                    _buildDetailRow(
                      'Cost per Mile',
                      '${currency.format(trip.costPerMile)}/mi',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.line.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 14, color: AppColors.textMuted),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Distance calculated offline via Haversine formula based on city coordinates. Note: Actual road driving routes may be 10–20% longer.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy Summary'),
                      onPressed: () {
                        final summary = '''
🚗 Trip Plan: ${trip.title}
----------------------------------------
📍 Route: ${trip.fromCity.name}, ${trip.fromCity.state} ➔ ${trip.toCity.name}, ${trip.toCity.state}
🛣️ Approx. Distance: ${trip.effectiveDistanceMiles.toStringAsFixed(1)} miles (Straight-Line, ${trip.isRoundTrip ? "Round Trip" : "One-Way"})
⛽ Fuel: ${trip.energyNeeded.toStringAsFixed(1)} ${trip.fuelType.consumptionUnitName} @ ${currency.format(trip.fuelPrice)}
💰 Total Budget: ${currency.format(trip.totalTripCost)}
${trip.passengerCount > 1 ? "👥 Cost per Person: ${currency.format(trip.costPerPerson)} (${trip.passengerCount} people)" : ""}
----------------------------------------
Saved in USA Fuel Price App
''';
                        Clipboard.setData(ClipboardData(text: summary));
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Trip summary copied to clipboard!'),
                            backgroundColor: AppColors.sage,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ink,
                    ),
                    icon: const Icon(Icons.edit_rounded,
                        size: 18, color: Colors.white),
                    label: const Text('Edit Trip',
                        style: TextStyle(color: Colors.white)),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _openEditTrip(trip);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption(fontSize: 12)),
          Text(
            value,
            style: AppTextStyles.tabularPrice(
              fontSize: highlight ? 14 : 12.5,
              fontWeight:
                  (isBold || highlight) ? FontWeight.w700 : FontWeight.w500,
              color: highlight ? AppColors.brick : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Route Trip Planner',
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Trip Analytics',
            icon: const Icon(Icons.analytics_outlined,
                color: AppColors.goldTint),
            onPressed: () => Get.to(() => const TripAnalyticsScreen()),
          ),
          IconButton(
            tooltip: 'Plan New Trip',
            icon: const Icon(Icons.add_circle_outline_rounded,
                color: AppColors.goldTint),
            onPressed: _openCreateTrip,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded, color: AppColors.goldTint),
        label: Text(
          'Plan New Trip',
          style: AppTextStyles.body(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: _openCreateTrip,
      ),
      body: SafeArea(
        child: Obx(() {
          if (_tripController.isLoadingTrips.value) {
            return const Center(
              child: SpinKitFadingCircle(color: AppColors.brick, size: 40.0),
            );
          }

          if (_tripController.savedTrips.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
                left: 6, right: 6, top: 14, bottom: 80),
            itemCount: _tripController.savedTrips.length + 1,
            separatorBuilder: (_, index) =>
                SizedBox(height: index == 0 ? 14 : 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildAnalyticsSummaryCard();
              }
              final trip = _tripController.savedTrips[index - 1];
              return _buildTripCard(trip);
            },
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.alt_route_rounded,
                size: 52,
                color: AppColors.brick,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Saved Trips Yet',
              style: AppTextStyles.display(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Plan your route across the US. Select your starting city and destination to calculate approximate distance, fuel consumption, and estimated costs offline.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                fontSize: 13.5,
                color: AppColors.textMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _openCreateTrip,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'Plan a New Route Trip',
                style: AppTextStyles.body(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsSummaryCard() {
    return GestureDetector(
      onTap: () => Get.to(() => const TripAnalyticsScreen()),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.ink, AppColors.inkSoft],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.insights_rounded,
                        size: 15, color: AppColors.goldTint),
                    const SizedBox(width: 6),
                    Text(
                      'TRIP EXPENSE & MILEAGE SUMMARY',
                      style: AppTextStyles.eyebrow(
                        color: AppColors.goldTint,
                        fontSize: 10.5,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Analytics',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 10, color: Colors.white),
                    ]
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Total Trip Cost
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        TripDateFormatter.formatCurrency(
                            _tripController.totalEstimatedCost),
                        style: AppTextStyles.displayTabular(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Cost',
                        style: AppTextStyles.caption(
                          color: AppColors.textOnInkMuted,
                          fontSize: 10.5,
                        ),
                      ),
                      if (_tripController.hasAnyActualExpenses)
                        Text(
                          'Act: ${TripDateFormatter.formatCurrency(_tripController.totalActualExpense)}',
                          style: const TextStyle(
                            color: AppColors.goldTint,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                _buildSummaryDivider(),
                // Total Trips
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${_tripController.totalTripsCount}',
                        style: AppTextStyles.displayTabular(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Trips',
                        style: AppTextStyles.caption(
                          color: AppColors.textOnInkMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildSummaryDivider(),
                // Total Distance
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        TripDateFormatter.formatDistance(
                            _tripController.totalDistanceMiles),
                        style: AppTextStyles.tabularPrice(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Distance',
                        style: AppTextStyles.caption(
                          color: AppColors.textOnInkMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }

  Widget _buildTripCard(TripModel trip) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 2);

    return GestureDetector(
      onTap: () => _showTripDetails(trip),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Title & Action Menu
            Row(
              children: [
                Expanded(
                  child: Text(
                    trip.title,
                    style: AppTextStyles.body(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      size: 20, color: AppColors.textMuted),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  onSelected: (val) {
                    if (val == 'edit') {
                      _openEditTrip(trip);
                    } else if (val == 'delete') {
                      _confirmDeleteTrip(trip);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit Trip'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 18, color: AppColors.brick),
                          SizedBox(width: 8),
                          Text('Delete',
                              style: TextStyle(color: AppColors.brick)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 5),

            // Date & Vehicle Row (Requirement 1)
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  TripDateFormatter.formatTripDateTime(
                    trip.createdAt,
                    timeZoneName: _tripController.userTimezone.value,
                  ),
                  style: AppTextStyles.caption(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
                if (trip.vehicleName != null &&
                    trip.vehicleName!.trim().isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.directions_car_rounded,
                            size: 11, color: AppColors.ink),
                        const SizedBox(width: 3),
                        Text(
                          trip.vehicleName!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Origin to Destination Route line
            Row(
              children: [
                const Icon(Icons.trip_origin_rounded,
                    color: AppColors.sage, size: 15),
                const SizedBox(width: 6),
                Text(
                  trip.fromCity.stateCode.isNotEmpty
                      ? '${trip.fromCity.name}, ${trip.fromCity.stateCode}'
                      : trip.fromCity.name,
                  style: AppTextStyles.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_forward_rounded,
                      size: 14, color: AppColors.textMuted),
                ),
                const Icon(Icons.location_on_rounded,
                    color: AppColors.brick, size: 15),
                const SizedBox(width: 6),
                Text(
                  trip.toCity.stateCode.isNotEmpty
                      ? '${trip.toCity.name}, ${trip.toCity.stateCode}'
                      : trip.toCity.name,
                  style: AppTextStyles.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Badges Row
            Row(
              children: [
                // Distance badge
                _buildBadge(
                  icon: Icons.alt_route_rounded,
                  label:
                      '${trip.effectiveDistanceMiles.toStringAsFixed(1)} mi${trip.isRoundTrip ? " (RT)" : ""}',
                  color: AppColors.inkSoft,
                ),
                const SizedBox(width: 6),

                // Fuel Type badge
                _buildBadge(
                  icon: trip.fuelType == VehicleFuelType.ev
                      ? Icons.electric_bolt_rounded
                      : Icons.local_gas_station_rounded,
                  label: trip.fuelType.shortName,
                  color: trip.fuelType == VehicleFuelType.ev
                      ? AppColors.sage
                      : AppColors.brick,
                ),
                const Spacer(),

                // Total estimated cost & actual if logged
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currency.format(trip.totalTripCost),
                      style: AppTextStyles.displayTabular(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    if (trip.hasActualExpense)
                      Text(
                        'Actual: ${currency.format(trip.actualExpense!)}',
                        style: AppTextStyles.caption(
                          fontSize: 10.5,
                          color: AppColors.sage,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else if (trip.passengerCount > 1)
                      Text(
                        '${currency.format(trip.costPerPerson)}/person',
                        style: AppTextStyles.caption(
                          fontSize: 10.5,
                          color: AppColors.brick,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
