import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/budget_model.dart';
import '../controllers/budget_controller.dart';

class BudgetListView extends StatefulWidget {
  const BudgetListView({super.key});

  @override
  State<BudgetListView> createState() => _BudgetListViewState();
}

class _BudgetListViewState extends State<BudgetListView> {
  ({String start, String end}) _datesForBudgetType(String type, DateTime ref) {
    if (type == 'Quarterly') {
      final qStartMonth = ((ref.month - 1) ~/ 3) * 3 + 1;
      return (
        start: AppFormatters.dateToIso(DateTime(ref.year, qStartMonth, 1)),
        end: AppFormatters.dateToIso(DateTime(ref.year, qStartMonth + 3, 0)),
      );
    }
    if (type == 'Yearly') {
      return (
        start: AppFormatters.dateToIso(DateTime(ref.year, 1, 1)),
        end: AppFormatters.dateToIso(DateTime(ref.year, 12, 31)),
      );
    }
    return (
      start: AppFormatters.dateToIso(DateTime(ref.year, ref.month, 1)),
      end: AppFormatters.dateToIso(DateTime(ref.year, ref.month + 1, 0)),
    );
  }

  Future<void> _showAddEditBudgetDialog(BudgetController controller, {VehicleBudgetModel? existing}) async {
    var bType = existing?.budgetType ?? AppConstants.budgetTypes.first;
    var cat = existing?.expenseCategory ?? AppConstants.budgetCategories.first;
    var nameManuallyEdited = existing != null;
    final nameCtrl = TextEditingController(
      text: existing?.budgetName ?? '$cat - $bType',
    );
    final amtCtrl = TextEditingController(
      text: existing != null && existing.budgetAmount > 0 ? existing.budgetAmount.toStringAsFixed(2) : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String? vehId = (existing?.vehicleId != null &&
            (controller.activeVehicles.any((v) => v.id == existing!.vehicleId) ||
                controller.allVehicles.any((v) => v.id == existing!.vehicleId)))
        ? existing!.vehicleId
        : (controller.selectedVehicleFilter.value != 'all' &&
                (controller.activeVehicles.any((v) => v.id == controller.selectedVehicleFilter.value) ||
                    controller.allVehicles.any((v) => v.id == controller.selectedVehicleFilter.value)))
            ? controller.selectedVehicleFilter.value
            : null;
    final now = DateTime.now();
    final defaults = _datesForBudgetType(bType, now);
    var startDate = existing?.startDate ?? defaults.start;
    var endDate = existing?.endDate ?? defaults.end;
    String? nameError;
    String? amtError;
    final vehChoices = controller.activeVehicles.isNotEmpty ? controller.activeVehicles : controller.allVehicles;

    void syncAutoName() {
      if (!nameManuallyEdited) {
        nameCtrl.text = '$cat - $bType';
      }
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Create Budget' : 'Edit Budget'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey('cat_$cat'),
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'Expense Category'),
                  items: AppConstants.budgetCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setS(() {
                        cat = v;
                        syncAutoName();
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('type_$bType'),
                  initialValue: bType,
                  decoration: const InputDecoration(labelText: 'Budget Period'),
                  items: AppConstants.budgetTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setS(() {
                        bType = v;
                        if (v != 'Custom') {
                          final range = _datesForBudgetType(v, DateTime.now());
                          startDate = range.start;
                          endDate = range.end;
                        }
                        syncAutoName();
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Budget Name *',
                    hintText: 'Auto-fills from Category & Period',
                    errorText: nameError,
                  ),
                  onChanged: (v) {
                    nameManuallyEdited = v.trim().isNotEmpty;
                    if (nameError != null) setS(() => nameError = null);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  key: ValueKey('veh_$vehId'),
                  initialValue: vehId,
                  decoration: const InputDecoration(labelText: 'Vehicle Scope'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Vehicles (Overall)')),
                    ...vehChoices.map((v) => DropdownMenuItem<String?>(value: v.id, child: Text(v.name))),
                  ],
                  onChanged: (v) => setS(() => vehId = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.tryParse(startDate) ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2060),
                          );
                          if (picked != null) {
                            setS(() => startDate = AppFormatters.dateToIso(picked));
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Start Date', isDense: true),
                          child: Text(Formatters.dateFromString(startDate), style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.tryParse(endDate) ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2060),
                          );
                          if (picked != null) {
                            setS(() => endDate = AppFormatters.dateToIso(picked));
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'End Date', isDense: true),
                          child: Text(Formatters.dateFromString(endDate), style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Budget Amount (${AppFormatters.currencySymbol}) *',
                    hintText: '0.00',
                    errorText: amtError,
                  ),
                  onChanged: (_) {
                    if (amtError != null) setS(() => amtError = null);
                  },
                ),
                QuickSuggestionChips(
                  options: ['100', '250', '500', '1000']
                      .map(
                        (a) => QuickChipOption(
                          label: '${AppFormatters.currencySymbol}$a',
                          selected: amtCtrl.text.trim() == a,
                          onTap: () => setS(() {
                            amtCtrl.text = a;
                            amtError = null;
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
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (nameCtrl.text.trim().isEmpty) {
                  nameCtrl.text = '$cat - $bType';
                }
                if (amt <= 0) {
                  setS(() => amtError = 'Enter an amount greater than 0');
                  return;
                }
                final nowIso = DateTime.now().toIso8601String();
                final model = VehicleBudgetModel(
                  id: existing?.id ?? IdGenerator.generate('bud'),
                  vehicleId: vehId,
                  budgetName: nameCtrl.text.trim(),
                  budgetType: bType,
                  expenseCategory: cat,
                  budgetAmount: amt,
                  startDate: startDate,
                  endDate: endDate,
                  recurrence: existing?.recurrence ?? 'None',
                  isActive: existing?.isActive ?? true,
                  lastAlertLevel: existing?.lastAlertLevel ?? 0,
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  createdAt: existing?.createdAt ?? nowIso,
                  updatedAt: nowIso,
                );
                await controller.saveBudget(model, isEdit: existing != null);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      nameCtrl.dispose();
      amtCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Future<void> _showAlertSettingsDialog(BudgetController controller) async {
    final s = controller.alertSettings.value;
    if (s == null) return;
    var a50 = s.alert50;
    var a75 = s.alert75;
    var a90 = s.alert90;
    var a100 = s.alert100;
    var aExc = s.alertExceeded;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Budget Alert Thresholds'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(title: const Text('50% Used'), value: a50, onChanged: (v) => setS(() => a50 = v)),
              SwitchListTile(title: const Text('75% Used'), value: a75, onChanged: (v) => setS(() => a75 = v)),
              SwitchListTile(title: const Text('90% Used'), value: a90, onChanged: (v) => setS(() => a90 = v)),
              SwitchListTile(title: const Text('100% Used'), value: a100, onChanged: (v) => setS(() => a100 = v)),
              SwitchListTile(title: const Text('Budget Exceeded'), value: aExc, onChanged: (v) => setS(() => aExc = v)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await controller.saveAlertSettings(BudgetAlertSettingsModel(
                  alert50: a50,
                  alert75: a75,
                  alert90: a90,
                  alert100: a100,
                  alertExceeded: aExc,
                  alertPeriodEnding: s.alertPeriodEnding,
                  updatedAt: DateTime.now().toIso8601String(),
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BudgetController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Budgets'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => _showAlertSettingsDialog(controller),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                ),
                child: const Icon(Icons.notifications_active_outlined, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
            child: Obx(() {
              final vehicles = controller.activeVehicles;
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
                      const DropdownMenuItem(value: 'all', child: Text('All Vehicles')),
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
              if (controller.budgets.isEmpty) {
                final hasFilter = controller.selectedVehicleFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.pie_chart_outline_rounded,
                  title: hasFilter ? 'No Budgets for Vehicle' : 'No Budgets Created',
                  message: hasFilter
                      ? 'Clear the vehicle filter to view all budgets or create one for this vehicle.'
                      : 'Create monthly, quarterly, or category budgets to monitor spending and receive alerts.',
                  actionText: hasFilter ? 'Show All Budgets' : 'Create Budget',
                  onAction: () {
                    if (hasFilter) {
                      controller.clearFilters();
                    } else {
                      _showAddEditBudgetDialog(controller);
                    }
                  },
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                itemCount: controller.budgets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, idx) {
                  final b = controller.budgets[idx];
                  final spent = controller.spentByBudgetId[b.id] ?? 0.0;
                  final pct = b.budgetAmount > 0 ? (spent / b.budgetAmount) : 0.0;
                  final remaining = b.budgetAmount - spent;
                  final over = spent > b.budgetAmount;
                  final barColor = over ? AppColors.error : (pct >= 0.8 ? AppColors.warning : AppColors.success);

                  return CustomCard(
                    onTap: () => _showAddEditBudgetDialog(controller, existing: b),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: barColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.pie_chart_rounded, color: barColor, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.budgetName,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${controller.getVehicleName(b.vehicleId)} • ${b.expenseCategory} • ${b.budgetType}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            StatusPill(
                              label: '${(pct * 100).toStringAsFixed(0)}%',
                              color: barColor,
                              compact: true,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                ConfirmationDialog.show(
                                  title: 'Delete Budget',
                                  message: 'Delete "${b.budgetName}"?',
                                  confirmText: 'Delete',
                                  isDestructive: true,
                                  onConfirm: () => controller.deleteBudget(b.id),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${Formatters.dateFromString(b.startDate)} – ${Formatters.dateFromString(b.endDate)}',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(ctx)),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0.0, 1.0),
                            color: barColor,
                            backgroundColor: AppColors.adaptiveSurfaceVariant(context),
                            minHeight: 9,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Spent: ${Formatters.currency(spent)} / ${Formatters.currency(b.budgetAmount)}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            Text(
                              over
                                  ? 'Over by ${Formatters.currency(spent - b.budgetAmount)}'
                                  : 'Left: ${Formatters.currency(remaining)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: barColor,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_budget_fab',
        onPressed: () => _showAddEditBudgetDialog(controller),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Budget'),
      ),
    );
  }
}
