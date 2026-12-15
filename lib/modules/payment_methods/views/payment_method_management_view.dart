import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/payment_method_model.dart';
import '../controllers/payment_method_controller.dart';

class PaymentMethodManagementView extends StatefulWidget {
  const PaymentMethodManagementView({super.key});

  @override
  State<PaymentMethodManagementView> createState() => _PaymentMethodManagementViewState();
}

class _PaymentMethodManagementViewState extends State<PaymentMethodManagementView>
    with SingleTickerProviderStateMixin {
  late final PaymentMethodController _controller;
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<PaymentMethodController>()
        ? Get.find<PaymentMethodController>()
        : Get.put(PaymentMethodController());
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.add_rounded, size: 22),
              tooltip: 'Add Payment Method',
              onPressed: () => _showAddEditDialog(context, controller),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorWeight: 2.5,
          tabs: const [
            Tab(text: 'Payment Methods'),
            Tab(text: 'Expense Tracking'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Payment Methods List
          Column(
            children: [
              Obx(
                () => SearchFilterBar(
                  controller: _searchController,
                  hintText: 'Search payment methods...',
                  searchQuery: controller.searchQuery.value,
                  onChanged: controller.onSearchChanged,
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.paymentMethods.isEmpty) {
                    final hasSearch = controller.searchQuery.value.trim().isNotEmpty;
                    return EmptyStateWidget(
                      icon: Icons.credit_card_off_outlined,
                      title: hasSearch ? 'No Matching Methods' : 'No Payment Methods',
                      message: hasSearch
                          ? 'No payment methods matching "${controller.searchQuery.value}"'
                          : 'Add your preferred payment methods to track expenses accurately.',
                      actionText: hasSearch ? 'Clear Search' : 'Add Payment Method',
                      onAction: hasSearch
                          ? () {
                              _searchController.clear();
                              controller.onSearchChanged('');
                            }
                          : () => _showAddEditDialog(context, controller),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 32),
                    itemCount: controller.paymentMethods.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, index) {
                      final item = controller.paymentMethods[index];
                      final accentColor = AppColors.adaptiveAccent(context);
                      return CustomCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: item.isDefault
                                    ? AppColors.adaptiveTintBg(
                                        context,
                                        AppColors.infoLight,
                                        AppColors.accent,
                                      )
                                    : AppColors.adaptiveSurfaceVariant(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.iconData,
                                size: 22,
                                color: item.isDefault
                                    ? accentColor
                                    : AppColors.adaptiveTextPrimary(context),
                              ),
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
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.adaptiveTextPrimary(context),
                                          ),
                                        ),
                                      ),
                                      if (item.isDefault) ...[
                                        const SizedBox(width: 8),
                                        const StatusPill(
                                          label: 'DEFAULT',
                                          color: AppColors.success,
                                          compact: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.isCustom ? 'Custom Method' : 'Standard Method',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.adaptiveTextMuted(context),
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
                              onSelected: (value) async {
                                if (value == 'default') {
                                  await controller.setDefault(item.id);
                                } else if (value == 'edit') {
                                  _showAddEditDialog(context, controller, existing: item);
                                } else if (value == 'delete') {
                                  ConfirmationDialog.show(
                                    title: 'Delete Payment Method',
                                    message:
                                        'Are you sure you want to delete "${item.name}"? If any records use this method, deletion will be blocked.',
                                    isDestructive: true,
                                    onConfirm: () => controller.deletePaymentMethod(item),
                                  );
                                }
                              },
                              itemBuilder: (ctx) => [
                                if (!item.isDefault)
                                  const PopupMenuItem(
                                    value: 'default',
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle_outline_rounded, size: 18),
                                        SizedBox(width: 10),
                                        Text('Set as Default'),
                                      ],
                                    ),
                                  ),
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
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          size: 18, color: AppColors.error),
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

          // Tab 2: Expense Tracking by Payment Method
          Obx(() {
            if (controller.usageStats.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.bar_chart_outlined,
                title: 'No Usage Data',
                message: 'Expenses and fuel records linked to payment methods will appear here.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
              itemCount: controller.usageStats.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, index) {
                final stat = controller.usageStats[index];
                final accentColor = AppColors.adaptiveAccent(context);
                return CustomCard(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(stat.paymentMethod.iconData, size: 20, color: accentColor),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              stat.paymentMethod.name,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.adaptiveTextPrimary(context),
                              ),
                            ),
                          ),
                          Text(
                            AppFormatters.currency(stat.totalSpent),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.adaptiveTextPrimary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatItem(
                            context,
                            'Fuel Expense',
                            AppFormatters.currency(stat.fuelTotal),
                            '${stat.fuelCount} records',
                          ),
                          _buildStatItem(
                            context,
                            'General Expense',
                            AppFormatters.currency(stat.expenseTotal),
                            '${stat.expenseCount} records',
                          ),
                          _buildStatItem(
                            context,
                            'Transactions',
                            '${stat.totalTransactions}',
                            'Total count',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.adaptiveTextMuted(context),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.adaptiveTextPrimary(context),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: TextStyle(fontSize: 10.5, color: AppColors.adaptiveTextSecondary(context)),
        ),
      ],
    );
  }

  void _showAddEditDialog(
    BuildContext context,
    PaymentMethodController controller, {
    PaymentMethodModel? existing,
  }) {
    showDialog(
      context: context,
      builder: (_) => _AddEditPaymentMethodDialog(
        controller: controller,
        existing: existing,
      ),
    );
  }
}

