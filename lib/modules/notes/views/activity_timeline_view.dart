import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/timeline_controller.dart';
import '../widgets/timeline_item_card.dart';

class ActivityTimelineView extends StatefulWidget {
  const ActivityTimelineView({super.key});

  @override
  State<ActivityTimelineView> createState() => _ActivityTimelineViewState();
}

class _ActivityTimelineViewState extends State<ActivityTimelineView> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _activityTypes = [
    'all',
    'Fuel',
    'Maintenance',
    'Repair',
    'Tires',
    'Battery',
    'Inspection',
    'Note',
    'Expense',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TimelineController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Activity Timeline'),
      ),
      body: Column(
        children: [
          // Search & Vehicle selector
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchController,
              hintText: 'Search timeline events...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              onClear: () {
                _searchController.clear();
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

          // Activity Type Filter Chips
          SizedBox(
            height: 44,
            child: Obx(() {
              final selectedType = controller.selectedTypeFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: _activityTypes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final type = _activityTypes[index];
                  return ModernFilterPill(
                    label: type == 'all' ? 'All Activities' : type,
                    selected: selectedType == type,
                    accentColor: AppColors.accent,
                    onTap: () => controller.onTypeFilterChanged(type),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 6),

          // Timeline Stream
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.timelineItems.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedTypeFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.timeline_rounded,
                  title: hasFilters ? 'No Matching Events' : 'No Timeline Events',
                  message: hasFilters
                      ? 'Try clearing your search or filters to view all timeline events.'
                      : 'Your vehicle activities, fuel ups, services, repairs, tire changes, and notes will show here in chronological order.',
                  actionText: hasFilters ? 'Clear Filters' : null,
                  onAction: hasFilters
                      ? () {
                          _searchController.clear();
                          controller.clearFilters();
                        }
                      : null,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: controller.timelineItems.length,
                itemBuilder: (ctx, index) {
                  final item = controller.timelineItems[index];
                  final vName = controller.getVehicleName(item.vehicleId);
                  final isLast = index == controller.timelineItems.length - 1;

                  return TimelineItemCard(
                    item: item,
                    vehicleName: vName,
                    isLast: isLast,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
