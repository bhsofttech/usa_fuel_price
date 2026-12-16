import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';
import 'package:usa_gas_price/modules/expenses/views/add_edit_expense_view.dart';
import 'package:usa_gas_price/routes/app_routes.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/expense_controller.dart';
import '../widgets/expense_card.dart';

class ExpenseListView extends StatefulWidget {
  const ExpenseListView({super.key});

  @override
  State<ExpenseListView> createState() => _ExpenseListViewState();
}

class _ExpenseListViewState extends State<ExpenseListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExpenseController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.category_outlined, size: 20),
              tooltip: 'Manage Categories',
              onPressed: () => Get.toNamed(AppRoutes.categoryManagement),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.date_range_outlined, size: 20),
              tooltip: 'Filter Date Range',
              onPressed: () => _pickDateRange(context, controller),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.sort_rounded, size: 20),
              tooltip: 'Sort Expenses',
              onPressed: () => _showSortBottomSheet(context, controller),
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
              hintText: 'Search title, category, vendor...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              trailingFilter: CompactDropdownPill<String>(
                value: controller.selectedVehicleFilter.value,
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('All Vehicles'),
                  ),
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
          SizedBox(
            height: 44,
            child: Obx(() {
              final selected = controller.selectedCategoryFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                children: [
                  ModernFilterPill(
                    label: 'All Categories',
                    selected: selected == 'all',
                    onTap: () => controller.onCategoryFilterChanged('all'),
                  ),
                  ...controller.categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ModernFilterPill(
                        label: cat.name,
                        selected: selected == cat.id,
                        onTap: () => controller.onCategoryFilterChanged(cat.id),
                      ),
                    );
                  }),
                ],
              );
            }),
          ),
          Obx(() {
            if (controller.selectedDateRange.value == null)
              return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                children: [
                  InputChip(
                    label: Text(
                      '${AppFormatters.date(controller.selectedDateRange.value!.start)} - ${AppFormatters.date(controller.selectedDateRange.value!.end)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onDeleted: () => controller.onDateRangeChanged(null),
                    deleteIconColor: AppColors.adaptiveTextSecondary(context),
                  ),
                ],
              ),
            );
          }),
          Obx(() {
            final stats = controller.expenseStatistics;
            final total = (stats['totalAmount'] as num?)?.toDouble() ?? 0.0;
            final count = (stats['totalRecords'] as num?)?.toInt() ?? 0;
            final avg = (stats['avgAmount'] as num?)?.toDouble() ?? 0.0;

            return SummaryStatStrip(
              items: [
                SummaryStatItem(
                  label: 'Total Expense',
                  value: AppFormatters.currency(total),
                  valueColor: AppColors.adaptiveAccent(context),
                ),
                SummaryStatItem(label: 'Records', value: '$count items'),
                SummaryStatItem(
                  label: 'Average Cost',
                  value: AppFormatters.currency(avg),
                ),
              ],
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.expenses.isEmpty) {
                final hasFilter = controller.hasActiveFilters;
                return EmptyStateWidget(
                  icon: Icons.receipt_long_outlined,
                  title: hasFilter
                      ? 'No Matching Expenses'
                      : 'No Expenses Recorded',
                  message: hasFilter
                      ? 'No expenses match your active search or filters.'
                      : 'Record repairs, maintenance, insurance, detailing and other vehicle costs.',
                  actionText: hasFilter ? 'Clear Filters' : 'Add Expense',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addExpense);
                    }
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadExpenses();
                  await controller.loadStatistics();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                  itemCount: controller.expenses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (ctx, index) {
                    final exp = controller.expenses[index];
                    final vName = controller.getVehicleName(exp.vehicleId);

                    return ExpenseCard(
                      expense: exp,
                      vehicleName: vName,
                      onTap: () => Get.toNamed(
                        AppRoutes.expenseDetail,
                        arguments: exp.id,
                      ),
                      onEdit: () =>
                          Get.toNamed(AppRoutes.editExpense, arguments: exp),
                      onDelete: () => ConfirmationDialog.show(
                        title: 'Delete Expense',
                        message:
                            'Delete "${exp.title}" (${AppFormatters.currency(exp.amount)})?',
                        isDestructive: true,
                        onConfirm: () => controller.deleteExpense(exp.id),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_expenses',
        onPressed: () => Get.find<GoogleAdsController>().navigateWithAd(
          nextPage: AddEditExpenseView(
            initialVehicleId: Get.arguments is Map
                ? (Get.arguments as Map)['vehicleId'] as String?
                : null,
          ),
        ),

        //  Get.toNamed(AppRoutes.addExpense),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense'),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    ExpenseController controller,
  ) async {
    final now = DateTime.now();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Text(
                  'Filter by US Tax Year or Range',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.calendar_today_rounded, size: 20),
                title: Text('Tax Year ${now.year} (Jan 1 – Today)'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.onDateRangeChanged(
                    DateTimeRange(start: DateTime(now.year, 1, 1), end: now),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.event_note_rounded, size: 20),
                title: Text('Tax Year ${now.year - 1} (Jan 1 – Dec 31)'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.onDateRangeChanged(
                    DateTimeRange(
                      start: DateTime(now.year - 1, 1, 1),
                      end: DateTime(now.year - 1, 12, 31),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.date_range_rounded, size: 20),
                title: const Text('Custom Date Range...'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDateRange: controller.selectedDateRange.value,
                  );
                  if (range != null) {
                    controller.onDateRangeChanged(range);
                  }
                },
              ),
              if (controller.selectedDateRange.value != null)
                ListTile(
                  leading: const Icon(
                    Icons.clear_rounded,
                    size: 20,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Clear Date Filter',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    controller.onDateRangeChanged(null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortBottomSheet(
    BuildContext context,
    ExpenseController controller,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Text(
                  'Sort Expenses',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(ctx),
                  ),
                ),
              ),
              const Divider(),
              _buildSortOption(
                ctx,
                controller,
                'date_desc',
                'Date (Newest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'date_asc',
                'Date (Oldest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'amount_desc',
                'Amount (Highest first)',
              ),
              _buildSortOption(
                ctx,
                controller,
                'amount_asc',
                'Amount (Lowest first)',
              ),
              _buildSortOption(ctx, controller, 'title_asc', 'Title (A to Z)'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext ctx,
    ExpenseController controller,
    String key,
    String label,
  ) {
    return Obx(() {
      final isSel = controller.sortBy.value == key;
      final accentColor = AppColors.adaptiveAccent(ctx);
      return ListTile(
        title: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
            color: isSel ? accentColor : AppColors.adaptiveTextPrimary(ctx),
          ),
        ),
        trailing: isSel
            ? Icon(Icons.check_circle_rounded, color: accentColor, size: 20)
            : null,
        onTap: () {
          controller.onSortChanged(key);
          Navigator.pop(ctx);
        },
      );
    });
  }
}
