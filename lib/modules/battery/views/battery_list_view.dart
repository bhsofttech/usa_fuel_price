import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/battery_controller.dart';
import '../widgets/battery_card.dart';

class BatteryListView extends StatefulWidget {
  const BatteryListView({super.key});

  @override
  State<BatteryListView> createState() => _BatteryListViewState();
}

class _BatteryListViewState extends State<BatteryListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<BatteryController>()
        ? Get.find<BatteryController>()
        : Get.put(BatteryController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Battery Management'),
      ),
      body: Column(
        children: [
          Obx(
            () => SearchFilterBar(
              controller: _searchController,
              hintText: 'Search brand, CCA, spec...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              trailingFilter: CompactDropdownPill<String>(
                value: controller.selectedVehicleFilter.value,
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All Cars')),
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
              final statuses = ['all', 'Installed', 'Replaced', 'Stored', 'Testing Required'];
              final selectedStatus = controller.selectedStatusFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: statuses.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final s = statuses[idx];
                  final isSel = selectedStatus == s;
                  return ModernFilterPill(
                    label: s == 'all' ? 'All Status' : s,
                    selected: isSel,
                    onTap: () => controller.onStatusFilterChanged(s),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.records.isEmpty) {
                final hasFilter = controller.searchQuery.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedStatusFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.battery_charging_full_rounded,
                  title: hasFilter ? 'No Matching Batteries' : 'No Battery Records Found',
                  message: hasFilter
                      ? 'No battery records match your active search or filters.'
                      : 'Track battery installation, age, warranty expiration, and replacement history.',
                  actionText: hasFilter ? 'Clear Filters' : 'Add Battery',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.searchQuery.value = '';
                      controller.selectedVehicleFilter.value = 'all';
                      controller.onStatusFilterChanged('all');
                    } else {
                      Get.toNamed(AppRoutes.addBattery);
                    }
                  },
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.records.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final battery = controller.records[index];
                  final vName = controller.getVehicleName(battery.vehicleId);
                  final age = controller.getBatteryAge(battery);
                  final warranty = controller.getWarrantyStatus(battery);

                  return BatteryCard(
                    battery: battery,
                    vehicleName: vName,
                    ageString: age,
                    warrantyStatus: warranty,
                    onTap: () => Get.toNamed(AppRoutes.batteryDetail, arguments: battery.id),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_battery',
        onPressed: () => Get.toNamed(AppRoutes.addBattery),
        backgroundColor: AppColors.warning,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Battery'),
      ),
    );
  }
}
