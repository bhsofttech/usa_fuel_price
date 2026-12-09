import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/expense_controller.dart';

class ExpenseDetailView extends StatefulWidget {
  final String expenseId;

  const ExpenseDetailView({super.key, required this.expenseId});

  @override
  State<ExpenseDetailView> createState() => _ExpenseDetailViewState();
}

class _ExpenseDetailViewState extends State<ExpenseDetailView> {
  @override
  void initState() {
    super.initState();
    final controller = Get.find<ExpenseController>();
    controller.loadExpenseDetails(widget.expenseId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpenseController>();

    return Obx(() {
      if (controller.isDetailLoading.value && controller.selectedExpense.value == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Expense Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      final exp = controller.selectedExpense.value;
      if (exp == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Expense Details')),
          body: EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'Expense Not Found',
            message: 'This expense record may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          ),
        );
      }

      final vehicleName = controller.getVehicleName(exp.vehicleId);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Expense Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Expense',
              onPressed: () async {
                await Get.toNamed(AppRoutes.editExpense, arguments: exp);
                controller.loadExpenseDetails(widget.expenseId);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Delete Expense',
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Expense',
                  message:
                      'Are you sure you want to delete "${exp.title}" (${AppFormatters.currency(exp.amount)})?',
                  isDestructive: true,
                  onConfirm: () async {
                    await controller.deleteExpense(exp.id);
                    Get.back();
                  },
                );
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: exp.title,
              subtitle: '$vehicleName • ${AppFormatters.dateFromString(exp.expenseDate)}',
              primaryLabel: 'Amount Paid',
              primaryValue: AppFormatters.currency(exp.amount),
              icon: Icons.receipt_long_rounded,
              badges: [
                StatusPill(
                  label: exp.categoryName.toUpperCase(),
                  color: const Color(0xFF38BDF8),
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Expense Details',
              icon: Icons.info_outline_rounded,
              children: [
                DetailKeyValueRow(label: 'Vehicle', value: vehicleName, showDivider: true),
                DetailKeyValueRow(label: 'Category', value: exp.categoryName, showDivider: true),
                DetailKeyValueRow(
                  label: 'Payment Method',
                  value: exp.paymentMethodName ?? 'Not specified',
                  showDivider: exp.vendor != null || (exp.odometer != null && exp.odometer! > 0),
                ),
                if (exp.vendor != null)
                  DetailKeyValueRow(
                    label: 'Vendor / Provider',
                    value: exp.vendor!,
                    showDivider: exp.odometer != null && exp.odometer! > 0,
                  ),
                if (exp.odometer != null && exp.odometer! > 0)
                  DetailKeyValueRow(
                    label: 'Odometer Reading',
                    value: AppFormatters.distance(exp.odometer),
                  ),
                if (exp.notes != null && exp.notes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  const SizedBox(height: 10),
                  Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exp.notes!,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            if (exp.receiptPath != null && File(exp.receiptPath!).existsSync())
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: AttachmentPreviewTile(
                  title: 'Attached Receipt',
                  filePath: exp.receiptPath,
                ),
              ),
          ],
        ),
      );
    });
  }
}
