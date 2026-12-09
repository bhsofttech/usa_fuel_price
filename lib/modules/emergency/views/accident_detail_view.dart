import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/emergency_assistance_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/emergency_assistance_controller.dart';

class AccidentDetailView extends StatefulWidget {
  const AccidentDetailView({super.key});

  @override
  State<AccidentDetailView> createState() => _AccidentDetailViewState();
}

class _AccidentDetailViewState extends State<AccidentDetailView> {
  final EmergencyAssistanceController _controller = Get.find<EmergencyAssistanceController>();
  AccidentRecordModel? _accident;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is AccidentRecordModel) {
      _accident = arg;
      _controller.loadAccidentExpenses(arg.id);
    }
  }

  Color _accidentStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'Resolved':
      case 'Closed':
      case 'Settled':
        return AppColors.success;
      case 'Under Repair':
      case 'Claim Filed':
        return AppColors.warning;
      case 'Recorded':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  Future<void> _showAddExpenseDialog(AccidentRecordModel accident) async {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    var expDate = AppFormatters.dateToIso(DateTime.now());
    var recordExpense = true;
    String? errMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Accident Expense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Expense Title *',
                    errorText: errMsg != null && titleCtrl.text.trim().isEmpty ? 'Title required' : null,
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
                      initialDate: DateTime.tryParse(expDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2050),
                    );
                    if (picked != null) setS(() => expDate = AppFormatters.dateToIso(picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Expense Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(expDate)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Amount (${AppFormatters.currencySymbol}) *',
                    errorText: errMsg != null && (double.tryParse(amtCtrl.text.trim()) ?? 0) <= 0
                        ? 'Enter amount > 0'
                        : null,
                  ),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add to Expense Tracker', style: TextStyle(fontSize: 13)),
                  value: recordExpense,
                  onChanged: (v) => setS(() => recordExpense = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (titleCtrl.text.trim().isEmpty || amt <= 0) {
                  setS(() => errMsg = 'Required');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final exp = AccidentExpenseModel(
                  id: IdGenerator.generate('aexp'),
                  vehicleId: accident.vehicleId,
                  accidentId: accident.id,
                  title: titleCtrl.text.trim(),
                  expenseDate: expDate,
                  amount: amt,
                  categoryName: 'Repairs - Accident',
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addAccidentExpense(exp, recordAsExpense: recordExpense);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      titleCtrl.dispose();
      amtCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_accident == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Accident Details')),
        body: EmptyStateWidget(
          icon: Icons.warning_amber_outlined,
          title: 'Record Not Found',
          message: 'This accident record could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    return Obx(() {
      final acc = _controller.accidents.firstWhereOrNull((a) => a.id == _accident!.id) ?? _accident!;
      final sc = _accidentStatusColor(context, acc.status);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Accident Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addAccident, arguments: acc);
                _controller.loadAccidentExpenses(acc.id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Accident Record',
                  message: 'Delete this accident record and its linked expenses?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deleteAccident(acc.id)) Get.back();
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
              title: acc.accidentType,
              subtitle: '${_controller.getVehicleName(acc.vehicleId)} • ${Formatters.dateFromString(acc.accidentDate)}',
              primaryValue: acc.status,
              primaryLabel: acc.insuranceProvider,
              icon: Icons.warning_amber_rounded,
              gradientColors: const [AppColors.error, AppColors.warning],
              badges: [
                StatusPill(label: acc.status, color: sc),
              ],
              stats: [
                SummaryStatItem(label: 'Odometer', value: Formatters.distance(acc.odometer)),
                SummaryStatItem(label: 'Location', value: acc.location),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Incident Report',
              icon: Icons.report_problem_outlined,
              iconColor: AppColors.error,
              children: [
                DetailKeyValueRow(
                  label: 'Date',
                  value: '${Formatters.dateFromString(acc.accidentDate)} ${acc.accidentTime ?? ''}'.trim(),
                  showDivider: true,
                ),
                DetailKeyValueRow(label: 'Location', value: acc.location, showDivider: true),
                DetailKeyValueRow(label: 'Odometer', value: Formatters.distance(acc.odometer), showDivider: true),
                DetailKeyValueRow(label: 'Insurance', value: acc.insuranceProvider, showDivider: true),
                if (acc.claimReference != null)
                  DetailKeyValueRow(label: 'Claim Ref', value: acc.claimReference!, showDivider: true),
                if (acc.policeReportReference != null)
                  DetailKeyValueRow(label: 'Police Report', value: acc.policeReportReference!, showDivider: true),
                DetailKeyValueRow(label: 'Description', value: acc.description, showDivider: true),
                DetailKeyValueRow(label: 'Damage', value: acc.damageDescription),
              ],
            ),
            if (acc.photoPaths.isNotEmpty || acc.policeReportPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Photos & Police Report',
                icon: Icons.photo_library_outlined,
                iconColor: AppColors.accent,
                children: [
                  ...acc.photoPaths.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AttachmentPreviewTile(
                            title: acc.photoPaths.length > 1
                                ? 'Accident Photo ${entry.key + 1}'
                                : 'Accident Photo',
                            filePath: entry.value,
                          ),
                        ),
                      ),
                  if (acc.policeReportPath != null)
                    AttachmentPreviewTile(title: 'Police Report', filePath: acc.policeReportPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Accident Expenses',
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.error,
              trailing: TextButton.icon(
                onPressed: () => _showAddExpenseDialog(acc),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Expense'),
              ),
              children: [
                if (_controller.accidentExpenses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No accident expenses recorded.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  )
                else
                  ..._controller.accidentExpenses.map(
                    (e) => Container(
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
                              color: AppColors.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.receipt_outlined, color: AppColors.error, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${e.title} • ${Formatters.currency(e.amount)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  Formatters.dateFromString(e.expenseDate),
                                  style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                            onPressed: () {
                              ConfirmationDialog.show(
                                title: 'Delete Expense',
                                message: 'Remove "${e.title}" (${Formatters.currency(e.amount)})?',
                                confirmText: 'Delete',
                                isDestructive: true,
                                onConfirm: () => _controller.deleteAccidentExpense(e.id, acc.id),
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
}
