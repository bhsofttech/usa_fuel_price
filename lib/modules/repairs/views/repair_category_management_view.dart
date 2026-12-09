import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/repair_category_model.dart';
import '../controllers/repair_controller.dart';

class RepairCategoryManagementView extends StatefulWidget {
  const RepairCategoryManagementView({super.key});

  @override
  State<RepairCategoryManagementView> createState() =>
      _RepairCategoryManagementViewState();
}

class _RepairCategoryManagementViewState extends State<RepairCategoryManagementView> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RepairController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair Categories'),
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
            hintText: 'Search repair categories...',
            searchQuery: _search,
            onChanged: (val) => setState(() => _search = val.trim().toLowerCase()),
            onClear: () => setState(() => _search = ''),
          ),
          Expanded(
            child: Obx(() {
              final filtered = controller.categories.where((cat) {
                if (_search.isEmpty) return true;
                return cat.name.toLowerCase().contains(_search);
              }).toList();

              if (filtered.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.category_outlined,
                  title: 'No Categories Found',
                  message: _search.isNotEmpty
                      ? 'No repair categories matching "$_search"'
                      : 'Add a new repair category to organize component fixes.',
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
                          child: Row(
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
    RepairController controller, {
    RepairCategoryModel? category,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category?.name ?? '');
    String selectedIcon = category?.iconName ?? 'handyman_rounded';
    int selectedColor = category?.colorHex ?? 4292608550;

    final availableIcons = [
      'handyman_rounded',
      'car_repair_rounded',
      'build_rounded',
      'minor_crash_rounded',
      'electrical_services_rounded',
      'tire_repair_rounded',
      'ac_unit_rounded',
      'oil_barrel_rounded',
      'shield_rounded',
      'battery_alert_rounded',
    ];

    final availableColors = [
      4292608550,
      4280656875,
      4280391411,
      4293926707,
      4287321334,
      4278631124,
      4284769395,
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
                        category == null ? 'Add Repair Category' : 'Edit Category',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category Name *',
                          hintText: 'e.g. Turbocharger, Sunroof Motor',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Category name is required';
                          return null;
                        },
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
                        height: 50,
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
                                  RepairCategoryModel(
                                    id: '',
                                    name: '',
                                    iconName: icon,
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
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableColors.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (c, idx) {
                            final colInt = availableColors[idx];
                            final color = Color(colInt);
                            final isSel = selectedColor == colInt;
                            return InkWell(
                              onTap: () => setModalState(() => selectedColor = colInt),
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
                              iconName: selectedIcon,
                              colorHex: selectedColor,
                            );
                            if (success && ctx.mounted) Navigator.pop(ctx);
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
    RepairController controller,
    RepairCategoryModel category,
  ) {
    ConfirmationDialog.show(
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () => controller.deleteCategory(category.id),
    );
  }
}
