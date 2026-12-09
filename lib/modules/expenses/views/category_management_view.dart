import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/expense_category_model.dart';
import '../controllers/category_controller.dart';

class CategoryManagementView extends StatefulWidget {
  const CategoryManagementView({super.key});

  @override
  State<CategoryManagementView> createState() => _CategoryManagementViewState();
}

class _CategoryManagementViewState extends State<CategoryManagementView> {
  late final CategoryController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<CategoryController>()
        ? Get.find<CategoryController>()
        : Get.put(CategoryController());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Categories'),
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
          Obx(
            () => SearchFilterBar(
              controller: _searchController,
              hintText: 'Search categories...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.categories.isEmpty) {
                final hasSearch = controller.searchQuery.value.trim().isNotEmpty;
                return EmptyStateWidget(
                  icon: Icons.category_outlined,
                  title: hasSearch ? 'No Matching Categories' : 'No Categories Found',
                  message: hasSearch
                      ? 'No categories matching "${controller.searchQuery.value}"'
                      : 'Add a new expense category to organize your vehicle expenses.',
                  actionText: hasSearch ? 'Clear Search' : 'Add Category',
                  onAction: hasSearch
                      ? () {
                          _searchController.clear();
                          controller.onSearchChanged('');
                        }
                      : () => _showAddEditCategoryDialog(context, controller),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: controller.categories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final cat = controller.categories[index];
                  final totalSpent = controller.categoryTotals[cat.name] ?? 0.0;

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
                          child: Icon(cat.iconData, size: 22, color: cat.color),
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.adaptiveTextPrimary(context),
                                      ),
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
                              const SizedBox(height: 3),
                              Text(
                                'Total spent: ${AppFormatters.currency(totalSpent)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.adaptiveTextSecondary(context),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert_rounded,
                            size: 20,
                            color: AppColors.adaptiveTextSecondary(context),
                          ),
                          onSelected: (val) {
                            if (val == 'edit') {
                              _showAddEditCategoryDialog(context, controller, existing: cat);
                            } else if (val == 'delete') {
                              ConfirmationDialog.show(
                                title: 'Delete Category',
                                message:
                                    'Are you sure you want to delete category "${cat.name}"? If existing expenses are linked to this category, deletion will be safely blocked.',
                                isDestructive: true,
                                onConfirm: () => controller.deleteCategory(cat),
                              );
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 10),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            if (cat.isCustom)
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                    SizedBox(width: 10),
                                    Text('Delete', style: TextStyle(color: AppColors.error)),
                                  ],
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
    );
  }

  void _showAddEditCategoryDialog(
    BuildContext context,
    CategoryController controller, {
    ExpenseCategoryModel? existing,
  }) {
    showDialog(
      context: context,
      builder: (_) => _AddEditCategoryDialog(
        controller: controller,
        existing: existing,
      ),
    );
  }
}

class _AddEditCategoryDialog extends StatefulWidget {
  final CategoryController controller;
  final ExpenseCategoryModel? existing;

  const _AddEditCategoryDialog({
    required this.controller,
    this.existing,
  });

  @override
  State<_AddEditCategoryDialog> createState() => _AddEditCategoryDialogState();
}

class _AddEditCategoryDialogState extends State<_AddEditCategoryDialog> {
  static const List<int> _presetColors = [
    0xFF2563EB,
    0xFFDC2626,
    0xFF10B981,
    0xFFEA580C,
    0xFF7C3AED,
    0xFF0D9488,
    0xFFF59E0B,
    0xFF4B5563,
    0xFF0284C7,
    0xFFE11D48,
  ];

  static const List<Map<String, dynamic>> _presetIcons = [
    {'name': 'build_outlined', 'icon': Icons.build_outlined},
    {'name': 'handyman_outlined', 'icon': Icons.handyman_outlined},
    {'name': 'verified_user_outlined', 'icon': Icons.verified_user_outlined},
    {'name': 'badge_outlined', 'icon': Icons.badge_outlined},
    {'name': 'receipt_long_outlined', 'icon': Icons.receipt_long_outlined},
    {'name': 'local_parking_outlined', 'icon': Icons.local_parking_outlined},
    {'name': 'toll_outlined', 'icon': Icons.toll_outlined},
    {'name': 'local_car_wash_outlined', 'icon': Icons.local_car_wash_outlined},
    {'name': 'tire_repair_outlined', 'icon': Icons.tire_repair_outlined},
    {'name': 'battery_charging_full_outlined', 'icon': Icons.battery_charging_full_outlined},
    {'name': 'dashboard_customize_outlined', 'icon': Icons.dashboard_customize_outlined},
    {'name': 'category_outlined', 'icon': Icons.category_outlined},
  ];

  late final TextEditingController _nameController;
  late int _selectedColor;
  late String _selectedIcon;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedColor = widget.existing?.colorHex ?? 0xFF2563EB;
    _selectedIcon = widget.existing?.iconName ?? 'category_outlined';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cleanName = _nameController.text.trim();
    if (cleanName.isEmpty) {
      setState(() => _errorText = 'Please enter a category name');
      return;
    }

    setState(() => _isSaving = true);
    final taken = await widget.controller.isNameTaken(cleanName, excludeId: widget.existing?.id);
    if (!mounted) return;
    if (taken) {
      setState(() {
        _isSaving = false;
        _errorText = 'A category with this name already exists';
      });
      return;
    }

    Navigator.pop(context);
    if (widget.existing == null) {
      await widget.controller.addCategory(
        name: cleanName,
        iconName: _selectedIcon,
        colorHex: _selectedColor,
      );
    } else {
      await widget.controller.updateCategory(
        widget.existing!,
        newName: cleanName,
        iconName: _selectedIcon,
        colorHex: _selectedColor,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final secondaryColor = AppColors.adaptiveTextSecondary(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Add Expense Category' : 'Edit Category',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                autofocus: true,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  hintText: 'e.g. Tuning, Car Audio, Track Days',
                  errorText: _errorText,
                ),
              ),
              const SizedBox(height: 16),
              Text('Color', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryColor)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _presetColors.map((hex) {
                  final isSel = _selectedColor == hex;
                  return InkWell(
                    onTap: () => setState(() => _selectedColor = hex),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: isSel ? Border.all(color: Colors.white, width: 2.5) : null,
                        boxShadow: isSel
                            ? [
                                BoxShadow(
                                  color: Color(hex).withValues(alpha: 0.6),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : null,
                      ),
                      child: isSel ? const Icon(Icons.check_rounded, size: 17, color: Colors.white) : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Icon', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryColor)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presetIcons.map((i) {
                  final isSel = _selectedIcon == i['name'];
                  return InkWell(
                    onTap: () => setState(() => _selectedIcon = i['name'] as String),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSel
                            ? Color(_selectedColor).withValues(alpha: 0.16)
                            : AppColors.adaptiveSurfaceVariant(context),
                        borderRadius: BorderRadius.circular(12),
                        border: isSel ? Border.all(color: Color(_selectedColor), width: 1.5) : null,
                      ),
                      child: Icon(
                        i['icon'] as IconData,
                        size: 20,
                        color: isSel ? Color(_selectedColor) : AppColors.adaptiveTextPrimary(context),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: Text(existing == null ? 'Add' : 'Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
