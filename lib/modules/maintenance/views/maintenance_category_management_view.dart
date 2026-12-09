import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_category_model.dart';
import '../controllers/maintenance_controller.dart';

class MaintenanceCategoryManagementView extends StatefulWidget {
  const MaintenanceCategoryManagementView({super.key});

  @override
  State<MaintenanceCategoryManagementView> createState() =>
      _MaintenanceCategoryManagementViewState();
}

class _MaintenanceCategoryManagementViewState extends State<MaintenanceCategoryManagementView> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaintenanceController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Categories'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.add_rounded, size: 22),
              tooltip: 'Add Custom Category',
              onPressed: () => _showAddEditCategoryDialog(context, controller),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchFilterBar(
            controller: _searchController,
            hintText: 'Search service categories...',
            searchQuery: _search,
            onChanged: (val) => setState(() => _search = val.trim().toLowerCase()),
            onClear: () => setState(() => _search = ''),
          ),
          Expanded(
            child: Obx(() {
              final filtered = controller.categories.where((cat) {
                if (_search.isEmpty) return true;
                return cat.name.toLowerCase().contains(_search) ||
                    (cat.description?.toLowerCase().contains(_search) ?? false);
              }).toList();

              if (filtered.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.category_outlined,
                  title: 'No Categories Found',
                  message: _search.isNotEmpty
                      ? 'No service categories matching "$_search"'
                      : 'Add a new service category for maintenance records.',
                  actionText: 'Add Category',
                  onAction: () => _showAddEditCategoryDialog(context, controller),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final cat = filtered[index];

                  return CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: cat.color.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(cat.icon, color: cat.color, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      cat.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.adaptiveTextPrimary(context),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (cat.isCustom) ...[
                                    const SizedBox(width: 8),
                                    StatusPill(
                                      label: 'CUSTOM',
                                      color: AppColors.adaptiveAccent(context),
                                      compact: true,
                                    ),
                                  ],
                                ],
                              ),
                              if (cat.description != null && cat.description!.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  cat.description!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.adaptiveTextSecondary(context),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (cat.isCustom) ...[
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 19),
                            color: AppColors.adaptiveTextSecondary(context),
                            tooltip: 'Edit',
                            onPressed: () =>
                                _showAddEditCategoryDialog(context, controller, category: cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 19),
                            color: AppColors.danger,
                            tooltip: 'Delete',
                            onPressed: () => _confirmDeleteCategory(context, controller, cat),
                          ),
                        ] else
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(
                              Icons.lock_outline_rounded,
                              size: 16,
                              color: AppColors.adaptiveTextMuted(context),
                            ),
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
    );
  }

  void _showAddEditCategoryDialog(
    BuildContext context,
    MaintenanceController controller, {
    MaintenanceCategoryModel? category,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category?.name ?? '');
    final descController = TextEditingController(text: category?.description ?? '');
    String selectedIcon = category?.iconName ?? 'build_rounded';
    String selectedColor = category?.colorHex != null
        ? '#${category!.colorHex.toRadixString(16).padLeft(6, '0')}'
        : '#2563EB';

    final availableIcons = [
      'build_rounded',
      'handyman_rounded',
      'car_repair_rounded',
      'oil_barrel_rounded',
      'tire_repair_rounded',
      'electrical_services_rounded',
      'speed_rounded',
      'settings_rounded',
      'filter_alt_rounded',
      'ac_unit_rounded',
      'minor_crash_rounded',
      'local_gas_station_rounded',
      'battery_charging_full_rounded',
      'shield_rounded',
      'tune_rounded',
    ];

    final availableColors = [
      '#2563EB',
      '#10B981',
      '#F59E0B',
      '#EF4444',
      '#8B5CF6',
      '#EC4899',
      '#06B6D4',
      '#84CC16',
      '#6366F1',
      '#64748B',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 4,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category == null ? 'Add Service Category' : 'Edit Service Category',
                        style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category Name *',
                          hintText: 'e.g., Timing Belt, Differential Fluid',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Category name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'Description (Optional)',
                          hintText: 'Brief note about this service',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Icon',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveTextSecondary(ctx),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 52,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableIcons.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (c, idx) {
                            final icon = availableIcons[idx];
                            final isSel = selectedIcon == icon;
                            return InkWell(
                              onTap: () => setModalState(() => selectedIcon = icon),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? AppColors.adaptiveAccent(ctx).withValues(alpha: 0.16)
                                      : AppColors.adaptiveSurfaceVariant(ctx),
                                  border: Border.all(
                                    color: isSel
                                        ? AppColors.adaptiveAccent(ctx)
                                        : AppColors.adaptiveBorder(ctx),
                                    width: isSel ? 1.8 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  MaintenanceCategoryModel(
                                    id: '',
                                    name: '',
                                    iconName: icon,
                                    colorHex: 0xFF2563EB,
                                    isCustom: false,
                                    createdAt: '',
                                  ).icon,
                                  size: 20,
                                  color: isSel
                                      ? AppColors.adaptiveAccent(ctx)
                                      : AppColors.adaptiveTextSecondary(ctx),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Color',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveTextSecondary(ctx),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableColors.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (c, idx) {
                            final hex = availableColors[idx];
                            final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
                            final isSel = selectedColor == hex;
                            return InkWell(
                              onTap: () => setModalState(() => selectedColor = hex),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? Colors.white : Colors.transparent,
                                    width: 2.5,
                                  ),
                                  boxShadow: isSel
                                      ? [
                                          BoxShadow(
                                            color: color.withValues(alpha: 0.55),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          )
                                        ]
                                      : null,
                                ),
                                child: isSel ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final success = await controller.saveCategory(
                              id: category?.id,
                              name: nameController.text,
                              description: descController.text,
                              iconName: selectedIcon,
                              colorHex: selectedColor,
                            );
                            if (success && ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                          },
                          child: Text(category == null ? 'Add Category' : 'Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(
    BuildContext context,
    MaintenanceController controller,
    MaintenanceCategoryModel category,
  ) {
    ConfirmationDialog.show(
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () => controller.deleteCategory(category.id),
    );
  }
}
