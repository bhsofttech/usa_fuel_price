import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/part_accessory_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/part_accessory_controller.dart';

class PartDetailView extends StatefulWidget {
  const PartDetailView({super.key});

  @override
  State<PartDetailView> createState() => _PartDetailViewState();
}

class _PartDetailViewState extends State<PartDetailView> {
  final PartAccessoryController _controller = Get.find<PartAccessoryController>();
  VehiclePartModel? _part;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is VehiclePartModel) {
      _part = arg;
      _controller.loadPartHistory(arg.id, arg.vehicleId);
    }
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Installed':
      case 'Active':
        return AppColors.success;
      case 'Purchased':
      case 'In Stock':
        return AppColors.info;
      case 'Needs Replacement':
      case 'Defective':
        return AppColors.error;
      case 'Worn Out':
      case 'Removed':
        return AppColors.warning;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  Future<void> _showInstallDialog(VehiclePartModel part) async {
    final odoCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final provCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '0.00');
    var installDate = AppFormatters.dateToIso(DateTime.now());
    var recordExpense = true;
    String? odoError;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Record Part Installation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: odoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Odometer (${AppFormatters.distanceUnit}) *',
                    errorText: odoError,
                  ),
                  onChanged: (_) {
                    if (odoError != null) setS(() => odoError = null);
                  },
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.tryParse(installDate) ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2050),
                    );
                    if (picked != null) setS(() => installDate = AppFormatters.dateToIso(picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Installation Date',
                      suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    child: Text(Formatters.dateFromString(installDate)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(controller: provCtrl, decoration: const InputDecoration(labelText: 'Installer / Garage')),
                const SizedBox(height: 8),
                TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location')),
                const SizedBox(height: 8),
                TextField(
                  controller: costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Installation Cost (${AppFormatters.currencySymbol})'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add Install Cost to Expenses', style: TextStyle(fontSize: 13)),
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
                final odo = double.tryParse(odoCtrl.text.trim());
                if (odo == null || odo < 0) {
                  setS(() => odoError = 'Enter a valid odometer reading');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final inst = PartInstallationModel(
                  id: IdGenerator.generate('pinst'),
                  vehicleId: part.vehicleId,
                  partId: part.id,
                  installationDate: installDate,
                  installationOdometer: odo,
                  location: locCtrl.text.trim().isEmpty ? null : locCtrl.text.trim(),
                  provider: provCtrl.text.trim().isEmpty ? null : provCtrl.text.trim(),
                  installationCost: double.tryParse(costCtrl.text.trim()) ?? 0.0,
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addInstallation(inst, part.name, recordAsExpense: recordExpense);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      odoCtrl.dispose();
      locCtrl.dispose();
      provCtrl.dispose();
      costCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_part == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Part / Accessory Details')),
        body: EmptyStateWidget(
          icon: Icons.settings_input_component_outlined,
          title: 'Part Not Found',
          message: 'This part or accessory could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    return Obx(() {
      final part = _controller.parts.firstWhereOrNull((p) => p.id == _part!.id) ?? _part!;
      final sc = _statusColor(context, part.status);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Part / Accessory Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addPart, arguments: part);
                _controller.loadPartHistory(part.id, part.vehicleId);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Part',
                  message: 'Delete "${part.name}"?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deletePart(part.id)) Get.back();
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
              title: part.name,
              subtitle: '${_controller.getVehicleName(part.vehicleId)} • ${part.brand} ${part.model}',
              primaryValue: Formatters.currency(part.totalCost),
              primaryLabel: 'Total Cost (Qty ${part.quantity})',
              icon: Icons.settings_input_component_rounded,
              gradientColors: const [AppColors.maintenance, AppColors.accent],
              badges: [
                StatusPill(label: part.status, color: sc),
                StatusPill(label: part.category, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(label: 'Unit Price', value: Formatters.currency(part.purchasePrice)),
                SummaryStatItem(label: 'Purchased', value: Formatters.dateFromString(part.purchaseDate)),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Specifications & Purchase',
              icon: Icons.inventory_2_outlined,
              iconColor: AppColors.maintenance,
              children: [
                DetailKeyValueRow(label: 'Category', value: part.category, showDivider: true),
                DetailKeyValueRow(label: 'Status', value: part.status, valueColor: sc, boldValue: true, showDivider: true),
                DetailKeyValueRow(label: 'Quantity', value: part.quantity.toString(), showDivider: true),
                DetailKeyValueRow(label: 'Purchase Price', value: Formatters.currency(part.purchasePrice), showDivider: true),
                DetailKeyValueRow(label: 'Total Cost', value: Formatters.currency(part.totalCost), boldValue: true, showDivider: true),
                DetailKeyValueRow(
                  label: 'Purchase Date',
                  value: Formatters.dateFromString(part.purchaseDate),
                  showDivider: part.vendor != null || part.partNumber != null || part.warrantyExpiryDate != null || part.notes != null,
                ),
                if (part.vendor != null)
                  DetailKeyValueRow(
                    label: 'Vendor',
                    value: part.vendor!,
                    showDivider: part.partNumber != null || part.warrantyExpiryDate != null || part.notes != null,
                  ),
                if (part.partNumber != null)
                  DetailKeyValueRow(
                    label: 'Part Number',
                    value: part.partNumber!,
                    showDivider: part.warrantyExpiryDate != null || part.notes != null,
                  ),
                if (part.warrantyExpiryDate != null)
                  DetailKeyValueRow(
                    label: 'Warranty Expiry',
                    value: Formatters.dateFromString(part.warrantyExpiryDate),
                    showDivider: part.notes != null,
                  ),
                if (part.notes != null)
                  DetailKeyValueRow(label: 'Notes', value: part.notes!),
              ],
            ),
            if (part.receiptPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Receipt Attachment',
                icon: Icons.receipt_outlined,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Receipt', filePath: part.receiptPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Installation History',
              icon: Icons.build_circle_outlined,
              iconColor: AppColors.accent,
              trailing: TextButton.icon(
                onPressed: () => _showInstallDialog(part),
                icon: const Icon(Icons.build_outlined, size: 17),
                label: const Text('Record Install'),
              ),
              children: [
                if (_controller.installations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No installation records yet.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  )
                else
                  ..._controller.installations.map(
                    (i) => Container(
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
                              color: AppColors.maintenance.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.build_rounded, color: AppColors.maintenance, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${Formatters.dateFromString(i.installationDate)} • ${Formatters.distance(i.installationOdometer)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  '${i.provider ?? 'Self'} • ${Formatters.currency(i.installationCost)}',
                                  style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                            onPressed: () {
                              ConfirmationDialog.show(
                                title: 'Delete Installation',
                                message: 'Remove this installation record?',
                                confirmText: 'Delete',
                                isDestructive: true,
                                onConfirm: () => _controller.deleteInstallation(i.id, part.id, part.vehicleId),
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