class _AddEditPaymentMethodDialog extends StatefulWidget {
  final PaymentMethodController controller;
  final PaymentMethodModel? existing;

  const _AddEditPaymentMethodDialog({
    required this.controller,
    this.existing,
  });

  @override
  State<_AddEditPaymentMethodDialog> createState() => _AddEditPaymentMethodDialogState();
}

class _AddEditPaymentMethodDialogState extends State<_AddEditPaymentMethodDialog> {
  static const List<Map<String, dynamic>> _availableIcons = [
    {'name': 'credit_card_outlined', 'icon': Icons.credit_card_outlined, 'label': 'Card'},
    {'name': 'payments_outlined', 'icon': Icons.payments_outlined, 'label': 'Cash'},
    {'name': 'account_balance_outlined', 'icon': Icons.account_balance_outlined, 'label': 'Bank'},
    {'name': 'account_balance_wallet_outlined', 'icon': Icons.account_balance_wallet_outlined, 'label': 'Wallet'},
    {'name': 'payment_outlined', 'icon': Icons.payment_outlined, 'label': 'Other'},
  ];

  late final TextEditingController _nameController;
  late String _selectedIcon;
  late bool _isDefault;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIcon = widget.existing?.iconName ?? 'credit_card_outlined';
    _isDefault = widget.existing?.isDefault ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cleanName = _nameController.text.trim();
    if (cleanName.isEmpty) {
      setState(() => _errorText = 'Please enter a payment method name');
      return;
    }

    setState(() => _isSaving = true);
    final taken = await widget.controller.isNameTaken(cleanName, excludeId: widget.existing?.id);
    if (!mounted) return;
    if (taken) {
      setState(() {
        _isSaving = false;
        _errorText = 'A payment method with this name already exists';
      });
      return;
    }

    Navigator.pop(context);
    if (widget.existing == null) {
      await widget.controller.addPaymentMethod(
        name: cleanName,
        iconName: _selectedIcon,
        isDefault: _isDefault,
      );
    } else {
      await widget.controller.updatePaymentMethod(
        widget.existing!,
        newName: cleanName,
        iconName: _selectedIcon,
        isDefault: _isDefault,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final activeBg = AppColors.adaptiveAccent(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              existing == null ? 'Add Payment Method' : 'Edit Payment Method',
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
                labelText: 'Method Name',
                hintText: 'e.g. Digital Wallet, Bank Card, Fuel Card',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Choose Icon',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.adaptiveTextSecondary(context),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: _availableIcons.map((i) {
                final isSel = _selectedIcon == i['name'];
                return InkWell(
                  onTap: () => setState(() => _selectedIcon = i['name'] as String),
                  borderRadius: BorderRadius.circular(12),
                  child: Tooltip(
                    message: i['label'] as String,
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: isSel ? activeBg : AppColors.adaptiveSurfaceVariant(context),
                        borderRadius: BorderRadius.circular(12),
                        border: isSel ? Border.all(color: activeBg, width: 1.5) : null,
                      ),
                      child: Icon(
                        i['icon'] as IconData,
                        size: 22,
                        color: isSel ? Colors.white : AppColors.adaptiveTextPrimary(context),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Set as Default Method',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              value: _isDefault,
              onChanged: (val) => setState(() => _isDefault = val),
            ),
            const SizedBox(height: 20),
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
    );
  }
}
