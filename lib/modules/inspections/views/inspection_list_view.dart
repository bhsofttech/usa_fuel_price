import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/vehicle_inspection_controller.dart';

class InspectionListView extends StatefulWidget {
  const InspectionListView({super.key});

  @override
  State<InspectionListView> createState() => _InspectionListViewState();
}

class _InspectionListViewState extends State<InspectionListView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _resultColor(BuildContext context, String result) {
    switch (result) {
      case 'Passed':
        return AppColors.success;
      case 'Failed':
        return AppColors.error;
      case 'Conditional Pass':
        return AppColors.warning;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VehicleInspectionController());

    return Scaffold(
      appBar: AppBar(title: const Text('Official Inspections')),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search inspection, cert #, provider...',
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
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.inspections.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.verified_outlined,
                  title: hasFilters ? 'No Matching Inspections' : 'No Official Inspections',
                  message: hasFilters
                      ? 'Try clearing your search or vehicle filter.'
                      : 'Record state, safety, and emissions inspections, certificates, and expiry reminders.',
                  actionText: hasFilters ? 'Clear Filters' : 'Add Inspection',
                  onAction: () {
                    if (hasFilters) {
                      _searchCtrl.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addOfficialInspection);
                    }
                  },
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.inspections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, idx) {
                  final insp = controller.inspections[idx];
                  final rc = _resultColor(ctx, insp.result);
                  return CustomCard(
                    onTap: () => Get.toNamed(AppRoutes.officialInspectionDetail, arguments: insp),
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
                                color: rc.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.verified_rounded, color: rc, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    insp.title,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.getVehicleName(insp.vehicleId)} • ${insp.inspectionType} • ${insp.provider}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(label: insp.result, color: rc, compact: true),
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
                                '${Formatters.dateFromString(insp.inspectionDate)} • ${Formatters.distance(insp.odometer)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.adaptiveTextSecondary(ctx),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Formatters.currency(insp.cost),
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
        heroTag: 'add_inspection_fab',
        onPressed: () => Get.toNamed(AppRoutes.addOfficialInspection),
        backgroundColor: AppColors.success,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Inspection'),
      ),
    );
  }
}
