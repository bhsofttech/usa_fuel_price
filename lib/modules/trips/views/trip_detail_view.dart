import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/trip_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/trip_controller.dart';

class TripDetailView extends StatefulWidget {
  const TripDetailView({super.key});

  @override
  State<TripDetailView> createState() => _TripDetailViewState();
}

class _TripDetailViewState extends State<TripDetailView> {
  final TripController _controller = Get.find<TripController>();
  VehicleTripModel? _trip;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is VehicleTripModel) {
      _trip = arg;
      _controller.loadTripExpenses(arg.id);
    }
  }

  Future<void> _duplicateTrip(VehicleTripModel trip) async {
    final now = DateTime.now().toIso8601String();
    final copy = trip.copyWith(
      id: IdGenerator.generate('trip'),
      tripName: '${trip.tripName} (Copy)',
      startDate: AppFormatters.dateToIso(DateTime.now()),
      expenseId: null,
      createdAt: now,
      updatedAt: now,
    );
    final ok = await _controller.saveTrip(copy, isEdit: false);
    if (ok) {
      AppFeedback.showSuccess('Trip duplicated successfully.');
    }
  }

  Future<void> _showAddTripExpense(VehicleTripModel trip) async {
    String cat = AppConstants.tripExpenseCategories.first;
    final amtCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var expDate = AppFormatters.dateToIso(DateTime.now());
    var recordExpense = true;
    String? errMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Trip Expense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: AppConstants.tripExpenseCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => cat = v);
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
                    errorText: errMsg,
                  ),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                const SizedBox(height: 8),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (Opt)')),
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
                if (amt <= 0) {
                  setS(() => errMsg = 'Enter an amount greater than 0');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final exp = TripExpenseModel(
                  id: IdGenerator.generate('texp'),
                  vehicleId: trip.vehicleId,
                  tripId: trip.id,
                  categoryName: cat,
                  amount: amt,
                  expenseDate: expDate,
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await _controller.addTripExpense(exp, recordAsExpense: recordExpense);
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

  @override
  Widget build(BuildContext context) {
    if (_trip == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip Details')),
        body: EmptyStateWidget(
          icon: Icons.route_outlined,
          title: 'Trip Not Found',
          message: 'This trip record could not be loaded.',
          actionText: 'Go Back',
          onAction: () => Get.back(),
        ),
      );
    }

    return Obx(() {
      final trip = _controller.trips.firstWhereOrNull((t) => t.id == _trip!.id) ?? _trip!;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Trip Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              tooltip: 'Duplicate Trip',
              onPressed: () => _duplicateTrip(trip),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Get.toNamed(AppRoutes.addTrip, arguments: trip);
                _controller.loadTripExpenses(trip.id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Trip',
                  message: 'Delete "${trip.tripName}"?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: () async {
                    if (await _controller.deleteTrip(trip.id)) Get.back();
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
              title: trip.tripName,
              subtitle: '${_controller.getVehicleName(trip.vehicleId)} • ${trip.startLocation} → ${trip.destination}',
              primaryValue: Formatters.currency(trip.totalCost),
              primaryLabel: 'Total Trip Cost',
              icon: Icons.route_rounded,
              gradientColors: const [AppColors.accent, AppColors.accentIndigo],
              badges: [
                StatusPill(label: trip.tripType, color: Colors.white),
              ],
              stats: [
                SummaryStatItem(
                  label: 'Distance',
                  value: '${trip.totalDistance.toStringAsFixed(1)} ${trip.distanceUnit}',
                ),
                SummaryStatItem(label: 'Date', value: Formatters.dateFromString(trip.startDate)),
              ],
            ),
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Trip Summary',
              icon: Icons.map_outlined,
              iconColor: AppColors.accent,
              children: [
                DetailKeyValueRow(
                  label: 'Route',
                  value: '${trip.startLocation} → ${trip.destination}',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Date',
                  value: '${Formatters.dateFromString(trip.startDate)} ${Formatters.formatTime(trip.startTime)}'.trim(),
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Distance',
                  value: '${trip.totalDistance.toStringAsFixed(1)} ${trip.distanceUnit}',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Odometer',
                  value: '${trip.startOdometer.toStringAsFixed(0)} → ${trip.endOdometer?.toStringAsFixed(0) ?? '-'}',
                  showDivider: true,
                ),
                if (trip.purpose != null)
                  DetailKeyValueRow(label: 'Purpose', value: trip.purpose!, showDivider: true),
                if (AppFormatters.estimateIrsDeduction(
                      distance: trip.totalDistance,
                      distanceUnit: trip.distanceUnit,
                      tripType: trip.tripType,
                    ) >
                    0) ...[
                  DetailKeyValueRow(
                    label: 'Est. IRS Deduction (${trip.tripType})',
                    value: Formatters.currency(
                      AppFormatters.estimateIrsDeduction(
                        distance: trip.totalDistance,
                        distanceUnit: trip.distanceUnit,
                        tripType: trip.tripType,
                      ),
                    ),
                    valueColor: AppColors.success,
                    boldValue: true,
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'IRS Log Completeness',
                    value: (trip.purpose != null &&
                            trip.purpose!.trim().isNotEmpty &&
                            trip.endOdometer != null)
                        ? 'Audit-Ready (Purpose & Odometers)'
                        : 'Add Purpose & End Odometer for IRS',
                    valueColor: (trip.purpose != null &&
                            trip.purpose!.trim().isNotEmpty &&
                            trip.endOdometer != null)
                        ? AppColors.success
                        : AppColors.warning,
                    showDivider: true,
                  ),
                ],
                DetailKeyValueRow(
                  label: 'Fuel / Toll / Park',
                  value: '${Formatters.currency(trip.fuelCost)} / ${Formatters.currency(trip.tollCost)} / ${Formatters.currency(trip.parkingCost)}',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Total Trip Cost',
                  value: Formatters.currency(trip.totalCost),
                  boldValue: true,
                ),
              ],
            ),
            if (trip.attachmentPath != null) ...[
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Attachment',
                icon: Icons.attach_file_rounded,
                iconColor: AppColors.accent,
                children: [
                  AttachmentPreviewTile(title: 'Attachment', filePath: trip.attachmentPath),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DetailSectionCard(
              title: 'Itemized Trip Expenses',
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.accentIndigo,
              trailing: TextButton.icon(
                onPressed: () => _showAddTripExpense(trip),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Expense'),
              ),
              children: [
                if (_controller.tripExpenses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No itemized trip expenses yet.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  )
                else
                  ..._controller.tripExpenses.map(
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
                              color: AppColors.accentIndigo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.receipt_outlined, color: AppColors.accentIndigo, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${e.categoryName} • ${Formatters.currency(e.amount)}',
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
                                message: 'Remove this ${e.categoryName} (${Formatters.currency(e.amount)}) trip expense?',
                                confirmText: 'Delete',
                                isDestructive: true,
                                onConfirm: () => _controller.deleteTripExpense(e.id, trip.id),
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
