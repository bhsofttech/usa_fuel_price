import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';
import 'package:usa_gas_price/modules/vehicles/views/add_edit_vehicle_view.dart';
import 'package:usa_gas_price/routes/app_routes.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/vehicle_controller.dart';
import '../widgets/vehicle_card.dart';

class VehicleListView extends StatefulWidget {
  const VehicleListView({super.key});

  @override
  State<VehicleListView> createState() => _VehicleListViewState();
}

class _VehicleListViewState extends State<VehicleListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VehicleController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.sort_rounded, size: 20),
              tooltip: 'Sort Vehicles',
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
              hintText: 'Search make, model, name, plate...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(() {
              final current = controller.selectedStatusFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                children: [
                  ModernFilterPill(
                    label: 'Active',
                    selected: current == 'Active',
                    onTap: () => controller.onStatusFilterChanged('Active'),
                  ),
                  const SizedBox(width: 8),
                  ModernFilterPill(
                    label: 'Archived',
                    selected: current == 'Archived',
                    onTap: () => controller.onStatusFilterChanged('Archived'),
                  ),
                  const SizedBox(width: 8),
                  ModernFilterPill(
                    label: 'Sold',
                    selected: current == 'Sold',
                    onTap: () => controller.onStatusFilterChanged('Sold'),
                  ),
                  const SizedBox(width: 8),
                  ModernFilterPill(
                    label: 'All',
                    selected: current == 'All',
                    onTap: () => controller.onStatusFilterChanged('All'),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.vehicles.isEmpty) {
                final hasFilter =
                    controller.searchQuery.value.isNotEmpty ||
                    controller.selectedStatusFilter.value != 'Active';
                return EmptyStateWidget(
                  icon: Icons.directions_car_outlined,
                  title: hasFilter
                      ? 'No Matching Vehicles'
                      : 'No Vehicles Found',
                  message: hasFilter
                      ? 'No vehicles match your current search or filter.'
                      : 'Add your first vehicle to start tracking fuel, maintenance, and expenses.',
                  actionText: hasFilter ? 'Clear Filters' : 'Add Vehicle',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.searchQuery.value = '';
                      controller.onStatusFilterChanged('Active');
                    } else {
                      Get.toNamed(AppRoutes.addVehicle);
                    }
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadVehicles,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                  itemCount: controller.vehicles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (ctx, index) {
                    final vehicle = controller.vehicles[index];
                    return VehicleCard(
                      vehicle: vehicle,
                      onTap: () => Get.toNamed(
                        AppRoutes.vehicleDetail,
                        arguments: vehicle.id,
                      ),
                      onSetDefault: () =>
                          controller.setDefaultVehicle(vehicle.id),
                      onEdit: () => Get.toNamed(
                        AppRoutes.editVehicle,
                        arguments: vehicle,
                      ),
                      onArchive: () => ConfirmationDialog.show(
                        title: 'Archive Vehicle',
                        message:
                            'Archive "${vehicle.name}"? It will be hidden from active defaults and can be restored anytime.',
                        onConfirm: () => controller.archiveVehicle(vehicle.id),
                      ),
                      onRestore: () => controller.restoreVehicle(vehicle.id),
                      onDelete: () => ConfirmationDialog.show(
                        title: 'Delete Vehicle',
                        message:
                            'Permanently delete "${vehicle.name}"? All associated fuel and expense records will also be permanently deleted.',
                        isDestructive: true,
                        onConfirm: () => controller.deleteVehicle(vehicle.id),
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
        heroTag: 'fab_vehicles',
        onPressed: () => Get.find<GoogleAdsController>().navigateWithAd(
          nextPage: AddEditVehicleView(),
        ),
        //  Get.toNamed(AppRoutes.addVehicle),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Vehicle'),
      ),
    );
  }

  void _showSortBottomSheet(
    BuildContext context,
    VehicleController controller,
  ) {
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
                  'Sort Vehicles',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const Divider(),
              _buildSortTile(
                ctx,
                controller,
                'name_asc',
                'Name (A to Z)',
                Icons.sort_by_alpha_rounded,
              ),
              _buildSortTile(
                ctx,
                controller,
                'name_desc',
                'Name (Z to A)',
                Icons.sort_by_alpha_rounded,
              ),
              _buildSortTile(
                ctx,
                controller,
                'year_desc',
                'Year (Newest first)',
                Icons.calendar_today_rounded,
              ),
              _buildSortTile(
                ctx,
                controller,
                'year_asc',
                'Year (Oldest first)',
                Icons.calendar_today_outlined,
              ),
              _buildSortTile(
                ctx,
                controller,
                'odometer_desc',
                'Odometer (Highest first)',
                Icons.speed_rounded,
              ),
              _buildSortTile(
                ctx,
                controller,
                'odometer_asc',
                'Odometer (Lowest first)',
                Icons.speed_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortTile(
    BuildContext ctx,
    VehicleController controller,
    String sortKey,
    String label,
    IconData icon,
  ) {
    return Obx(() {
      final isSelected = controller.sortBy.value == sortKey;
      final accentColor = AppColors.adaptiveAccent(ctx);
      return ListTile(
        leading: Icon(
          icon,
          size: 20,
          color: isSelected ? accentColor : AppColors.adaptiveTextMuted(ctx),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? accentColor
                : AppColors.adaptiveTextPrimary(ctx),
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: accentColor, size: 20)
            : null,
        onTap: () {
          controller.onSortChanged(sortKey);
          Navigator.pop(ctx);
        },
      );
    });
  }
}
