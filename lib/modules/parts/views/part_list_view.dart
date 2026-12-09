import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/part_accessory_controller.dart';

class PartListView extends StatefulWidget {
  const PartListView({super.key});

  @override
  State<PartListView> createState() => _PartListViewState();
}

class _PartListViewState extends State<PartListView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Installed':
      case 'Active':
        return AppColors.success;
      case 'Purchased':
      case 'In Stock':
        return AppColors.info;
      case 'Needs Replacement':
      case 'Defective':
        return AppColors.error;
      case 'Worn Out':
      case 'Removed':
        return AppColors.warning;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PartAccessoryController());

    return Scaffold(
      appBar: AppBar(title: const Text('Parts & Accessories')),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search part, brand, part #...',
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
              final cats = ['all', ...AppConstants.partCategories];
              final selectedCat = controller.selectedCategoryFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: cats.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final c = cats[index];
                  return ModernFilterPill(
                    label: c == 'all' ? 'All' : c,
                    selected: selectedCat == c,
                    accentColor: AppColors.maintenance,
                    onTap: () => controller.onCategoryFilterChanged(c),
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
              if (controller.parts.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedCategoryFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.settings_input_component_outlined,
                  title: hasFilters ? 'No Matching Parts' : 'No Parts or Accessories',
                  message: hasFilters
                      ? 'Try clearing your search or category filters.'
                      : 'Track spare parts, upgrades, installations, replacements, and warranties.',
                  actionText: hasFilters ? 'Clear Filters' : 'Add Part / Accessory',
                  onAction: () {
                    if (hasFilters) {
                      _searchCtrl.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addPart);
                    }
                  },
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.parts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, idx) {
                  final part = controller.parts[idx];
                  final sc = _statusColor(ctx, part.status);
                  return CustomCard(
                    onTap: () => Get.toNamed(AppRoutes.partDetail, arguments: part),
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
                                color: sc.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.settings_input_component_rounded, color: sc, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    part.name,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.getVehicleName(part.vehicleId)} • ${part.brand} ${part.model}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(label: part.status, color: sc, compact: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            StatusPill(label: part.category, color: AppColors.maintenance, compact: true),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Purchased ${Formatters.dateFromString(part.purchaseDate)}',
                                style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(ctx)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Formatters.currency(part.totalCost),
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
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_part_fab',
        onPressed: () => Get.toNamed(AppRoutes.addPart),
        backgroundColor: AppColors.maintenance,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Part'),
      ),
    );
  }
}
