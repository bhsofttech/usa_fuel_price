import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/valuation_resale_model.dart';
import '../../../data/repositories/loan_lease_repository.dart';
import '../controllers/valuation_resale_controller.dart';

class ValuationResaleView extends StatefulWidget {
  const ValuationResaleView({super.key});

  @override
  State<ValuationResaleView> createState() => _ValuationResaleViewState();
}

class _ValuationResaleViewState extends State<ValuationResaleView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddValuationDialog(ValuationResaleController controller) async {
    final vehList = controller.activeVehicles.isNotEmpty ? controller.activeVehicles : controller.allVehicles;
    if (vehList.isEmpty) {
      AppFeedback.showWarning('Add a vehicle first to record a valuation.');
      return;
    }
    var vehId = (controller.selectedVehicleFilter.value != 'all' &&
            vehList.any((v) => v.id == controller.selectedVehicleFilter.value))
        ? controller.selectedVehicleFilter.value
        : vehList.first.id;
    final veh = vehList.firstWhereOrNull((v) => v.id == vehId);
    final purchCtrl = TextEditingController(
      text: veh?.purchasePrice != null && veh!.purchasePrice! > 0 ? veh.purchasePrice!.toStringAsFixed(2) : '',
    );
    final estCtrl = TextEditingController();
    final sourceCtrl = TextEditingController(text: AppConstants.usValuationSources.first);
    final notesCtrl = TextEditingController();
    String? estError;
    String? sourceError;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Vehicle Valuation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey('val_veh_$vehId'),
                  initialValue: vehId,
                  decoration: const InputDecoration(labelText: 'Vehicle'),
                  items: vehList.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      final matched = vehList.firstWhereOrNull((x) => x.id == v);
                      setS(() {
                        vehId = v;
                        purchCtrl.text = matched?.purchasePrice != null && matched!.purchasePrice! > 0
                            ? matched.purchasePrice!.toStringAsFixed(2)
                            : '';
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: purchCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Original Purchase Price (${AppFormatters.currencySymbol})',
                    hintText: '0.00',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: estCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Estimated Market Value (${AppFormatters.currencySymbol}) *',
                    errorText: estError,
                  ),
                  onChanged: (_) {
                    if (estError != null) setS(() => estError = null);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sourceCtrl,
                  decoration: InputDecoration(
                    labelText: 'Valuation Source *',
                    hintText: 'e.g. Market Guide Value, Dealer Appraisal, Private Party',
                    errorText: sourceError,
                  ),
                  onChanged: (_) {
                    if (sourceError != null) setS(() => sourceError = null);
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AppConstants.usValuationSources
                      .take(6)
                      .map(
                        (src) => ActionChip(
                          label: Text(src, style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setS(() {
                            sourceCtrl.text = src;
                            sourceError = null;
                          }),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (Opt)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final est = double.tryParse(estCtrl.text.trim());
                if (est == null || est < 0) {
                  setS(() => estError = 'Enter a valid market value');
                  return;
                }
                if (sourceCtrl.text.trim().isEmpty) {
                  setS(() => sourceError = 'Source is required');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final val = VehicleValuationModel(
                  id: IdGenerator.generate('val'),
                  vehicleId: vehId,
                  valuationDate: AppFormatters.dateToIso(DateTime.now()),
                  purchasePrice: double.tryParse(purchCtrl.text.trim()) ?? 0.0,
                  estimatedMarketValue: est,
                  valuationSource: sourceCtrl.text.trim(),
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await controller.saveValuation(val);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      purchCtrl.dispose();
      estCtrl.dispose();
      sourceCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Future<void> _showAddResaleDialog(ValuationResaleController controller) async {
    final vehList = controller.activeVehicles.isNotEmpty ? controller.activeVehicles : controller.allVehicles;
    if (vehList.isEmpty) {
      AppFeedback.showWarning('Add a vehicle first to record resale info.');
      return;
    }
    var vehId = (controller.selectedVehicleFilter.value != 'all' &&
            vehList.any((v) => v.id == controller.selectedVehicleFilter.value))
        ? controller.selectedVehicleFilter.value
        : vehList.first.id;
    var status = AppConstants.resaleStatuses[2]; // Listed For Sale
    final latestVal = controller.valuations.firstWhereOrNull((v) => v.vehicleId == vehId);
    final askCtrl = TextEditingController(
      text: latestVal != null ? latestVal.estimatedMarketValue.toStringAsFixed(0) : '',
    );
    final expCtrl = TextEditingController(
      text: latestVal != null ? latestVal.estimatedMarketValue.toStringAsFixed(0) : '',
    );
    final actCtrl = TextEditingController();
    final sellExpCtrl = TextEditingController();
    final loanBalCtrl = TextEditingController();

    Future<void> prefillLoanAndVal(String targetVehId) async {
      final loans = await LoanLeaseRepository().getLoans(vehicleId: targetVehId, status: 'Active');
      if (loans.isNotEmpty) {
        final l = loans.first;
        final summary = await LoanLeaseRepository().getLoanBalanceSummary(l);
        final estBal = l.manualRemainingBalance ?? (summary['estimatedRemaining'] as double? ?? 0.0);
        if (estBal > 0 && loanBalCtrl.text.trim().isEmpty) {
          loanBalCtrl.text = estBal.toStringAsFixed(2);
        }
      }
      final v = controller.valuations.firstWhereOrNull((x) => x.vehicleId == targetVehId);
      if (v != null) {
        if (askCtrl.text.trim().isEmpty) askCtrl.text = v.estimatedMarketValue.toStringAsFixed(0);
        if (expCtrl.text.trim().isEmpty) expCtrl.text = v.estimatedMarketValue.toStringAsFixed(0);
      }
    }

    prefillLoanAndVal(vehId);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Resale Record'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey('res_veh_$vehId'),
                  initialValue: vehId,
                  decoration: const InputDecoration(labelText: 'Vehicle'),
                  items: vehList.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setS(() {
                        vehId = v;
                        loanBalCtrl.clear();
                      });
                      prefillLoanAndVal(v);
                    }
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Resale Status'),
                  items: AppConstants.resaleStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => status = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(controller: askCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Asking Price (${AppFormatters.currencySymbol})', hintText: '0.00')),
                const SizedBox(height: 8),
                TextField(controller: expCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Expected Selling Price (${AppFormatters.currencySymbol})', hintText: '0.00')),
                const SizedBox(height: 8),
                TextField(controller: actCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Actual Selling Price (if sold)', hintText: '0.00')),
                const SizedBox(height: 8),
                TextField(controller: sellExpCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Selling Expenses (${AppFormatters.currencySymbol})', hintText: '0.00')),
                const SizedBox(height: 8),
                TextField(controller: loanBalCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Outstanding Loan Balance (${AppFormatters.currencySymbol})', hintText: 'Auto-filled from active loan if available')),
                const SizedBox(height: 10),
                const Text(
                  'US Sale Checklist: Clean Title / Lien Release, Bill of Sale, Odometer Disclosure, & DMV Release of Liability.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final now = DateTime.now().toIso8601String();
                final resale = VehicleResaleModel(
                  id: IdGenerator.generate('res'),
                  vehicleId: vehId,
                  resaleStatus: status,
                  askingPrice: double.tryParse(askCtrl.text.trim()),
                  expectedSellingPrice: double.tryParse(expCtrl.text.trim()),
                  actualSellingPrice: double.tryParse(actCtrl.text.trim()),
                  listingDate: AppFormatters.dateToIso(DateTime.now()),
                  sellingExpenses: double.tryParse(sellExpCtrl.text.trim()) ?? 0.0,
                  outstandingLoanBalance: double.tryParse(loanBalCtrl.text.trim()),
                  createdAt: now,
                  updatedAt: now,
                );
                await controller.saveResale(resale, recordExpenses: resale.sellingExpenses > 0);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      askCtrl.dispose();
      expCtrl.dispose();
      actCtrl.dispose();
      sellExpCtrl.dispose();
      loanBalCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ValuationResaleController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Valuation & Resale'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [Tab(text: 'Valuations'), Tab(text: 'Resale'), Tab(text: 'Financials')],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
            child: Obx(() {
              final vehicles = controller.allVehicles;
              final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                  ? controller.selectedVehicleFilter.value
                  : 'all';
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vehicle Scope',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  CompactDropdownPill<String>(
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
                ],
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return TabBarView(
                controller: _tabCtrl,
                children: [
                  // Tab 1: Valuations
                  controller.valuations.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.trending_down_rounded,
                          title: 'No Valuations Recorded',
                          message: 'Record manual market valuations to track depreciation over time.',
                          actionText: 'Add Valuation',
                          onAction: () => _showAddValuationDialog(controller),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                          itemCount: controller.valuations.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (ctx, idx) {
                            final v = controller.valuations[idx];
                            final depPositive = v.depreciationAmount >= 0;
                            final depColor = depPositive ? AppColors.warning : AppColors.success;
                            return CustomCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: depColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        child: Icon(
                                          depPositive ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                                          color: depColor,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          controller.getVehicleName(v.vehicleId),
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      StatusPill(
                                        label: '${v.depreciationPercent.toStringAsFixed(1)}%',
                                        color: depColor,
                                        compact: true,
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () {
                                          ConfirmationDialog.show(
                                            title: 'Delete Valuation',
                                            message: 'Delete this valuation record for ${controller.getVehicleName(v.vehicleId)}?',
                                            confirmText: 'Delete',
                                            isDestructive: true,
                                            onConfirm: () => controller.deleteValuation(v.id),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                                  const SizedBox(height: 10),
                                  DetailKeyValueRow(
                                    label: 'Estimated Market Value',
                                    value: Formatters.currency(v.estimatedMarketValue),
                                    boldValue: true,
                                    showDivider: true,
                                  ),
                                  DetailKeyValueRow(
                                    label: 'Purchase Price',
                                    value: Formatters.currency(v.purchasePrice),
                                    showDivider: true,
                                  ),
                                  DetailKeyValueRow(
                                    label: 'Est. Depreciation',
                                    value: '${Formatters.currency(v.depreciationAmount)} (${v.depreciationPercent.toStringAsFixed(1)}%)',
                                    valueColor: depColor,
                                    showDivider: true,
                                  ),
                                  DetailKeyValueRow(
                                    label: 'Date / Source',
                                    value: '${Formatters.dateFromString(v.valuationDate)} • ${v.valuationSource}',
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                  // Tab 2: Resale
                  controller.resaleRecords.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.sell_outlined,
                          title: 'No Resale Records',
                          message: 'Track asking prices, selling expenses, loan payoff, and net sale proceeds.',
                          actionText: 'Add Resale Record',
                          onAction: () => _showAddResaleDialog(controller),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                          itemCount: controller.resaleRecords.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (ctx, idx) {
                            final r = controller.resaleRecords[idx];
                            final badgeColor = r.resaleStatus == 'Sold' ? AppColors.success : AppColors.accent;
                            return CustomCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: badgeColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        child: Icon(Icons.sell_rounded, color: badgeColor, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          controller.getVehicleName(r.vehicleId),
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      StatusPill(label: r.resaleStatus, color: badgeColor, compact: true),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () {
                                          ConfirmationDialog.show(
                                            title: 'Delete Resale Record',
                                            message: 'Delete this resale record for ${controller.getVehicleName(r.vehicleId)}?',
                                            confirmText: 'Delete',
                                            isDestructive: true,
                                            onConfirm: () => controller.deleteResale(r.id),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                                  const SizedBox(height: 10),
                                  if (r.askingPrice != null)
                                    DetailKeyValueRow(label: 'Asking Price', value: Formatters.currency(r.askingPrice), showDivider: true),
                                  if (r.actualSellingPrice != null)
                                    DetailKeyValueRow(label: 'Actual Selling Price', value: Formatters.currency(r.actualSellingPrice), showDivider: true),
                                  DetailKeyValueRow(label: 'Selling Expenses', value: Formatters.currency(r.sellingExpenses), showDivider: true),
                                  DetailKeyValueRow(
                                    label: 'Est. Net Proceeds',
                                    value: Formatters.currency(r.estimatedNetProceeds),
                                    valueColor: AppColors.success,
                                    boldValue: true,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                  // Tab 3: Ownership Financial Summary
                  controller.ownershipSummary.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'No Vehicles Yet',
                          message: 'Add a vehicle to view its ownership financial summary and operating costs.',
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(6, 8, 6, 28),
                          children: [
                            HeroBannerCard(
                              title: controller.summaryVehicleName.value.isNotEmpty
                                  ? controller.summaryVehicleName.value
                                  : 'Fleet Financials',
                              subtitle: 'Total operating expenses tracked across modules',
                              primaryValue: Formatters.currency(controller.ownershipSummary['operatingExpenses'] as num? ?? 0),
                              primaryLabel: 'Original Purchase: ${Formatters.currency(controller.ownershipSummary['purchasePrice'] as num? ?? 0)}',
                              icon: Icons.account_balance_wallet_rounded,
                              gradientColors: const [AppColors.accent, AppColors.accentIndigo],
                              stats: [
                                if (controller.ownershipSummary['latestEstimatedValue'] != null)
                                  SummaryStatItem(
                                    label: 'Est. Value',
                                    value: Formatters.currency(controller.ownershipSummary['latestEstimatedValue'] as num),
                                  ),
                                if (controller.ownershipSummary['estimatedDepreciation'] != null)
                                  SummaryStatItem(
                                    label: 'Depreciation',
                                    value: Formatters.currency(controller.ownershipSummary['estimatedDepreciation'] as num),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            DetailSectionCard(
                              title: controller.summaryVehicleName.value.isNotEmpty
                                  ? '${controller.summaryVehicleName.value} — Ownership Summary'
                                  : 'Ownership Financial Summary',
                              icon: Icons.analytics_outlined,
                              iconColor: AppColors.accent,
                              children: [
                                DetailKeyValueRow(
                                  label: 'Original Purchase Price',
                                  value: Formatters.currency(controller.ownershipSummary['purchasePrice'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Fuel Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['fuelTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Maintenance Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['maintenanceTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Repair Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['repairTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Insurance Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['insuranceTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Registration Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['registrationTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Inspection Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['inspectionTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Loan Payments (Financing)',
                                  value: Formatters.currency(controller.ownershipSummary['loanPaymentsTotal'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Total Operating Expenses',
                                  value: Formatters.currency(controller.ownershipSummary['operatingExpenses'] as num? ?? 0),
                                  boldValue: true,
                                  valueColor: AppColors.accent,
                                  showDivider: controller.ownershipSummary['latestEstimatedValue'] != null ||
                                      controller.ownershipSummary['estimatedDepreciation'] != null,
                                ),
                                if (controller.ownershipSummary['latestEstimatedValue'] != null)
                                  DetailKeyValueRow(
                                    label: 'Latest Est. Value',
                                    value: Formatters.currency(controller.ownershipSummary['latestEstimatedValue'] as num),
                                    showDivider: controller.ownershipSummary['estimatedDepreciation'] != null,
                                  ),
                                if (controller.ownershipSummary['estimatedDepreciation'] != null)
                                  DetailKeyValueRow(
                                    label: 'Est. Depreciation',
                                    value: Formatters.currency(controller.ownershipSummary['estimatedDepreciation'] as num),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  'Purchase price, financing payments, and operating expenses are kept logically separate to avoid double-counting.',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                                ),
                              ],
                            ),
                          ],
                        ),
                ],
              );
            }),
          ),
        ],
      ),
      floatingActionButton: _tabCtrl.index < 2
          ? FloatingActionButton.extended(
              heroTag: 'add_valuation_resale_fab',
              onPressed: () {
                if (_tabCtrl.index == 0) {
                  _showAddValuationDialog(controller);
                } else {
                  _showAddResaleDialog(controller);
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(_tabCtrl.index == 0 ? 'Add Valuation' : 'Add Resale'),
            )
          : null,
    );
  }
}
