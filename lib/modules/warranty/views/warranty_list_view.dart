import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/warranty_controller.dart';

class WarrantyListView extends StatefulWidget {
  const WarrantyListView({super.key});

  @override
  State<WarrantyListView> createState() => _WarrantyListViewState();
}

class _WarrantyListViewState extends State<WarrantyListView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
        return AppColors.success;
      case 'Expiring Soon':
        return AppColors.warning;
      case 'Expired':
      case 'Claimed':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WarrantyController());

    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle Warranties')),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search warranty, provider...',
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
              if (controller.warranties.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.gpp_good_outlined,
                  title: hasFilters ? 'No Matching Warranties' : 'No Warranties Recorded',
                  message: hasFilters
                      ? 'Try clearing your search or vehicle filter.'
                      : 'Track manufacturer, extended, parts, battery, and tire warranties and claims.',
                  actionText: hasFilters ? 'Clear Filters' : 'Add Warranty',
                  onAction: () {
                    if (hasFilters) {
                      _searchCtrl.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addWarranty);
                    }
                  },
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.warranties.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, idx) {
                  final w = controller.warranties[idx];
                  final sc = _statusColor(ctx, w.status);
                  return CustomCard(
                    onTap: () => Get.toNamed(AppRoutes.warrantyDetail, arguments: w),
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
                              child: Icon(Icons.gpp_good_rounded, color: sc, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    w.warrantyName,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.getVehicleName(w.vehicleId)} • ${w.provider}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(label: w.status, color: sc, compact: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            StatusPill(label: w.warrantyType, color: AppColors.accent, compact: true),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Expires ${Formatters.dateFromString(w.expiryDate)}${w.mileageLimit != null ? ' or ${w.mileageLimit!.toStringAsFixed(0)} ${w.mileageLimitUnit ?? ''}' : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.adaptiveTextPrimary(ctx),
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
        heroTag: 'add_warranty_fab',
        onPressed: () => Get.toNamed(AppRoutes.addWarranty),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Warranty'),
      ),
    );
  }
}
