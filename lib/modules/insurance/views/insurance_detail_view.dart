import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/insurance_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/insurance_controller.dart';

class InsuranceDetailView extends StatefulWidget {
  const InsuranceDetailView({super.key});

  @override
  State<InsuranceDetailView> createState() => _InsuranceDetailViewState();
}

class _InsuranceDetailViewState extends State<InsuranceDetailView> {
  late final String _policyId;
  final InsuranceController _controller = Get.find<InsuranceController>();

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    _policyId = arg is String ? arg : '';
    if (_policyId.isNotEmpty) {
      _controller.loadPolicyDetail(_policyId);
    } else {
      _controller.selectedPolicy.value = null;
    }
  }

  Future<void> _showAddPaymentDialog(InsurancePolicyModel policy) async {
    final amountCtrl = TextEditingController(text: policy.premiumAmount.toStringAsFixed(2));
    final refCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var payDate = AppFormatters.dateToIso(DateTime.now());
    var freq = policy.paymentFrequency;
    var recordAsExpense = true;
    String? errorMsg;
    final paymentMethods = await PaymentMethodRepository().getAllPaymentMethods();
    var selectedPmId = policy.paymentMethodId ?? (paymentMethods.isNotEmpty ? paymentMethods.first.id : null);
    var selectedPmName = policy.paymentMethodName ?? (paymentMethods.isNotEmpty ? paymentMethods.first.name : null);

    if (!mounted) {
      amountCtrl.dispose();
      refCtrl.dispose();
      notesCtrl.dispose();
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Record Insurance Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Payment Amount (${AppFormatters.currencySymbol}) *',
                    errorText: errorMsg,
                  ),
                  onChanged: (_) {
                    if (errorMsg != null) setS(() => errorMsg = null);
                  },
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.tryParse(payDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2050),
                    );
                    if (picked != null) {
                      setS(() => payDate = AppFormatters.dateToIso(picked));
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Payment Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(payDate)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: freq,
                  decoration: const InputDecoration(labelText: 'Frequency'),
                  items: AppConstants.paymentFrequencies.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => freq = v);
                  },
                ),
                if (paymentMethods.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: paymentMethods.any((pm) => pm.id == selectedPmId)
                        ? selectedPmId
                        : paymentMethods.first.id,
                    decoration: const InputDecoration(labelText: 'Payment Method'),
                    items: paymentMethods.map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name))).toList(),
                    onChanged: (v) {
                      final m = paymentMethods.firstWhereOrNull((pm) => pm.id == v);
                      setS(() {
                        selectedPmId = v;
                        selectedPmName = m?.name;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: refCtrl,
                  decoration: const InputDecoration(labelText: 'Payment Reference (Optional)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                ),
                const SizedBox(height: 8),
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
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amt <= 0) {
                  setS(() => errorMsg = 'Enter a valid amount greater than 0');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final payment = InsurancePaymentModel(
                  id: IdGenerator.generate('inspay'),
                  vehicleId: policy.vehicleId,
                  policyId: policy.id,
                  paymentDate: payDate,
                  amount: amt,
                  paymentFrequency: freq,
                  paymentMethodId: selectedPmId,
                  paymentMethodName: selectedPmName,
                  paymentReference: refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addPayment(
                  payment,
                  policyTitle: '${policy.providerName} (${policy.policyNumber})',
                  recordAsExpense: recordAsExpense,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      amountCtrl.dispose();
      refCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
        return AppColors.success;
      case 'Upcoming':
        return AppColors.info;
      case 'Expired':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_controller.isDetailLoading.value) {
        return Scaffold(
          appBar: AppBar(title: const Text('Policy Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      final policy = _controller.selectedPolicy.value;
      if (policy == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Policy Details')),
          body: EmptyStateWidget(
            icon: Icons.verified_user_outlined,
            title: 'Policy Not Found',
            message: 'This insurance policy could not be loaded or may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          ),
        );
      }
      final statusColor = _statusColor(context, policy.status);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Policy Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.badge_outlined),
              tooltip: 'Digital Insurance Card',
              onPressed: () => _showDigitalIdCard(context, policy),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addInsurance, arguments: policy);
                _controller.loadPolicyDetail(_policyId);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Policy',
                  message: 'Delete "${policy.policyName}" and its payment history?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deletePolicy(policy.id)) Get.back();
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
              title: policy.providerName,
              subtitle: '${policy.policyName} • #${policy.policyNumber}',
              primaryValue: Formatters.currency(policy.premiumAmount),
              primaryLabel: 'Premium (${policy.paymentFrequency})',
              icon: Icons.verified_user_rounded,
              gradientColors: const [AppColors.insurance, AppColors.accent],
              badges: [
                StatusPill(label: policy.status, color: statusColor),
                StatusPill(label: policy.insuranceType, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(label: 'Vehicle', value: _controller.getVehicleName(policy.vehicleId)),
                SummaryStatItem(label: 'Expires', value: Formatters.dateFromString(policy.expiryDate)),
                if (policy.deductibleAmount != null)
                  SummaryStatItem(label: 'Deductible', value: Formatters.currency(policy.deductibleAmount)),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Policy Overview',
              icon: Icons.policy_outlined,
              iconColor: AppColors.insurance,
              children: [
                DetailKeyValueRow(
                  label: 'Vehicle',
                  value: _controller.getVehicleName(policy.vehicleId),
                  showDivider: true,
                ),
                DetailKeyValueRow(label: 'Insurance Type', value: policy.insuranceType, showDivider: true),
                DetailKeyValueRow(label: 'Policyholder', value: policy.policyholderName, showDivider: true),
                DetailKeyValueRow(
                  label: 'Start Date',
                  value: Formatters.dateFromString(policy.startDate),
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Expiry Date',
                  value: Formatters.dateFromString(policy.expiryDate),
                  showDivider: policy.deductibleAmount != null ||
                      policy.paymentMethodName != null ||
                      policy.coverageDetails != null ||
                      policy.notes != null,
                ),
                if (policy.deductibleAmount != null)
                  DetailKeyValueRow(
                    label: 'Collision Deductible',
                    value: Formatters.currency(policy.deductibleAmount),
                    showDivider: policy.comprehensiveDeductible != null ||
                        policy.liabilityLimits != null ||
                        policy.paymentMethodName != null ||
                        policy.coverageDetails != null ||
                        policy.notes != null,
                  ),
                if (policy.comprehensiveDeductible != null)
                  DetailKeyValueRow(
                    label: 'Comprehensive Deductible',
                    value: Formatters.currency(policy.comprehensiveDeductible),
                    showDivider: policy.liabilityLimits != null ||
                        policy.paymentMethodName != null ||
                        policy.coverageDetails != null ||
                        policy.notes != null,
                  ),
                if (policy.liabilityLimits != null && policy.liabilityLimits!.isNotEmpty)
                  DetailKeyValueRow(
                    label: 'Liability Limits',
                    value: policy.liabilityLimits!,
                    showDivider: policy.paymentMethodName != null ||
                        policy.coverageDetails != null ||
                        policy.notes != null,
                  ),
                if (policy.paymentMethodName != null)
                  DetailKeyValueRow(
                    label: 'Payment Method',
                    value: policy.paymentMethodName!,
                    showDivider: policy.coverageDetails != null || policy.notes != null,
                  ),
                if (policy.coverageDetails != null)
                  DetailKeyValueRow(
                    label: 'Coverage',
                    value: policy.coverageDetails!,
                    showDivider: policy.notes != null,
                  ),
                if (policy.notes != null)
                  DetailKeyValueRow(label: 'Notes', value: policy.notes!),
              ],
            ),
            if (policy.agentName != null || policy.providerPhone != null || policy.agentEmail != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Agent & Provider Contact',
                icon: Icons.support_agent_rounded,
                iconColor: AppColors.accent,
                children: [
                  if (policy.agentName != null)
                    DetailKeyValueRow(
                      label: 'Agent',
                      value: '${policy.agentName} ${policy.agentPhone ?? ''}'.trim(),
                      showDivider: policy.providerPhone != null || policy.agentEmail != null,
                    ),
                  if (policy.providerPhone != null)
                    DetailKeyValueRow(
                      label: 'Provider Phone',
                      value: policy.providerPhone!,
                      showDivider: policy.agentEmail != null,
                    ),
                  if (policy.agentEmail != null)
                    DetailKeyValueRow(label: 'Agent Email', value: policy.agentEmail!),
                ],
              ),
            ],
            if (policy.policyDocumentPath != null || policy.insuranceCardPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Attachments',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Policy Document', filePath: policy.policyDocumentPath),
                  if (policy.policyDocumentPath != null && policy.insuranceCardPath != null)
                    const SizedBox(height: 12),
                  AttachmentPreviewTile(title: 'Insurance Card', filePath: policy.insuranceCardPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Payment History',
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.success,
              trailing: TextButton.icon(
                onPressed: () => _showAddPaymentDialog(policy),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Record Payment'),
              ),
              children: [
                if (_controller.payments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'No payments recorded yet.',
                      style: TextStyle(color: AppColors.adaptiveTextSecondary(context), fontSize: 13),
                    ),
                  )
                else
                  ..._controller.payments.map(
                    (pay) => Container(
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
                                  Formatters.currency(pay.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  '${Formatters.dateFromString(pay.paymentDate)} • ${pay.paymentMethodName ?? pay.paymentFrequency}',
                                  style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                            onPressed: () {
                              ConfirmationDialog.show(
                                title: 'Delete Payment',
                                message: 'Remove this ${Formatters.currency(pay.amount)} payment record?',
                                confirmText: 'Delete',
                                isDestructive: true,
                                onConfirm: () => _controller.deletePayment(pay.id, policy.id),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }

  void _showDigitalIdCard(BuildContext context, InsurancePolicyModel policy) {
    final hasCardImage = policy.insuranceCardPath != null &&
        File(policy.insuranceCardPath!).existsSync();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.badge_rounded, color: AppColors.insurance),
            SizedBox(width: 8),
            Expanded(child: Text('Digital Insurance ID Card')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                policy.providerName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              DetailKeyValueRow(label: 'Policy #', value: policy.policyNumber, boldValue: true, showDivider: true),
              DetailKeyValueRow(label: 'Policyholder', value: policy.policyholderName, showDivider: true),
              DetailKeyValueRow(label: 'Vehicle', value: _controller.getVehicleName(policy.vehicleId), showDivider: true),
              DetailKeyValueRow(
                label: 'Effective',
                value: '${Formatters.dateFromString(policy.startDate)} – ${Formatters.dateFromString(policy.expiryDate)}',
                showDivider: policy.liabilityLimits != null || hasCardImage,
              ),
              if (policy.liabilityLimits != null && policy.liabilityLimits!.isNotEmpty)
                DetailKeyValueRow(
                  label: 'Limits',
                  value: policy.liabilityLimits!,
                  showDivider: hasCardImage,
                ),
              if (hasCardImage) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(policy.insuranceCardPath!),
                    fit: BoxFit.contain,
                  ),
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
