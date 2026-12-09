import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/vehicle_inspection_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/vehicle_inspection_controller.dart';

class InspectionDetailView extends StatelessWidget {
  const InspectionDetailView({super.key});

  Color _resultColor(BuildContext context, String result) {
    switch (result) {
      case 'Passed':
        return AppColors.success;
      case 'Failed':
        return AppColors.error;
      case 'Conditional Pass':
        return AppColors.warning;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final initialInsp = arg is VehicleInspectionModel ? arg : null;
    if (initialInsp == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inspection Details')),
        body: EmptyStateWidget(
          icon: Icons.verified_outlined,
          title: 'Inspection Not Found',
          message: 'This official inspection record could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    final controller = Get.find<VehicleInspectionController>();

    return Obx(() {
      final insp = controller.inspections.firstWhereOrNull((e) => e.id == initialInsp.id) ?? initialInsp;
      final rc = _resultColor(context, insp.result);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Inspection Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.toNamed(AppRoutes.addOfficialInspection, arguments: insp),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Inspection',
                  message: 'Delete "${insp.title}"?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await controller.deleteInspection(insp.id)) Get.back();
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
              title: insp.title,
              subtitle: '${controller.getVehicleName(insp.vehicleId)} • ${insp.inspectionType}',
              primaryValue: insp.result,
              primaryLabel: 'Cost: ${Formatters.currency(insp.cost)}',
              icon: Icons.verified_rounded,
              gradientColors: const [AppColors.success, AppColors.accent],
              badges: [
                StatusPill(label: insp.result, color: rc),
                StatusPill(label: insp.status, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(label: 'Date', value: Formatters.dateFromString(insp.inspectionDate)),
                SummaryStatItem(label: 'Odometer', value: Formatters.distance(insp.odometer)),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Inspection Details',
              icon: Icons.fact_check_outlined,
              iconColor: AppColors.success,
              children: [
                DetailKeyValueRow(label: 'Result', value: insp.result, valueColor: rc, boldValue: true, showDivider: true),
                DetailKeyValueRow(label: 'Status', value: insp.status, showDivider: true),
                DetailKeyValueRow(label: 'Date', value: Formatters.dateFromString(insp.inspectionDate), showDivider: true),
                DetailKeyValueRow(label: 'Odometer', value: Formatters.distance(insp.odometer), showDivider: true),
                DetailKeyValueRow(label: 'Provider', value: insp.provider, showDivider: true),
                if (insp.location != null)
                  DetailKeyValueRow(label: 'Location', value: insp.location!, showDivider: true),
                DetailKeyValueRow(
                  label: 'Cost',
                  value: Formatters.currency(insp.cost),
                  boldValue: true,
                  showDivider: insp.paymentMethodName != null ||
                      insp.certificateNumber != null ||
                      insp.certificateExpiryDate != null ||
                      insp.notes != null,
                ),
                if (insp.paymentMethodName != null)
                  DetailKeyValueRow(
                    label: 'Payment Method',
                    value: insp.paymentMethodName!,
                    showDivider: insp.certificateNumber != null || insp.certificateExpiryDate != null || insp.notes != null,
                  ),
                if (insp.certificateNumber != null)
                  DetailKeyValueRow(
                    label: 'Certificate #',
                    value: insp.certificateNumber!,
                    showDivider: insp.certificateExpiryDate != null || insp.notes != null,
                  ),
                if (insp.certificateExpiryDate != null)
                  DetailKeyValueRow(
                    label: 'Certificate Expiry',
                    value: Formatters.dateFromString(insp.certificateExpiryDate),
                    showDivider: insp.notes != null,
                  ),
                if (insp.notes != null)
                  DetailKeyValueRow(label: 'Notes', value: insp.notes!),
              ],
            ),
            if (insp.documentPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Inspection Document',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Inspection Document', filePath: insp.documentPath),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}
