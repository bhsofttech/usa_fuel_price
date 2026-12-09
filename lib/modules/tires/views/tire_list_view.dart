import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/tire_controller.dart';
import '../widgets/tire_set_card.dart';

class TireListView extends StatefulWidget {
  const TireListView({super.key});

  @override
  State<TireListView> createState() => _TireListViewState();
}

class _TireListViewState extends State<TireListView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TireController>()
        ? Get.find<TireController>()
        : Get.put(TireController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tires & Wheels'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tire Sets'),
            Tab(text: 'Rotations'),
            Tab(text: 'Replacements'),
          ],
        ),
      ),
      body: Column(
        children: [
          Obx(
            () => SearchFilterBar(
              controller: _searchController,
              hintText: 'Search tire brand, size...',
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
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTireSetsTab(context, controller),
                _buildRotationsTab(context, controller),
                _buildReplacementsTab(context, controller),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_tires',
        onPressed: () => _showAddOptionsModal(context),
        backgroundColor: AppColors.fuel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tire Action'),
      ),
    );
  }

  Widget _buildTireSetsTab(BuildContext context, TireController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.tireSets.isEmpty) {
        final hasFilter =
            controller.searchQuery.isNotEmpty || controller.selectedVehicleFilter.value != 'all';
        return EmptyStateWidget(
          icon: Icons.tire_repair_rounded,
          title: hasFilter ? 'No Matching Tire Sets' : 'No Tire Sets Found',
          message: hasFilter
              ? 'No tire sets match your current search or vehicle filter.'
              : 'Add your vehicle’s installed tires to track wear and rotation intervals.',
          actionText: hasFilter ? 'Clear Filters' : 'Add Tire Set',
          onAction: () {
            if (hasFilter) {
              _searchController.clear();
              controller.searchQuery.value = '';
              controller.onVehicleFilterChanged('all');
            } else {
              Get.toNamed(AppRoutes.addTireSet);
            }
          },
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
        itemCount: controller.tireSets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, index) {
          final set = controller.tireSets[index];
          final vName = controller.getVehicleName(set.vehicleId);
          final mileage = controller.getTireMileage(set);
          final sinceRot = controller.getDistanceSinceLastRotation(set);

          return TireSetCard(
            tireSet: set,
            vehicleName: vName,
            currentMileage: mileage,
            distanceSinceRotation: sinceRot,
            onTap: () => Get.toNamed(AppRoutes.tireDetail, arguments: set.id),
          );
        },
      );
    });
  }

  Widget _buildRotationsTab(BuildContext context, TireController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final q = controller.searchQuery.value.trim().toLowerCase();
      final list = q.isEmpty
          ? controller.rotations
          : controller.rotations
              .where(
                (r) =>
                    r.rotationType.toLowerCase().contains(q) ||
                    (r.serviceProvider?.toLowerCase().contains(q) ?? false) ||
                    (r.notes?.toLowerCase().contains(q) ?? false),
              )
              .toList();

      if (list.isEmpty) {
        return EmptyStateWidget(
          icon: Icons.sync_rounded,
          title: 'No Rotation Records',
          message: 'Regular tire rotations extend tread life and keep wear even across all 4 tires.',
          actionText: 'Log Tire Rotation',
          onAction: () => Get.toNamed(AppRoutes.addTireRotation),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, index) {
          final rot = list[index];
          final vName = controller.getVehicleName(rot.vehicleId);

          return CustomCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sync_rounded, color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              rot.rotationType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                            ),
                          ),
                          if (rot.rotationCost > 0)
                            Text(
                              Formatters.currency(rot.rotationCost),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.adaptiveTextPrimary(context),
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            )
                          else
                            const StatusPill(label: 'Free', color: AppColors.success, compact: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$vName • ${Formatters.dateString(rot.rotationDate)} at ${Formatters.distance(rot.odometer)}',
                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                      ),
                      if (rot.serviceProvider != null && rot.serviceProvider!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Shop: ${rot.serviceProvider}',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                        ),
                      ],
                      if (rot.notes != null && rot.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          rot.notes!,
                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                  padding: const EdgeInsets.only(left: 6),
                  constraints: const BoxConstraints(),
                  tooltip: 'Delete Rotation',
                  onPressed: () => ConfirmationDialog.show(
                    title: 'Delete Rotation',
                    message: 'Delete this ${rot.rotationType} rotation record?',
                    isDestructive: true,
                    onConfirm: () => controller.deleteRotation(rot.id),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildReplacementsTab(BuildContext context, TireController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final q = controller.searchQuery.value.trim().toLowerCase();
      final list = q.isEmpty
          ? controller.replacements
          : controller.replacements
              .where(
                (r) =>
                    r.brand.toLowerCase().contains(q) ||
                    r.model.toLowerCase().contains(q) ||
                    r.size.toLowerCase().contains(q),
              )
              .toList();

      if (list.isEmpty) {
        return EmptyStateWidget(
          icon: Icons.swap_horiz_rounded,
          title: 'No Replacement Records',
          message: 'Track when sets or individual tires are replaced along with installation costs.',
          actionText: 'Log Tire Replacement',
          onAction: () => Get.toNamed(AppRoutes.addTireReplacement),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, index) {
          final rep = list[index];
          final vName = controller.getVehicleName(rep.vehicleId);

          return CustomCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.swap_horiz_rounded, color: AppColors.warning, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${rep.quantity}x ${rep.brand} ${rep.model}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Formatters.currency(rep.totalCost),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.danger,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Size: ${rep.size} • $vName',
                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Formatters.dateString(rep.replacementDate)} at ${Formatters.distance(rep.odometer)}',
                        style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                      ),
                      if (rep.vendor != null && rep.vendor!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Vendor: ${rep.vendor}',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  void _showAddOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tire & Wheel Actions',
                style: Theme.of(ctx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.fuel.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.tire_repair_rounded, color: AppColors.fuel),
                ),
                title: const Text('Add Tire Set', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Register installed or stored tire sets'),
                onTap: () {
                  Navigator.pop(ctx);
                  Get.toNamed(AppRoutes.addTireSet);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.sync_rounded, color: AppColors.accent),
                ),
                title: const Text('Log Tire Rotation', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Record tire rotation and pattern'),
                onTap: () {
                  Navigator.pop(ctx);
                  Get.toNamed(AppRoutes.addTireRotation);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.swap_horiz_rounded, color: AppColors.warning),
                ),
                title: const Text('Log Tire Replacement', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Replace worn tires with new set'),
                onTap: () {
                  Navigator.pop(ctx);
                  Get.toNamed(AppRoutes.addTireReplacement);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
