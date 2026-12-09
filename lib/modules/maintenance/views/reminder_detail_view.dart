import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_reminder_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/reminder_controller.dart';

class ReminderDetailView extends StatefulWidget {
  const ReminderDetailView({super.key});

  @override
  State<ReminderDetailView> createState() => _ReminderDetailViewState();
}

class _ReminderDetailViewState extends State<ReminderDetailView> {
  final ReminderController _controller = Get.find<ReminderController>();
  late String _reminderId;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _reminderId = Get.arguments is String ? Get.arguments as String : '';
    _load();
  }

  Future<void> _load() async {
    if (_reminderId.isNotEmpty) {
      await _controller.loadReminderDetails(_reminderId);
    }
    if (mounted) setState(() => _loadedOnce = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Reminder',
            onPressed: () {
              final rem = _controller.selectedReminder.value;
              if (rem != null) {
                Get.toNamed(AppRoutes.addReminder, arguments: rem)?.then((_) {
                  _controller.loadReminderDetails(_reminderId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Reminder',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        final rem = _controller.selectedReminder.value;
        if (!_loadedOnce && rem == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (rem == null || (_reminderId.isNotEmpty && rem.id != _reminderId)) {
          return EmptyStateWidget(
            icon: Icons.alarm_outlined,
            title: 'Reminder Not Found',
            message: 'This service reminder may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(rem.vehicleId);
        final statusColor = _statusColor(context, rem.status);
        final priorityColor = _priorityColor(rem.priority);
        final heroMetric = rem.dueDate != null
            ? Formatters.dateString(rem.dueDate!)
            : (rem.dueOdometer != null ? Formatters.distance(rem.dueOdometer!) : rem.status);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: rem.title,
              subtitle: '$vehicleName • ${rem.category}',
              primaryLabel: rem.dueDate != null ? 'Scheduled Target Date' : 'Target Threshold',
              primaryValue: heroMetric,
              icon: rem.notificationEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_outlined,
              badges: [
                StatusPill(label: rem.status.toUpperCase(), color: statusColor, compact: true),
                StatusPill(
                  label: '${rem.priority} Priority',
                  color: priorityColor,
                  compact: true,
                ),
              ],
              stats: [
                if (rem.dueDate != null)
                  SummaryStatItem(
                    label: 'Schedule',
                    value: _calculateDaysRemaining(rem.dueDate!).isEmpty
                        ? Formatters.dateString(rem.dueDate!)
                        : _calculateDaysRemaining(rem.dueDate!),
                  ),
                if (rem.dueOdometer != null)
                  SummaryStatItem(
                    label: 'Target Odometer',
                    value: Formatters.distance(rem.dueOdometer!),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Trigger Details',
              icon: Icons.event_repeat_rounded,
              children: [
                DetailKeyValueRow(
                  label: 'Reminder Type',
                  value: rem.reminderType,
                  showDivider: rem.dueDate != null ||
                      rem.dueOdometer != null ||
                      rem.recurrenceInterval != null ||
                      rem.lastCompletedDate != null,
                ),
                if (rem.dueDate != null)
                  DetailKeyValueRow(
                    label: 'Due Date',
                    value: _calculateDaysRemaining(rem.dueDate!).isNotEmpty
                        ? '${Formatters.dateString(rem.dueDate!)} (${_calculateDaysRemaining(rem.dueDate!)})'
                        : Formatters.dateString(rem.dueDate!),
                    valueColor: rem.status == 'Overdue' ? AppColors.error : null,
                    boldValue: true,
                    showDivider: rem.dueOdometer != null ||
                        rem.recurrenceInterval != null ||
                        rem.lastCompletedDate != null,
                  ),
                if (rem.dueOdometer != null)
                  DetailKeyValueRow(
                    label: 'Target Odometer',
                    value: Formatters.distance(rem.dueOdometer!),
                    showDivider: rem.recurrenceInterval != null || rem.lastCompletedDate != null,
                  ),
                if (rem.recurrenceInterval != null && rem.recurrenceUnit != null)
                  DetailKeyValueRow(
                    label: 'Recurrence',
                    value: 'Every ${rem.recurrenceInterval} ${rem.recurrenceUnit}',
                    showDivider: rem.lastCompletedDate != null,
                  ),
                if (rem.lastCompletedDate != null)
                  DetailKeyValueRow(
                    label: 'Last Completed',
                    value: rem.lastCompletedOdometer != null
                        ? '${Formatters.dateString(rem.lastCompletedDate!)} (${Formatters.distance(rem.lastCompletedOdometer!)})'
                        : Formatters.dateString(rem.lastCompletedDate!),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            if (rem.description != null && rem.description!.isNotEmpty) ...[
              DetailSectionCard(
                title: 'Notes & Instructions',
                icon: Icons.notes_rounded,
                children: [
                  Text(
                    rem.description!,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            if (rem.status != 'Completed' && rem.status != 'Cancelled') ...[
              CustomButton(
                text: 'Mark as Completed',
                icon: Icons.check_circle_outline_rounded,
                isFullWidth: true,
                onPressed: () => _showCompleteDialog(context, rem),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Snooze',
                      type: ButtonType.outline,
                      icon: Icons.snooze_rounded,
                      onPressed: () => _showSnoozeDialog(context, rem),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel',
                      type: ButtonType.danger,
                      icon: Icons.close_rounded,
                      onPressed: () => _confirmCancel(context, rem),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Overdue':
        return AppColors.error;
      case 'Due Soon':
        return AppColors.warning;
      case 'Completed':
        return AppColors.success;
      case 'Cancelled':
        return AppColors.textMuted;
      default:
        return const Color(0xFF38BDF8);
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Critical':
        return AppColors.priorityCritical;
      case 'High':
        return AppColors.priorityHigh;
      case 'Medium':
        return AppColors.priorityMedium;
      default:
        return const Color(0xFF60A5FA);
    }
  }

  String _calculateDaysRemaining(String dateStr) {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return '';
    final diff = d.difference(DateTime.now()).inDays;
    if (diff < 0) return '${diff.abs()} days overdue';
    if (diff == 0) return 'Due today';
    return '$diff days remaining';
  }

  void _showCompleteDialog(BuildContext context, MaintenanceReminderModel reminder) {
    final formKey = GlobalKey<FormState>();
    final odoController = TextEditingController(
      text: reminder.dueOdometer != null ? reminder.dueOdometer!.toStringAsFixed(0) : '',
    );
    final providerController = TextEditingController();
    final partsReplacedController = TextEditingController();
    final laborCostController = TextEditingController();
    final partsCostController = TextEditingController();
    final notesController = TextEditingController();
    bool createService = true;
    DateTime completedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 4,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete Service',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Completion Date',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(AppFormatters.date(completedDate)),
                        trailing: Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.adaptivePrimaryIcon(ctx),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: completedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() => completedDate = picked);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: odoController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Completed Odometer *',
                          hintText: 'e.g. 52000',
                          suffixText: AppFormatters.distanceUnit,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Enter odometer reading';
                          if (double.tryParse(val.trim()) == null) return 'Enter a valid number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Log as Service Record',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Creates a maintenance entry and records the expense',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: createService,
                        onChanged: (val) => setModalState(() => createService = val),
                      ),
                      if (createService) ...[
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: providerController,
                          decoration: const InputDecoration(
                            labelText: 'Service Provider / Shop',
                            hintText: 'e.g., Local Service Shop',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: laborCostController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: 'Labor Cost',
                                  prefixText: '${AppFormatters.currencySymbol} ',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: partsCostController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: 'Parts Cost',
                                  prefixText: '${AppFormatters.currencySymbol} ',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: partsReplacedController,
                          decoration: const InputDecoration(
                            labelText: 'Parts Replaced',
                            hintText: 'e.g., Engine oil, filter',
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          hintText: 'Any extra observations',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final odo = double.parse(odoController.text.trim());
                            final labor = double.tryParse(laborCostController.text.trim());
                            final parts = double.tryParse(partsCostController.text.trim());

                            await _controller.completeReminder(
                              reminder: reminder,
                              completedDate: completedDate,
                              completedOdometer: odo,
                              createServiceRecord: createService,
                              laborCost: labor,
                              partsCost: parts,
                              providerName: providerController.text.trim().isNotEmpty
                                  ? providerController.text.trim()
                                  : null,
                              partsReplaced: partsReplacedController.text.trim().isNotEmpty
                                  ? partsReplacedController.text.trim()
                                  : null,
                              notes: notesController.text.trim().isNotEmpty
                                  ? notesController.text.trim()
                                  : null,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            _controller.loadReminderDetails(_reminderId);
                          },
                          child: const Text('Confirm Completion'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      odoController.dispose();
      providerController.dispose();
      partsReplacedController.dispose();
      laborCostController.dispose();
      partsCostController.dispose();
      notesController.dispose();
    });
  }

  void _showSnoozeDialog(BuildContext context, MaintenanceReminderModel reminder) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final iconColor = AppColors.adaptivePrimaryIcon(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Snooze Reminder',
                style: Theme.of(ctx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 3 days'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _controller.snoozeReminder(reminder.id, 3);
                  _controller.loadReminderDetails(_reminderId);
                },
              ),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 1 week'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _controller.snoozeReminder(reminder.id, 7);
                  _controller.loadReminderDetails(_reminderId);
                },
              ),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 2 weeks'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _controller.snoozeReminder(reminder.id, 14);
                  _controller.loadReminderDetails(_reminderId);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmCancel(BuildContext context, MaintenanceReminderModel reminder) {
    ConfirmationDialog.show(
      title: 'Cancel Reminder',
      message: 'Are you sure you want to cancel this reminder?',
      confirmLabel: 'Cancel Reminder',
      onConfirm: () async {
        await _controller.cancelReminder(reminder.id);
        _controller.loadReminderDetails(_reminderId);
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    ConfirmationDialog.show(
      title: 'Delete Reminder',
      message: 'Are you sure you want to permanently delete this reminder?',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        await _controller.deleteReminder(_reminderId);
        Get.back();
      },
    );
  }
}
