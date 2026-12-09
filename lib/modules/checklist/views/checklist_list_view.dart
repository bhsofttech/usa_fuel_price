import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/checklist_controller.dart';
import '../widgets/checklist_card.dart';

class ChecklistListView extends StatefulWidget {
  const ChecklistListView({super.key});

  @override
  State<ChecklistListView> createState() => _ChecklistListViewState();
}

class _ChecklistListViewState extends State<ChecklistListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChecklistController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspections & Checklists'),
      ),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchController,
              hintText: 'Search inspection checklists...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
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
              final types = ['all', ...AppConstants.inspectionTypes];
              final selectedType = controller.selectedTypeFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: types.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final t = types[idx];
                  final isSel = selectedType == t;
                  return ModernFilterPill(
                    label: t == 'all' ? 'All Types' : t,
                    selected: isSel,
                    accentColor: AppColors.success,
                    onTap: () => controller.onTypeFilterChanged(t),
                  );
                },
              );
            }),
          ),
          Obx(() {
            if (controller.persistentIssues.isEmpty) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${controller.persistentIssues.length} recurring item(s) need attention across previous inspections',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.checklists.isEmpty) {
                final hasActiveFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedTypeFilter.value != 'all' ||
                    controller.selectedConditionFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.fact_check_outlined,
                  title: hasActiveFilters ? 'No Matching Checklists' : 'No Checklists Found',
                  message: hasActiveFilters
                      ? 'Try clearing your search or filters to see all inspections.'
                      : 'Perform routine or pre-trip vehicle condition inspections to ensure reliability and safety.',
                  actionText: hasActiveFilters ? 'Clear Filters' : 'Start Inspection',
                  onAction: () {
                    if (hasActiveFilters) {
                      _searchController.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addChecklist);
                    }
                  },
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.checklists.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final chk = controller.checklists[index];
                  final vName = controller.getVehicleName(chk.vehicleId);

                  return ChecklistCard(
                    checklist: chk,
                    vehicleName: vName,
                    onTap: () => Get.toNamed(AppRoutes.checklistDetail, arguments: chk.id),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_checklists',
        onPressed: () => Get.toNamed(AppRoutes.addChecklist),
        backgroundColor: AppColors.success,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Start Inspection'),
      ),
    );
  }
}
