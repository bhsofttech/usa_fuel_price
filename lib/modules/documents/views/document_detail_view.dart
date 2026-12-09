import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/registration_document_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/registration_document_controller.dart';

class DocumentDetailView extends StatelessWidget {
  const DocumentDetailView({super.key});

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
      case 'Renewed':
        return AppColors.success;
      case 'Upcoming':
      case 'Upcoming Expiry':
        return AppColors.warning;
      case 'Expired':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final initialDoc = arg is VehicleDocumentModel ? arg : null;
    if (initialDoc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Document Details')),
        body: EmptyStateWidget(
          icon: Icons.folder_copy_outlined,
          title: 'Document Not Found',
          message: 'This document could not be loaded or may have been deleted.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    final controller = Get.find<RegistrationDocumentController>();

    return Obx(() {
      final doc = controller.documents.firstWhereOrNull((d) => d.id == initialDoc.id) ?? initialDoc;
      final sc = _statusColor(context, doc.status);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Document Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.toNamed(AppRoutes.addDocument, arguments: doc),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Document',
                  message: 'Delete "${doc.title}"?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await controller.deleteDocument(doc.id)) Get.back();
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
              title: doc.title,
              subtitle: '${controller.getVehicleName(doc.vehicleId)} • ${doc.category}',
              primaryValue: doc.status,
              primaryLabel: doc.fileType == 'pdf' ? 'PDF Document' : 'Vehicle Record',
              icon: doc.fileType == 'pdf' ? Icons.picture_as_pdf_rounded : Icons.folder_copy_rounded,
              gradientColors: const [AppColors.accent, AppColors.accentIndigo],
              badges: [
                StatusPill(label: doc.status, color: sc),
                StatusPill(label: doc.category, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(label: 'Vehicle', value: controller.getVehicleName(doc.vehicleId)),
                if (doc.expiryDate != null)
                  SummaryStatItem(label: 'Expires', value: Formatters.dateFromString(doc.expiryDate)),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Document Information',
              icon: Icons.description_outlined,
              iconColor: AppColors.accent,
              children: [
                DetailKeyValueRow(
                  label: 'Status',
                  value: doc.status,
                  valueColor: sc,
                  boldValue: true,
                  showDivider: doc.documentNumber != null ||
                      doc.issueDate != null ||
                      doc.expiryDate != null ||
                      doc.issuingAuthority != null ||
                      doc.description != null ||
                      doc.notes != null,
                ),
                if (doc.documentNumber != null)
                  DetailKeyValueRow(
                    label: 'Document #',
                    value: doc.documentNumber!,
                    showDivider: doc.issueDate != null ||
                        doc.expiryDate != null ||
                        doc.issuingAuthority != null ||
                        doc.description != null ||
                        doc.notes != null,
                  ),
                if (doc.issueDate != null)
                  DetailKeyValueRow(
                    label: 'Issue Date',
                    value: Formatters.dateFromString(doc.issueDate),
                    showDivider: doc.expiryDate != null ||
                        doc.issuingAuthority != null ||
                        doc.description != null ||
                        doc.notes != null,
                  ),
                if (doc.expiryDate != null)
                  DetailKeyValueRow(
                    label: 'Expiry Date',
                    value: Formatters.dateFromString(doc.expiryDate),
                    showDivider: doc.issuingAuthority != null || doc.description != null || doc.notes != null,
                  ),
                if (doc.issuingAuthority != null)
                  DetailKeyValueRow(
                    label: 'Authority',
                    value: doc.issuingAuthority!,
                    showDivider: doc.description != null || doc.notes != null,
                  ),
                if (doc.description != null)
                  DetailKeyValueRow(
                    label: 'Description',
                    value: doc.description!,
                    showDivider: doc.notes != null,
                  ),
                if (doc.notes != null)
                  DetailKeyValueRow(label: 'Notes', value: doc.notes!),
              ],
            ),
            if (doc.filePath != null && doc.filePath!.isNotEmpty) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Attached File',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Document File', filePath: doc.filePath),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}
