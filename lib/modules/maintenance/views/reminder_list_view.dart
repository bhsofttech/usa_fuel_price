import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_reminder_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/reminder_controller.dart';
import '../widgets/reminder_card.dart';

class ReminderListView extends StatefulWidget {
  const ReminderListView({super.key});

  @override
  State<ReminderListView> createState() => _ReminderListViewState();
}

class _ReminderListViewState extends State<ReminderListView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statusTabs = [
    'All',
    'Upcoming',
    'Due Soon',
    'Overdue',
    'Completed',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final status = _statusTabs[_tabController.index];
        final controller = Get.find<ReminderController>();
        controller.onStatusFilterChanged(status == 'All' ? 'all' : status);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ReminderController>()
        ? Get.find<ReminderController>()
        : Get.put(ReminderController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Reminders'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: _statusTabs.map((s) => Tab(text: s)).toList(),
          ),
        ),
      ),
      body: Column(
        children: [
          Obx(
            () => SearchFilterBar(
              controller: _searchController,
              hintText: 'Search reminders...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              trailingFilter: CompactDropdownPill<String>(
                value: controller.selectedVehicleFilter.value,
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All Cars')),
                  ...controller.activeVehicles.map(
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
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(() {
              final priorities = ['all', 'Critical', 'High', 'Medium', 'Low'];
              final selectedPriority = controller.selectedPriorityFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: priorities.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final p = priorities[idx];
                  final isSel = selectedPriority == p;
                  final Color? color = switch (p) {
                    'Critical' => AppColors.priorityCritical,
                    'High' => AppColors.priorityHigh,
                    'Medium' => AppColors.priorityMedium,
                    'Low' => AppColors.priorityLow,
                    _ => null,
                  };
                  return ModernFilterPill(
                    label: p == 'all' ? 'All Priorities' : p,
                    selected: isSel,
                    accentColor: color,
                    onTap: () => controller.onPriorityFilterChanged(p),
                  );
                },
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.reminders.isEmpty) {
                final hasFilter = controller.searchQuery.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedPriorityFilter.value != 'all' ||
                    controller.selectedStatusFilter.value != 'all';
                return EmptyStateWidget(
                  icon: Icons.alarm_outlined,
                  title: hasFilter ? 'No Matching Reminders' : 'No Reminders Yet',
                  message: hasFilter
                      ? 'No reminders match your current tab, search, or filters.'
                      : 'Schedule services, oil changes, tire rotations and inspections.',
                  actionText: hasFilter ? 'Reset Filters' : 'Add Reminder',
                  onAction: () {
                    if (hasFilter) {
                      _searchController.clear();
                      _tabController.animateTo(0);
                      controller.searchQuery.value = '';
                      controller.selectedVehicleFilter.value = 'all';
                      controller.selectedPriorityFilter.value = 'all';
                      controller.onStatusFilterChanged('all');
                    } else {
                      Get.toNamed(AppRoutes.addReminder);
                    }
                  },
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                itemCount: controller.reminders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final rem = controller.reminders[index];
                  final vName = controller.getVehicleName(rem.vehicleId);

                  return ReminderCard(
                    reminder: rem,
                    vehicleName: vName,
                    onTap: () => Get.toNamed(AppRoutes.reminderDetail, arguments: rem.id),
                    onComplete: () => _showCompleteReminderDialog(context, controller, rem),
                    onSnooze: () => _showSnoozeDialog(context, controller, rem),
                    onEdit: () => Get.toNamed(AppRoutes.addReminder, arguments: rem),
                    onDelete: () => _confirmDeleteReminder(controller, rem),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_reminders',
        onPressed: () => Get.toNamed(AppRoutes.addReminder),
        backgroundColor: AppColors.warning,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('Add Reminder'),
      ),
    );
  }

  void _showCompleteReminderDialog(
    BuildContext context,
    ReminderController controller,
    MaintenanceReminderModel reminder,
  ) {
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
                      const SizedBox(height: 2),
                      Text(
                        'Mark "${reminder.title}" as completed',
                        style: Theme.of(ctx)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.adaptiveTextSecondary(ctx)),
                      ),
                      const SizedBox(height: 16),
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
                            hintText: 'e.g., Local Service Shop, City Garage',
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
                            hintText: 'e.g., Oil filter, 5W-30 synthetic',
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

                            await controller.completeReminder(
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

  void _showSnoozeDialog(
    BuildContext context,
    ReminderController controller,
    MaintenanceReminderModel reminder,
  ) {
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
              const SizedBox(height: 4),
              Text(
                'Postpone alerts for "${reminder.title}"',
                style: Theme.of(ctx)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.adaptiveTextSecondary(ctx)),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 3 days'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.snoozeReminder(reminder.id, 3);
                },
              ),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 1 week'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.snoozeReminder(reminder.id, 7);
                },
              ),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 2 weeks'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.snoozeReminder(reminder.id, 14);
                },
              ),
              ListTile(
                leading: Icon(Icons.snooze_rounded, color: iconColor),
                title: const Text('Snooze for 1 month'),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.snoozeReminder(reminder.id, 30);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteReminder(
    ReminderController controller,
    MaintenanceReminderModel reminder,
  ) {
    ConfirmationDialog.show(
      title: 'Delete Reminder',
      message: 'Are you sure you want to delete "${reminder.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () => controller.deleteReminder(reminder.id),
    );
  }
}
