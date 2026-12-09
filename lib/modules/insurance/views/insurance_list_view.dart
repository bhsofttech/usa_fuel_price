import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/insurance_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/insurance_controller.dart';

class InsuranceListView extends StatefulWidget {
  const InsuranceListView({super.key});

  @override
  State<InsuranceListView> createState() => _InsuranceListViewState();
}

class _InsuranceListViewState extends State<InsuranceListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
        return AppColors.success;
      case 'Upcoming':
        return AppColors.info;
      case 'Expired':
        return AppColors.error;
      case 'Cancelled':
      case 'Archived':
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InsuranceController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Insurance'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<String>(
              tooltip: 'Sort Policies',
              onSelected: controller.onSortChanged,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'expiry_asc', child: Text('Expiry Date (Soonest)')),
                PopupMenuItem(value: 'expiry_desc', child: Text('Expiry Date (Latest)')),
                PopupMenuItem(value: 'premium_desc', child: Text('Premium (Highest)')),
                PopupMenuItem(value: 'premium_asc', child: Text('Premium (Lowest)')),
              ],
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                ),
                child: const Icon(Icons.sort_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final stats = controller.statistics;
            return SummaryStatStrip(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              items: [
                SummaryStatItem(
                  label: 'This Month',
                  value: Formatters.currency(stats['monthTotal'] as num? ?? 0),
                ),
                SummaryStatItem(
                  label: 'This Year',
                  value: Formatters.currency(stats['yearTotal'] as num? ?? 0),
                  valueColor: AppColors.insurance,
                ),
                SummaryStatItem(
                  label: 'Lifetime',
                  value: Formatters.currency(stats['lifetimeTotal'] as num? ?? 0),
                ),
              ],
            );
          }),
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchController,
              hintText: 'Search provider, policy #...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              onClear: () {
                _searchController.clear();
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
              final statuses = ['all', ...AppConstants.insuranceStatuses];
              final selected = controller.selectedStatusFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: statuses.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final s = statuses[index];
                  return ModernFilterPill(
                    label: s == 'all' ? 'All Status' : s,
                    selected: selected == s,
                    accentColor: AppColors.insurance,
                    onTap: () => controller.onStatusFilterChanged(s),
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
              if (controller.policies.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedStatusFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.verified_user_outlined,
                  title: hasFilters ? 'No Matching Policies' : 'No Insurance Policies',
                  message: hasFilters
                      ? 'Try clearing your search or filters to view all policies.'
                      : 'Add your vehicle insurance policies to track coverage, premiums, payments, and renewal dates.',
                  actionText: hasFilters ? 'Clear Filters' : 'Add Policy',
                  onAction: () {
                    if (hasFilters) {
                      _searchController.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addInsurance);
                    }
                  },
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadPolicies,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                  itemCount: controller.policies.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (ctx, idx) {
                    final policy = controller.policies[idx];
                    final statusColor = _statusColor(ctx, policy.status);
                    return CustomCard(
                      onTap: () => Get.toNamed(AppRoutes.insuranceDetail, arguments: policy.id),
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
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.verified_user_rounded, color: statusColor, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${policy.providerName} • ${policy.policyName}',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${controller.getVehicleName(policy.vehicleId)} • #${policy.policyNumber}',
                                      style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusPill(label: policy.status, color: statusColor, compact: true),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              StatusPill(
                                label: policy.insuranceType,
                                color: AppColors.insurance,
                                compact: true,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${Formatters.dateFromString(policy.startDate)} – ${Formatters.dateFromString(policy.expiryDate)}',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(ctx)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${Formatters.currency(policy.premiumAmount)} / ${policy.paymentFrequency}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.adaptiveTextPrimary(ctx),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          if (policy.status == 'Active') ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () => _showQuickIdCard(ctx, controller, policy),
                                icon: const Icon(Icons.badge_outlined, size: 15),
                                label: const Text('Show ID Card', style: TextStyle(fontSize: 11.5)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ),
                          ],
                        ],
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
        heroTag: 'add_insurance_fab',
        onPressed: () => Get.toNamed(AppRoutes.addInsurance),
        backgroundColor: AppColors.insurance,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Policy'),
      ),
    );
  }

  void _showQuickIdCard(
    BuildContext context,
    InsuranceController controller,
    InsurancePolicyModel policy,
  ) {
    final hasImg = policy.insuranceCardPath != null && File(policy.insuranceCardPath!).existsSync();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.badge_rounded, color: AppColors.insurance),
            SizedBox(width: 8),
            Expanded(child: Text('Digital Insurance Card')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(policy.providerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              DetailKeyValueRow(label: 'Policy #', value: policy.policyNumber, boldValue: true, showDivider: true),
              DetailKeyValueRow(label: 'Policyholder', value: policy.policyholderName, showDivider: true),
              DetailKeyValueRow(label: 'Vehicle', value: controller.getVehicleName(policy.vehicleId), showDivider: true),
              DetailKeyValueRow(
                label: 'Term',
                value: '${Formatters.dateFromString(policy.startDate)} – ${Formatters.dateFromString(policy.expiryDate)}',
                showDivider: policy.liabilityLimits != null || hasImg,
              ),
              if (policy.liabilityLimits != null && policy.liabilityLimits!.isNotEmpty)
                DetailKeyValueRow(label: 'Liability Limits', value: policy.liabilityLimits!, showDivider: hasImg),
              if (hasImg) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(policy.insuranceCardPath!), fit: BoxFit.contain),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
