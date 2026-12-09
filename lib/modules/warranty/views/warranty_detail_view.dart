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
import '../../../data/models/warranty_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/warranty_controller.dart';

class WarrantyDetailView extends StatefulWidget {
  const WarrantyDetailView({super.key});

  @override
  State<WarrantyDetailView> createState() => _WarrantyDetailViewState();
}

class _WarrantyDetailViewState extends State<WarrantyDetailView> {
  final WarrantyController _controller = Get.find<WarrantyController>();
  VehicleWarrantyModel? _warranty;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is VehicleWarrantyModel) {
      _warranty = arg;
      _controller.loadClaims(arg.id);
    }
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
        return AppColors.success;
      case 'Expiring Soon':
        return AppColors.warning;
      case 'Expired':
      case 'Claimed':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  Future<void> _showAddClaimDialog(VehicleWarrantyModel warranty) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    var claimDate = AppFormatters.dateToIso(DateTime.now());
    var status = 'Submitted';
    String? errMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Warranty Claim'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Claim Title *',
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
                      initialDate: DateTime.tryParse(claimDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2050),
                    );
                    if (picked != null) setS(() => claimDate = AppFormatters.dateToIso(picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Claim Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(claimDate)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Description *',
                    errorText: errMsg != null && descCtrl.text.trim().isEmpty ? 'Description required' : null,
                  ),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Claim Amount (${AppFormatters.currencySymbol}, Optional)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: AppConstants.warrantyClaimStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => status = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
                  setS(() => errMsg = 'Required');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final claim = WarrantyClaimModel(
                  id: IdGenerator.generate('wclm'),
                  vehicleId: warranty.vehicleId,
                  warrantyId: warranty.id,
                  claimTitle: titleCtrl.text.trim(),
                  claimDate: claimDate,
                  description: descCtrl.text.trim(),
                  provider: warranty.provider,
                  status: status,
                  claimAmount: double.tryParse(amtCtrl.text.trim()),
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.saveClaim(claim, isEdit: false);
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
      descCtrl.dispose();
      amtCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_warranty == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Warranty Details')),
        body: EmptyStateWidget(
          icon: Icons.gpp_good_outlined,
          title: 'Warranty Not Found',
          message: 'This warranty record could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    return Obx(() {
      final w = _controller.warranties.firstWhereOrNull((e) => e.id == _warranty!.id) ?? _warranty!;
      final sc = _statusColor(context, w.status);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Warranty Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addWarranty, arguments: w);
                _controller.loadClaims(w.id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Warranty',
                  message: 'Delete "${w.warrantyName}"?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deleteWarranty(w.id)) Get.back();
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
              title: w.warrantyName,
              subtitle: '${_controller.getVehicleName(w.vehicleId)} • ${w.provider}',
              primaryValue: w.duration,
              primaryLabel: 'Coverage Period (${w.warrantyType})',
              icon: Icons.gpp_good_rounded,
              gradientColors: const [AppColors.accent, AppColors.success],
              badges: [
                StatusPill(label: w.status, color: sc),
                StatusPill(label: w.warrantyType, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(label: 'Expires', value: Formatters.dateFromString(w.expiryDate)),
                if (w.mileageLimit != null)
                  SummaryStatItem(
                    label: 'Mileage Limit',
                    value: '${w.mileageLimit!.toStringAsFixed(0)} ${w.mileageLimitUnit ?? ''}'.trim(),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Coverage Details',
              icon: Icons.verified_outlined,
              iconColor: AppColors.accent,
              children: [
                DetailKeyValueRow(label: 'Type', value: w.warrantyType, showDivider: true),
                DetailKeyValueRow(label: 'Status', value: w.status, valueColor: sc, boldValue: true, showDivider: true),
                DetailKeyValueRow(label: 'Duration', value: w.duration, showDivider: true),
                DetailKeyValueRow(
                  label: 'Start – Expiry',
                  value: '${Formatters.dateFromString(w.startDate)} – ${Formatters.dateFromString(w.expiryDate)}',
                  showDivider: true,
                ),
                if (w.mileageLimit != null)
                  DetailKeyValueRow(
                    label: 'Mileage Limit',
                    value: '${w.mileageLimit!.toStringAsFixed(0)} ${w.mileageLimitUnit ?? ''}'.trim(),
                    showDivider: true,
                  ),
                DetailKeyValueRow(
                  label: 'Coverage',
                  value: w.coverageDescription,
                  showDivider: w.cost != null,
                ),
                if (w.cost != null)
                  DetailKeyValueRow(label: 'Cost', value: Formatters.currency(w.cost), boldValue: true),
              ],
            ),
            if (w.documentPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Warranty Document',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Warranty Document', filePath: w.documentPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Warranty Claims',
              icon: Icons.assignment_turned_in_outlined,
              iconColor: AppColors.warning,
              trailing: TextButton.icon(
                onPressed: () => _showAddClaimDialog(w),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Claim'),
              ),
              children: [
                if (_controller.claims.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No warranty claims filed.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  )
                else
                  ..._controller.claims.map(
                    (c) => Container(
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
                              color: AppColors.warning.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.assignment_late_outlined, color: AppColors.warning, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${c.claimTitle} (${c.status})',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                                ),
                                Text(
                                  '${Formatters.dateFromString(c.claimDate)} • ${c.description}',
                                  style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                            onPressed: () {
                              ConfirmationDialog.show(
                                title: 'Delete Claim',
                                message: 'Delete warranty claim "${c.claimTitle}"?',
                                confirmText: 'Delete',
                                isDestructive: true,
                                onConfirm: () => _controller.deleteClaim(c.id, w.id),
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
