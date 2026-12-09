import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/loan_lease_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/loan_lease_controller.dart';

class LoanLeaseDetailView extends StatefulWidget {
  const LoanLeaseDetailView({super.key});

  @override
  State<LoanLeaseDetailView> createState() => _LoanLeaseDetailViewState();
}

class _LoanLeaseDetailViewState extends State<LoanLeaseDetailView> {
  final LoanLeaseController _controller = Get.find<LoanLeaseController>();
  late String _type; // 'loan' or 'lease'
  VehicleLoanModel? _loan;
  VehicleLeaseModel? _lease;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is Map<String, dynamic>) {
      _type = arg['type'] as String? ?? '';
      if (_type == 'loan' && arg['data'] is VehicleLoanModel) {
        _loan = arg['data'] as VehicleLoanModel;
        _controller.loadLoanDetails(_loan!);
      } else if (_type == 'lease' && arg['data'] is VehicleLeaseModel) {
        _lease = arg['data'] as VehicleLeaseModel;
        _controller.loadLeaseDetails(_lease!.id);
      }
    } else {
      _type = '';
    }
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

  Future<void> _showAddLoanPayment(VehicleLoanModel loan) async {
    final amtCtrl = TextEditingController(text: loan.monthlyPayment.toStringAsFixed(2));
    final prinCtrl = TextEditingController();
    final intCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var payDate = AppFormatters.dateToIso(DateTime.now());
    var recordAsExpense = true;
    String? errMsg;
    final pms = await PaymentMethodRepository().getAllPaymentMethods();
    var pmId = pms.isNotEmpty ? pms.first.id : null;
    var pmName = pms.isNotEmpty ? pms.first.name : null;

    if (!mounted) {
      amtCtrl.dispose();
      prinCtrl.dispose();
      intCtrl.dispose();
      notesCtrl.dispose();
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Record Loan Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Total Amount (${AppFormatters.currencySymbol}) *',
                    errorText: errMsg,
                  ),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.tryParse(payDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2060),
                    );
                    if (picked != null) setS(() => payDate = AppFormatters.dateToIso(picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Payment Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(payDate)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: prinCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Principal Portion (Optional)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: intCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Interest Portion (Optional)'),
                ),
                if (pms.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: pmId,
                    decoration: const InputDecoration(labelText: 'Payment Method'),
                    items: pms.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                    onChanged: (v) => setS(() {
                      pmId = v;
                      pmName = pms.firstWhereOrNull((p) => p.id == v)?.name;
                    }),
                  ),
                ],
                const SizedBox(height: 8),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (Optional)')),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add to Expense Tracker', style: TextStyle(fontSize: 13)),
                  value: recordAsExpense,
                  onChanged: (v) => setS(() => recordAsExpense = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) {
                  setS(() => errMsg = 'Enter an amount greater than 0');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final pay = LoanPaymentModel(
                  id: IdGenerator.generate('lpay'),
                  vehicleId: loan.vehicleId,
                  loanId: loan.id,
                  paymentDate: payDate,
                  amount: amt,
                  principalAmount: double.tryParse(prinCtrl.text.trim()),
                  interestAmount: double.tryParse(intCtrl.text.trim()),
                  paymentMethodId: pmId,
                  paymentMethodName: pmName,
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addLoanPayment(pay, loan, recordAsExpense: recordAsExpense);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      amtCtrl.dispose();
      prinCtrl.dispose();
      intCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Future<void> _showAddLeasePayment(VehicleLeaseModel lease) async {
    final amtCtrl = TextEditingController(text: lease.monthlyPayment.toStringAsFixed(2));
    final notesCtrl = TextEditingController();
    var payDate = AppFormatters.dateToIso(DateTime.now());
    var recordAsExpense = true;
    String? errMsg;
    final pms = await PaymentMethodRepository().getAllPaymentMethods();
    var pmId = pms.isNotEmpty ? pms.first.id : null;
    var pmName = pms.isNotEmpty ? pms.first.name : null;

    if (!mounted) {
      amtCtrl.dispose();
      notesCtrl.dispose();
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Record Lease Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Payment Amount (${AppFormatters.currencySymbol}) *',
                    errorText: errMsg,
                  ),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.tryParse(payDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2060),
                    );
                    if (picked != null) setS(() => payDate = AppFormatters.dateToIso(picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Payment Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(payDate)),
                  ),
                ),
                if (pms.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: pmId,
                    decoration: const InputDecoration(labelText: 'Payment Method'),
                    items: pms.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                    onChanged: (v) => setS(() {
                      pmId = v;
                      pmName = pms.firstWhereOrNull((p) => p.id == v)?.name;
                    }),
                  ),
                ],
                const SizedBox(height: 8),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (Optional)')),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add to Expense Tracker', style: TextStyle(fontSize: 13)),
                  value: recordAsExpense,
                  onChanged: (v) => setS(() => recordAsExpense = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) {
                  setS(() => errMsg = 'Enter an amount greater than 0');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final pay = LeasePaymentModel(
                  id: IdGenerator.generate('lspay'),
                  vehicleId: lease.vehicleId,
                  leaseId: lease.id,
                  paymentDate: payDate,
                  amount: amt,
                  paymentMethodId: pmId,
                  paymentMethodName: pmName,
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addLeasePayment(pay, lease.leasingProvider, recordAsExpense: recordAsExpense);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      amtCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Widget _paymentTile({
    required BuildContext context,
    required double amount,
    required String date,
    String? method,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurfaceVariant(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.payments_outlined, color: AppColors.success, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.currency(amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '${Formatters.dateFromString(date)}${method != null && method.isNotEmpty ? ' • $method' : ''}',
                  style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_type == 'loan' && _loan != null) {
      return Obx(() {
        final loan = _controller.loans.firstWhereOrNull((e) => e.id == _loan!.id) ?? _loan!;
        final s = _controller.loanBalanceSummary;
        final sc = _statusColor(context, loan.status);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Loan Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  await Get.toNamed(AppRoutes.addLoan, arguments: loan);
                  final latest = _controller.loans.firstWhereOrNull((e) => e.id == loan.id) ?? loan;
                  _controller.loadLoanDetails(latest);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () {
                  ConfirmationDialog.show(
                    title: 'Delete Loan',
                    message: 'Delete loan with ${loan.lenderName}?',
                    confirmText: 'Delete',
                    isDestructive: true,
                    onConfirm: () async {
                      if (await _controller.deleteLoan(loan.id)) Get.back();
                    },
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              HeroBannerCard(
                title: loan.lenderName,
                subtitle: '${_controller.getVehicleName(loan.vehicleId)} • ${loan.loanTerm} ${loan.loanTermUnit} @ ${loan.interestRate}%',
                primaryValue: '${Formatters.currency(loan.monthlyPayment)}/mo',
                primaryLabel: 'Monthly Payment',
                icon: Icons.account_balance_rounded,
                gradientColors: const [AppColors.accent, AppColors.accentIndigo],
                badges: [
                  StatusPill(label: loan.status, color: sc),
                ],
                stats: [
                  SummaryStatItem(label: 'Principal', value: Formatters.currency(loan.principalAmount)),
                  SummaryStatItem(label: 'Paid', value: Formatters.currency(s['totalPaid'] as num? ?? 0)),
                  SummaryStatItem(
                    label: 'Remaining',
                    value: Formatters.currency(s['estimatedRemaining'] as num? ?? 0),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Loan Terms',
                icon: Icons.description_outlined,
                iconColor: AppColors.accent,
                children: [
                  DetailKeyValueRow(
                    label: 'Principal',
                    value: Formatters.currency(loan.principalAmount),
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Down Payment',
                    value: Formatters.currency(loan.downPayment),
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Financed Amount',
                    value: Formatters.currency(loan.financedAmount),
                    boldValue: true,
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Monthly Payment',
                    value: Formatters.currency(loan.monthlyPayment),
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Term / Rate',
                    value: '${loan.loanTerm} ${loan.loanTermUnit} @ ${loan.interestRate}%',
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Start – End',
                    value: '${Formatters.dateFromString(loan.startDate)} – ${Formatters.dateFromString(loan.endDate)}',
                    showDivider: loan.accountReference != null,
                  ),
                  if (loan.accountReference != null)
                    DetailKeyValueRow(label: 'Account Ref', value: loan.accountReference!),
                ],
              ),
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Balance Overview',
                icon: Icons.account_balance_wallet_outlined,
                iconColor: AppColors.accentIndigo,
                children: [
                  DetailKeyValueRow(
                    label: 'Total Recorded Paid',
                    value: Formatters.currency(s['totalPaid'] as num? ?? 0),
                    valueColor: AppColors.success,
                    boldValue: true,
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Est. Remaining (Calculated)',
                    value: Formatters.currency(s['estimatedRemaining'] as num? ?? 0),
                    boldValue: true,
                    showDivider: s['manualRemaining'] != null,
                  ),
                  if (s['manualRemaining'] != null)
                    DetailKeyValueRow(
                      label: 'Lender Balance (Manual)',
                      value: Formatters.currency(s['manualRemaining'] as num),
                      showDivider: s['latestMarketValue'] != null,
                    ),
                  if (s['latestMarketValue'] != null) ...[
                    DetailKeyValueRow(
                      label: 'Market Value (${s['latestValuationSource'] ?? 'Est.'})',
                      value: Formatters.currency(s['latestMarketValue'] as num),
                      showDivider: true,
                    ),
                    Builder(builder: (_) {
                      final eq = (s['estimatedEquity'] as num).toDouble();
                      return DetailKeyValueRow(
                        label: eq >= 0 ? 'Estimated Vehicle Equity' : 'Negative Equity (Upside-Down)',
                        value: Formatters.currency(eq),
                        valueColor: eq >= 0 ? AppColors.success : AppColors.error,
                        boldValue: true,
                      );
                    }),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Note: Calculated estimates are based on recorded payments and may differ from exact lender payoff.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                  ),
                ],
              ),
              if (loan.documentPath != null) ...[
                const SizedBox(height: 14),
                DetailSectionCard(
                  title: 'Loan Document',
                  icon: Icons.attach_file_rounded,
                  iconColor: AppColors.accent,
                  children: [
                    AttachmentPreviewTile(title: 'Loan Document', filePath: loan.documentPath),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Loan Payments',
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.success,
                trailing: TextButton.icon(
                  onPressed: () => _showAddLoanPayment(loan),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Payment'),
                ),
                children: [
                  if (_controller.loanPayments.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No payments recorded yet.',
                        style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                      ),
                    )
                  else
                    ..._controller.loanPayments.map(
                      (p) => _paymentTile(
                        context: context,
                        amount: p.amount,
                        date: p.paymentDate,
                        method: p.paymentMethodName,
                        onDelete: () {
                          ConfirmationDialog.show(
                            title: 'Delete Payment',
                            message: 'Remove this ${Formatters.currency(p.amount)} loan payment?',
                            confirmText: 'Delete',
                            isDestructive: true,
                            onConfirm: () => _controller.deleteLoanPayment(p.id, loan),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      });
    }

    if (_type != 'lease' || _lease == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loan / Lease Details')),
        body: EmptyStateWidget(
          icon: Icons.account_balance_outlined,
          title: 'Record Not Found',
          message: 'This loan or lease record could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    return Obx(() {
      final lease = _controller.leases.firstWhereOrNull((e) => e.id == _lease!.id) ?? _lease!;
      final sc = _statusColor(context, lease.status);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Lease Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addLease, arguments: lease);
                _controller.loadLeaseDetails(lease.id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Lease',
                  message: 'Delete lease with ${lease.leasingProvider}?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deleteLease(lease.id)) Get.back();
                  },
                );
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            HeroBannerCard(
              title: lease.leasingProvider,
              subtitle: '${_controller.getVehicleName(lease.vehicleId)} • ${lease.leaseTerm} Months',
              primaryValue: '${Formatters.currency(lease.monthlyPayment)}/mo',
              primaryLabel: 'Monthly Payment',
              icon: Icons.assignment_rounded,
              gradientColors: const [AppColors.accentIndigo, AppColors.accent],
              badges: [
                StatusPill(label: lease.status, color: sc),
              ],
              stats: [
                SummaryStatItem(
                  label: 'Used',
                  value: '${lease.mileageUsed.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                ),
                SummaryStatItem(
                  label: 'Remaining',
                  value: '${lease.remainingMileage.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Lease Overview',
              icon: Icons.assignment_outlined,
              iconColor: AppColors.accentIndigo,
              children: [
                DetailKeyValueRow(
                  label: 'Monthly Payment',
                  value: Formatters.currency(lease.monthlyPayment),
                  boldValue: true,
                  showDivider: true,
                ),
                DetailKeyValueRow(label: 'Term', value: '${lease.leaseTerm} Months', showDivider: true),
                DetailKeyValueRow(
                  label: 'Start – End',
                  value: '${Formatters.dateFromString(lease.startDate)} – ${Formatters.dateFromString(lease.endDate)}',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Mileage Limit',
                  value: '${lease.mileageLimit.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Mileage Used',
                  value: '${lease.mileageUsed.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                  valueColor: lease.isOverMileageLimit ? AppColors.error : null,
                  boldValue: lease.isOverMileageLimit,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Remaining Mileage',
                  value: '${lease.remainingMileage.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                  showDivider: lease.residualValue != null || lease.projectedEndMileage != null,
                ),
                if (lease.residualValue != null)
                  DetailKeyValueRow(
                    label: 'Residual / Buyout Value',
                    value: Formatters.currency(lease.residualValue),
                    showDivider: lease.projectedEndMileage != null,
                  ),
                if (lease.projectedEndMileage != null) ...[
                  Builder(builder: (_) {
                    final proj = lease.projectedEndMileage!;
                    final overProj = proj > lease.mileageLimit;
                    final projExcessCost = overProj && lease.excessMileageRate != null
                        ? (proj - lease.mileageLimit) * lease.excessMileageRate!
                        : 0.0;
                    return DetailKeyValueRow(
                      label: 'Projected End-of-Lease Pace',
                      value: overProj && projExcessCost > 0
                          ? '${proj.toStringAsFixed(0)} ${lease.mileageLimitUnit} (Est. ${Formatters.currency(projExcessCost)} overage)'
                          : '${proj.toStringAsFixed(0)} ${lease.mileageLimitUnit}',
                      valueColor: overProj ? AppColors.warning : AppColors.success,
                      boldValue: overProj,
                    );
                  }),
                ],
                if (lease.isOverMileageLimit) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveTintBg(context, AppColors.errorLight, AppColors.error),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Over mileage limit by ${lease.excessMileage.toStringAsFixed(0)} ${lease.mileageLimitUnit} (Est. ${Formatters.currency(lease.estimatedExcessCost)})',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (lease.documentPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Lease Document',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Lease Document', filePath: lease.documentPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Lease Payments',
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.success,
              trailing: TextButton.icon(
                onPressed: () => _showAddLeasePayment(lease),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Payment'),
              ),
              children: [
                if (_controller.leasePayments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No payments recorded yet.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  )
                else
                  ..._controller.leasePayments.map(
                    (p) => _paymentTile(
                      context: context,
                      amount: p.amount,
                      date: p.paymentDate,
                      method: p.paymentMethodName,
                      onDelete: () {
                        ConfirmationDialog.show(
                          title: 'Delete Payment',
                          message: 'Remove this ${Formatters.currency(p.amount)} lease payment?',
                          confirmText: 'Delete',
                          isDestructive: true,
                          onConfirm: () => _controller.deleteLeasePayment(p.id, lease.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
