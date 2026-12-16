import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';
import 'package:usa_gas_price/modules/fuel/views/add_edit_fuel_view.dart';
import 'package:usa_gas_price/routes/app_routes.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/fuel_controller.dart';
import '../widgets/fuel_card.dart';

class FuelListView extends StatefulWidget {
  const FuelListView({super.key});

  @override
  State<FuelListView> createState() => _FuelListViewState();
}

class _FuelListViewState extends State<FuelListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FuelController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fuel Log'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.date_range_outlined, size: 20),
              tooltip: 'Filter Date Range',
              onPressed: () => _pickDateRange(context, controller),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.sort_rounded, size: 20),
              tooltip: 'Sort Records',
              onPressed: () => _showSortBottomSheet(context, controller),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(
            () => SearchFilterBar(
              controller: _searchController,
              hintText: 'Search station, notes...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              trailingFilter: CompactDropdownPill<String>(
                value: controller.selectedVehicleFilter.value,
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('All Vehicles'),
                  ),
                  ...controller.activeVehicles.map(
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
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(() {
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                children: [
                  if (controller.selectedDateRange.value != null) ...[
                    InputChip(
                      label: Text(
                        '${AppFormatters.date(controller.selectedDateRange.value!.start)} - ${AppFormatters.date(controller.selectedDateRange.value!.end)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onDeleted: () => controller.onDateRangeChanged(null),
                      deleteIconColor: AppColors.adaptiveTextSecondary(context),
                    ),
                    const SizedBox(width: 8),
                  ],
                  ModernFilterPill(
                    label: 'All',
                    selected: controller.selectedFullTankFilter.value == null,
                    accentColor: AppColors.fuel,
                    onTap: () => controller.onFullTankFilterChanged(null),
                  ),
                  const SizedBox(width: 8),
                  ModernFilterPill(
                    label: 'Full Tank',
                    selected: controller.selectedFullTankFilter.value == true,
                    accentColor: AppColors.fuel,
                    onTap: () => controller.onFullTankFilterChanged(true),
                  ),
                  const SizedBox(width: 8),
                  ModernFilterPill(
                    label: 'Partial',
                    selected: controller.selectedFullTankFilter.value == false,
                    accentColor: AppColors.fuel,
                    onTap: () => controller.onFullTankFilterChanged(false),
                  ),
                ],
              );
            }),
          ),
          Obx(() {
            final stats = controller.fuelStatistics;
            final totalCost = (stats['totalCost'] as num?)?.toDouble() ?? 0.0;
            final totalQty =
                (stats['totalQuantity'] as num?)?.toDouble() ?? 0.0;
            final avgPrice =
                (stats['avgPricePerUnit'] as num?)?.toDouble() ?? 0.0;

            return SummaryStatStrip(
              items: [
                SummaryStatItem(
                  label: 'Total Spend',
                  value: AppFormatters.currency(totalCost),
                  valueColor: AppColors.fuel,
                ),
                SummaryStatItem(
                  label: 'Volume',
                  value:
                      '${totalQty.toStringAsFixed(1)} ${AppFormatters.shortFuelUnit()}',
                ),
                SummaryStatItem(
                  label: 'Avg Price',
                  value: AppFormatters.currency(avgPrice),
                ),
              ],
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.fuelRecords.isEmpty) {
                final hasFilter = controller.hasActiveFilters;
                return EmptyStateWidget(
                  icon: Icons.local_gas_station_outlined,
                  title: hasFilter
                      ? 'No Matching Fuel Logs'
                      : 'No Fuel Records',
                  message: hasFilter
                      ? 'No fuel records match your active search or filters.'
                      : 'Record your fill-ups to track gas prices, spending, and fuel economy.',
                  actionText: hasFilter ? 'Clear Filters' : 'Add Fuel Record',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addFuel);
                    }
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadFuelRecords();
                  await controller.loadStatistics();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                  itemCount: controller.fuelRecords.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (ctx, index) {
                    final record = controller.fuelRecords[index];
                    final vName = controller.getVehicleName(record.vehicleId);

                    return FuelCard(
                      record: record,
                      vehicleName: vName,
                      onTap: () => Get.toNamed(
                        AppRoutes.fuelDetail,
                        arguments: record.id,
                      ),
                      onEdit: () =>
                          Get.toNamed(AppRoutes.editFuel, arguments: record),
                      onDelete: () => ConfirmationDialog.show(
                        title: 'Delete Fuel Record',
                        message:
                            'Delete this fuel record of ${AppFormatters.currency(record.totalCost)}?',
                        isDestructive: true,
                        onConfirm: () => controller.deleteFuelRecord(record.id),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_fuel',
        onPressed: () => Get.find<GoogleAdsController>().navigateWithAd(
          nextPage: AddEditFuelView(
            initialVehicleId: Get.arguments is Map
                ? (Get.arguments as Map)['vehicleId'] as String?
                : null,
          ),
        ),

        // Get.toNamed(AppRoutes.addFuel),
        backgroundColor: AppColors.fuel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Fuel'),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    FuelController controller,
  ) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: controller.selectedDateRange.value,
    );
    if (range != null) {
      controller.onDateRangeChanged(range);
    }
  }

  void _showSortBottomSheet(BuildContext context, FuelController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Text(
                  'Sort Fuel Records',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                  ),
                ),
              ),
              const Divider(),
              _buildSortOption(
                ctx,
                controller,
                'date_desc',
                'Date (Newest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'date_asc',
                'Date (Oldest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'cost_desc',
                'Cost (Highest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'cost_asc',
                'Cost (Lowest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'odometer_desc',
                'Odometer (Highest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'odometer_asc',
                'Odometer (Lowest first)',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext ctx,
    FuelController controller,
    String key,
    String label,
  ) {
    return Obx(() {
      final isSel = controller.sortBy.value == key;
      final accentColor = AppColors.adaptiveAccent(ctx);
      return ListTile(
        title: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
            color: isSel ? accentColor : AppColors.adaptiveTextPrimary(ctx),
          ),
        ),
        trailing: isSel
            ? Icon(Icons.check_circle_rounded, color: accentColor, size: 20)
            : null,
        onTap: () {
          controller.onSortChanged(key);
          Navigator.pop(ctx);
        },
      );
    });
  }
}
