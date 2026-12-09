import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/trip_controller.dart';

class TripListView extends StatefulWidget {
  const TripListView({super.key});

  @override
  State<TripListView> createState() => _TripListViewState();
}

class _TripListViewState extends State<TripListView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TripController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Management'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<String>(
              tooltip: 'Sort Trips',
              onSelected: controller.onSortChanged,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'date_desc', child: Text('Newest First')),
                PopupMenuItem(value: 'date_asc', child: Text('Oldest First')),
                PopupMenuItem(value: 'distance_desc', child: Text('Longest Distance')),
                PopupMenuItem(value: 'cost_desc', child: Text('Highest Cost')),
              ],
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                ),
                child: const Icon(Icons.sort_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final s = controller.statistics;
            final irsDed = (s['estimatedIrsDeduction'] as num? ?? 0).toDouble();
            return SummaryStatStrip(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              items: [
                SummaryStatItem(label: 'Trips', value: '${s['totalTrips'] ?? 0}'),
                SummaryStatItem(
                  label: 'Distance',
                  value: '${(s['totalDistance'] as num? ?? 0).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
                  valueColor: AppColors.adaptiveAccent(context),
                ),
                SummaryStatItem(
                  label: irsDed > 0 ? 'IRS Est.' : 'Total Cost',
                  value: Formatters.currency(irsDed > 0 ? irsDed : (s['totalCost'] as num? ?? 0)),
                  valueColor: irsDed > 0 ? AppColors.success : null,
                ),
              ],
            );
          }),
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search trip, destination, purpose...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              onClear: () {
                _searchCtrl.clear();
                controller.onSearchChanged('');
              },
              trailingFilter: CompactDropdownPill<String>(
                value: currentValue,
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All Cars')),
                  ...vehicles.map(
                    (v) => DropdownMenuItem(
                      value: v.id,
                      child: Text(v.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) controller.onVehicleFilterChanged(val);
                },
              ),
            );
          }),
          SizedBox(
            height: 44,
            child: Obx(() {
              final types = ['all', ...AppConstants.tripTypes];
              final selectedType = controller.selectedTypeFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: types.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final t = types[index];
                  return ModernFilterPill(
                    label: t == 'all' ? 'All Types' : t,
                    selected: selectedType == t,
                    accentColor: AppColors.accent,
                    onTap: () => controller.onTypeFilterChanged(t),
                  );
                },
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.trips.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedTypeFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.route_outlined,
                  title: hasFilters ? 'No Matching Trips' : 'No Trips Recorded',
                  message: hasFilters
                      ? 'Try clearing your search or filters to view all trips.'
                      : 'Log personal, business, commute, and road trips with distances and expenses.',
                  actionText: hasFilters ? 'Clear Filters' : 'Add Trip',
                  onAction: () {
                    if (hasFilters) {
                      _searchCtrl.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addTrip);
                    }
                  },
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.trips.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, idx) {
                  final trip = controller.trips[idx];
                  final iconColor = AppColors.adaptivePrimaryIcon(ctx);
                  return CustomCard(
                    onTap: () => Get.toNamed(AppRoutes.tripDetail, arguments: trip),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.route_rounded, color: iconColor, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trip.tripName,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.getVehicleName(trip.vehicleId)} • ${trip.startLocation} → ${trip.destination}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(label: trip.tripType, color: iconColor, compact: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${Formatters.dateFromString(trip.startDate)} • ${trip.totalDistance.toStringAsFixed(1)} ${trip.distanceUnit}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.adaptiveTextSecondary(ctx),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (AppFormatters.estimateIrsDeduction(
                                      distance: trip.totalDistance,
                                      distanceUnit: trip.distanceUnit,
                                      tripType: trip.tripType,
                                    ) >
                                    0)
                                  Text(
                                    'IRS Est. ${Formatters.currency(AppFormatters.estimateIrsDeduction(distance: trip.totalDistance, distanceUnit: trip.distanceUnit, tripType: trip.tripType))}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                Text(
                                  Formatters.currency(trip.totalCost),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.adaptiveTextPrimary(ctx),
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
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
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_trip_fab',
        onPressed: () => Get.toNamed(AppRoutes.addTrip),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Trip'),
      ),
    );
  }
}
