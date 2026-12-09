import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/maintenance_controller.dart';
import '../widgets/maintenance_card.dart';

class MaintenanceListView extends StatefulWidget {
  const MaintenanceListView({super.key});

  @override
  State<MaintenanceListView> createState() => _MaintenanceListViewState();
}

class _MaintenanceListViewState extends State<MaintenanceListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MaintenanceController>()
        ? Get.find<MaintenanceController>()
        : Get.put(MaintenanceController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance & Service'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.notifications_active_outlined, size: 20),
              tooltip: 'Service Reminders',
              onPressed: () => Get.toNamed(AppRoutes.reminderList),
              constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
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
              icon: const Icon(Icons.category_outlined, size: 20),
              tooltip: 'Service Categories',
              onPressed: () => Get.toNamed(AppRoutes.maintenanceCategories),
              constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
              padding: EdgeInsets.zero,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.sort_rounded, size: 20),
              tooltip: 'Sort Services',
              onPressed: () => _showSortBottomSheet(context, controller),
              constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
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
              hintText: 'Search title, mechanic, parts...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              trailingFilter: CompactDropdownPill<String>(
                value: controller.selectedVehicleFilter.value,
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All Vehicles')),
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
              final selected = controller.selectedCategoryFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  ModernFilterPill(
                    label: 'All Services',
                    selected: selected == 'all',
                    accentColor: AppColors.maintenance,
                    onTap: () => controller.onCategoryFilterChanged('all'),
                  ),
                  ...controller.categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ModernFilterPill(
                        label: c.name,
                        selected: selected == c.id,
                        accentColor: AppColors.maintenance,
                        onTap: () => controller.onCategoryFilterChanged(c.id),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          Obx(() {
            final stats = controller.statistics;
            final totalCost = (stats['totalCost'] as num?)?.toDouble() ?? 0.0;
            final totalLabor = (stats['totalLabor'] as num?)?.toDouble() ?? 0.0;
            final totalParts = (stats['totalParts'] as num?)?.toDouble() ?? 0.0;

            return SummaryStatStrip(
              items: [
                SummaryStatItem(
                  label: 'Total Cost',
                  value: AppFormatters.currency(totalCost),
                  valueColor: AppColors.maintenance,
                ),
                SummaryStatItem(
                  label: 'Labor Total',
                  value: AppFormatters.currency(totalLabor),
                ),
                SummaryStatItem(
                  label: 'Parts Total',
                  value: AppFormatters.currency(totalParts),
                ),
              ],
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.records.isEmpty) {
                final hasFilter = controller.searchQuery.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedCategoryFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.build_circle_outlined,
                  title: hasFilter ? 'No Matching Services' : 'No Maintenance Records',
                  message: hasFilter
                      ? 'No service records match your active search or filters.'
                      : 'Log oil changes, inspections, brake services and tune-ups.',
                  actionText: hasFilter ? 'Clear Filters' : 'Add Maintenance Record',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.searchQuery.value = '';
                      controller.selectedVehicleFilter.value = 'all';
                      controller.selectedCategoryFilter.value = 'all';
                      controller.loadRecords();
                      controller.loadStatistics();
                    } else {
                      Get.toNamed(AppRoutes.addMaintenance);
                    }
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadRecords();
                  await controller.loadStatistics();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                  itemCount: controller.records.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (ctx, index) {
                    final record = controller.records[index];
                    final vName = controller.getVehicleName(record.vehicleId);

                    return MaintenanceCard(
                      record: record,
                      vehicleName: vName,
                      onTap: () => Get.toNamed(AppRoutes.maintenanceDetail, arguments: record.id),
                      onEdit: () => Get.toNamed(AppRoutes.editMaintenance, arguments: record),
                      onDelete: () => ConfirmationDialog.show(
                        title: 'Delete Service Record',
                        message:
                            'Delete "${record.title}" (${AppFormatters.currency(record.totalCost)})?',
                        isDestructive: true,
                        onConfirm: () => controller.deleteRecord(record.id),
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
        heroTag: 'fab_maintenance',
        onPressed: () => Get.toNamed(AppRoutes.addMaintenance),
        backgroundColor: AppColors.maintenance,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Service'),
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context, MaintenanceController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Text(
                  'Sort Maintenance Records',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                  ),
                ),
              ),
              const Divider(),
              _buildSortOption(ctx, controller, 'date_desc', 'Date (Newest first)'),
              _buildSortOption(ctx, controller, 'date_asc', 'Date (Oldest first)'),
              _buildSortOption(ctx, controller, 'cost_desc', 'Cost (Highest first)'),
              _buildSortOption(ctx, controller, 'cost_asc', 'Cost (Lowest first)'),
              _buildSortOption(ctx, controller, 'odometer_desc', 'Odometer (Highest first)'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(BuildContext ctx, MaintenanceController controller, String key, String label) {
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
        trailing: isSel ? Icon(Icons.check_circle_rounded, color: accentColor, size: 20) : null,
        onTap: () {
          controller.onSortChanged(key);
          Navigator.pop(ctx);
        },
      );
    });
  }
}
