import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/loan_lease_controller.dart';

class LoanLeaseListView extends StatefulWidget {
  const LoanLeaseListView({super.key});

  @override
  State<LoanLeaseListView> createState() => _LoanLeaseListViewState();
}

class _LoanLeaseListViewState extends State<LoanLeaseListView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
        return AppColors.success;
      case 'Paid Off':
      case 'Completed':
      case 'Purchased':
        return AppColors.info;
      case 'Overdue':
      case 'Terminated':
      case 'Cancelled':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoanLeaseController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans & Leases'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Vehicle Loans'),
            Tab(text: 'Vehicle Leases'),
          ],
        ),
      ),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search lender, provider, ref...',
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
            child: TabBarView(
              controller: _tabController,
              children: [
                Obx(() {
                  if (controller.isLoadingLoans.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.loans.isEmpty) {
                    final hasFilters = controller.searchQuery.value.isNotEmpty ||
                        controller.selectedVehicleFilter.value != 'all';
                    return EmptyStateWidget(
                      icon: Icons.account_balance_outlined,
                      title: hasFilters ? 'No Matching Loans' : 'No Vehicle Loans',
                      message: hasFilters
                          ? 'Try clearing your search or vehicle filter.'
                          : 'Track loan principal, monthly payments, interest rates, and remaining balances.',
                      actionText: hasFilters ? 'Clear Filters' : 'Add Loan',
                      onAction: () {
                        if (hasFilters) {
                          _searchCtrl.clear();
                          controller.clearFilters();
                        } else {
                          Get.toNamed(AppRoutes.addLoan);
                        }
                      },
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.loans.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final loan = controller.loans[idx];
                      final sc = _statusColor(ctx, loan.status);
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.loanLeaseDetail, arguments: {'type': 'loan', 'data': loan}),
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
                                  child: Icon(Icons.account_balance_rounded, color: sc, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        loan.lenderName,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${controller.getVehicleName(loan.vehicleId)} • ${loan.loanTerm} ${loan.loanTermUnit} @ ${loan.interestRate}%',
                                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(label: loan.status, color: sc, compact: true),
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
                                    'Principal: ${Formatters.currency(loan.principalAmount)}',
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
                                  '${Formatters.currency(loan.monthlyPayment)}/mo',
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
                Obx(() {
                  if (controller.isLoadingLeases.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.leases.isEmpty) {
                    final hasFilters = controller.searchQuery.value.isNotEmpty ||
                        controller.selectedVehicleFilter.value != 'all';
                    return EmptyStateWidget(
                      icon: Icons.assignment_outlined,
                      title: hasFilters ? 'No Matching Leases' : 'No Vehicle Leases',
                      message: hasFilters
                          ? 'Try clearing your search or vehicle filter.'
                          : 'Track lease terms, monthly payments, mileage limits, and excess mileage alerts.',
                      actionText: hasFilters ? 'Clear Filters' : 'Add Lease',
                      onAction: () {
                        if (hasFilters) {
                          _searchCtrl.clear();
                          controller.clearFilters();
                        } else {
                          Get.toNamed(AppRoutes.addLease);
                        }
                      },
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.leases.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final lease = controller.leases[idx];
                      final sc = _statusColor(ctx, lease.status);
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.loanLeaseDetail, arguments: {'type': 'lease', 'data': lease}),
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
                                  child: Icon(Icons.assignment_rounded, color: sc, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lease.leasingProvider,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${controller.getVehicleName(lease.vehicleId)} • Ends ${Formatters.dateFromString(lease.endDate)}',
                                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(label: lease.status, color: sc, compact: true),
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
                                    'Used: ${lease.mileageUsed.toStringAsFixed(0)} / ${lease.mileageLimit.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: lease.isOverMileageLimit ? AppColors.error : AppColors.adaptiveTextSecondary(ctx),
                                      fontWeight: lease.isOverMileageLimit ? FontWeight.w700 : FontWeight.w500,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${Formatters.currency(lease.monthlyPayment)}/mo',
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
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_loan_lease_fab',
        onPressed: () {
          if (_tabController.index == 0) {
            Get.toNamed(AppRoutes.addLoan);
          } else {
            Get.toNamed(AppRoutes.addLease);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_tabController.index == 0 ? 'Add Loan' : 'Add Lease'),
      ),
    );
  }
}
