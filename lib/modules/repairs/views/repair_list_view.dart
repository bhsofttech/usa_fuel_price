import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/repair_controller.dart';
import '../widgets/repair_card.dart';

class RepairListView extends StatefulWidget {
  const RepairListView({super.key});

  @override
  State<RepairListView> createState() => _RepairListViewState();
}

class _RepairListViewState extends State<RepairListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<RepairController>()
        ? Get.find<RepairController>()
        : Get.put(RepairController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repairs & Fixes'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.history_edu_rounded, size: 20),
              tooltip: 'Repeated Issues Analysis',
              onPressed: () => Get.toNamed(AppRoutes.repeatedRepairs),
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
              tooltip: 'Repair Categories',
              onPressed: () => Get.toNamed(AppRoutes.repairCategories),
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
              tooltip: 'Sort Repairs',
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
              hintText: 'Search repairs, parts, shop...',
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
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                Obx(() {
                  if (controller.repeatedRepairs.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: AppColors.danger,
                      ),
                      label: Text(
                        '${controller.repeatedRepairs.length} Repeated Issues',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                      backgroundColor: AppColors.danger.withValues(alpha: 0.12),
                      side: BorderSide(color: AppColors.danger.withValues(alpha: 0.45)),
                      onPressed: () => Get.toNamed(AppRoutes.repeatedRepairs),
                    ),
                  );
                }),
                Obx(() {
                  final range = controller.selectedDateRange.value;
                  return ModernFilterPill(
                    label: range == null
                        ? 'Date Range'
                        : '${Formatters.date(range.start)} - ${Formatters.date(range.end)}',
                    icon: Icons.calendar_month_outlined,
                    selected: range != null,
                    accentColor: AppColors.repair,
                    onTap: () async {
                      if (range != null) {
                        controller.onDateRangeChanged(null);
                      } else {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          controller.onDateRangeChanged(picked);
                        }
                      }
                    },
                  );
                }),
              ],
            ),
          ),
          Obx(() {
            final stats = controller.statistics;
            final totalCost = (stats['totalCost'] as num?)?.toDouble() ?? 0.0;
            final totalCount = (stats['totalCount'] as num?)?.toInt() ?? 0;
            final totalLabor = (stats['totalLabor'] as num?)?.toDouble() ?? 0.0;
            final totalParts = (stats['totalParts'] as num?)?.toDouble() ?? 0.0;

            return SummaryStatStrip(
              items: [
                SummaryStatItem(
                  label: 'Total Spent',
                  value: Formatters.currency(totalCost),
                  valueColor: AppColors.danger,
                ),
                SummaryStatItem(
                  label: 'Repairs',
                  value: '$totalCount records',
                ),
                SummaryStatItem(
                  label: 'Parts / Labor',
                  value:
                      '${Formatters.compactCurrency(totalParts)} / ${Formatters.compactCurrency(totalLabor)}',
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
                    controller.selectedDateRange.value != null ||
                    controller.selectedCategoryFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.car_repair_rounded,
                  title: hasFilter ? 'No Matching Repairs' : 'No Repair Records',
                  message: hasFilter
                      ? 'No repair logs match your active search or filters.'
                      : 'Track vehicle repairs, component failures, parts replaced and warranty details.',
                  actionText: hasFilter ? 'Clear Filters' : 'Log a Repair',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.searchQuery.value = '';
                      controller.selectedVehicleFilter.value = 'all';
                      controller.selectedDateRange.value = null;
                      controller.selectedCategoryFilter.value = 'all';
                      controller.loadRecords();
                      controller.loadStatistics();
                    } else {
                      Get.toNamed(AppRoutes.addRepair);
                    }
                  },
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.records.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final record = controller.records[index];
                  final vName = controller.getVehicleName(record.vehicleId);

                  return RepairCard(
                    record: record,
                    vehicleName: vName,
                    onTap: () => Get.toNamed(AppRoutes.repairDetail, arguments: record.id),
                    onEdit: () => Get.toNamed(AppRoutes.editRepair, arguments: record),
                    onDelete: () => ConfirmationDialog.show(
                      title: 'Delete Repair',
                      message:
                          'Delete "${record.title}" (${Formatters.currency(record.totalCost)})?',
                      isDestructive: true,
                      onConfirm: () => controller.deleteRecord(record.id),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_repairs',
        onPressed: () => Get.toNamed(AppRoutes.addRepair),
        backgroundColor: AppColors.repair,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Repair'),
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context, RepairController controller) {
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
                  'Sort Repairs',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                  ),
                ),
              ),
              const Divider(),
              _buildSortOption(ctx, controller, 'date_desc', 'Newest Date'),
              _buildSortOption(ctx, controller, 'date_asc', 'Oldest Date'),
              _buildSortOption(ctx, controller, 'cost_desc', 'Highest Cost'),
              _buildSortOption(ctx, controller, 'cost_asc', 'Lowest Cost'),
              _buildSortOption(ctx, controller, 'odometer_desc', 'Highest Odometer'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(BuildContext ctx, RepairController controller, String key, String label) {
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
