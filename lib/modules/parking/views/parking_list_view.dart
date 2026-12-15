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
import '../../../data/models/parking_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/parking_controller.dart';

class ParkingListView extends StatefulWidget {
  const ParkingListView({super.key});

  @override
  State<ParkingListView> createState() => _ParkingListViewState();
}

class _ParkingListViewState extends State<ParkingListView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showEndSessionDialog(ParkingController controller, ParkingSessionModel session) async {
    final costCtrl = TextEditingController(
      text: session.cost > 0 ? session.cost.toStringAsFixed(2) : '',
    );
    String? errMsg;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('End Parking Session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: costCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Final Parking Cost (${AppFormatters.currencySymbol})',
                  hintText: '0.00',
                  errorText: errMsg,
                ),
                onChanged: (_) {
                  if (errMsg != null) setS(() => errMsg = null);
                },
              ),
              QuickSuggestionChips(
                options: ['0', '2', '5', '10', '20']
                    .map(
                      (amt) => QuickChipOption(
                        label: amt == '0' ? 'Free' : '${AppFormatters.currencySymbol}$amt',
                        selected: costCtrl.text.trim() == amt,
                        onTap: () => setS(() {
                          costCtrl.text = amt;
                          errMsg = null;
                        }),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final raw = costCtrl.text.trim();
                final cost = raw.isEmpty ? 0.0 : double.tryParse(raw);
                if (cost == null || cost < 0) {
                  setS(() => errMsg = 'Enter a valid cost (0 or more)');
                  return;
                }
                await controller.endActiveSession(session, cost);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('End & Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      costCtrl.dispose();
    });
  }

  Future<void> _showAddLocationDialog(ParkingController controller) async {
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    var pType = AppConstants.parkingTypes.first;
    String? nameError;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Save Parking Location'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Location Name *',
                  errorText: nameError,
                ),
                onChanged: (_) {
                  if (nameError != null) setS(() => nameError = null);
                },
              ),
              const SizedBox(height: 8),
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Address (Optional)')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: pType,
                decoration: const InputDecoration(labelText: 'Parking Type'),
                items: AppConstants.parkingTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) {
                  if (v != null) setS(() => pType = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  setS(() => nameError = 'Location name is required');
                  return;
                }
                final now = DateTime.now().toIso8601String();
                final loc = ParkingLocationModel(
                  id: IdGenerator.generate('ploc'),
                  locationName: nameCtrl.text.trim(),
                  address: addrCtrl.text.trim().isEmpty ? null : addrCtrl.text.trim(),
                  parkingType: pType,
                  createdAt: now,
                  updatedAt: now,
                );
                await controller.saveLocation(loc);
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
      addrCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ParkingController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Management'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [Tab(text: 'Parking Sessions'), Tab(text: 'Saved Locations')],
        ),
      ),
      body: Column(
        children: [
          if (_tabCtrl.index == 0) ...[
            Obx(() {
              final s = controller.statistics;
              return SummaryStatStrip(
                margin: const EdgeInsets.fromLTRB(6, 8, 6, 4),
                items: [
                  SummaryStatItem(label: 'Sessions', value: '${s['totalSessions'] ?? 0}'),
                  SummaryStatItem(
                    label: 'Total Hours',
                    value: '${((s['totalMinutes'] as int? ?? 0) / 60).toStringAsFixed(1)}h',
                    valueColor: AppColors.adaptiveAccent(context),
                  ),
                  SummaryStatItem(
                    label: 'Total Cost',
                    value: Formatters.currency(s['totalCost'] as num? ?? 0),
                  ),
                ],
              );
            }),
            Obx(() {
              final vehicles = controller.activeVehicles;
              final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                  ? controller.selectedVehicleFilter.value
                  : 'all';
              return SearchFilterBar(
                controller: _searchCtrl,
                hintText: 'Search location, address...',
                searchQuery: controller.searchQuery.value,
                onChanged: controller.onSearchChanged,
                onClear: () {
                  _searchCtrl.clear();
                  controller.onSearchChanged('');
                },
                trailingFilter: CompactDropdownPill<String>(
                  value: currentValue,
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('All Cars')),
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
              );
            }),
          ],
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.sessions.isEmpty) {
                    final hasFilters = controller.searchQuery.value.isNotEmpty ||
                        controller.selectedVehicleFilter.value != 'all' ||
                        controller.selectedTypeFilter.value != 'all';
                    return EmptyStateWidget(
                      icon: Icons.local_parking_outlined,
                      title: hasFilters ? 'No Matching Sessions' : 'No Parking Sessions',
                      message: hasFilters
                          ? 'Try clearing your search or vehicle filter.'
                          : 'Track active and completed parking sessions, durations, and costs.',
                      actionText: hasFilters ? 'Clear Filters' : 'Add Parking Session',
                      onAction: () {
                        if (hasFilters) {
                          _searchCtrl.clear();
                          controller.clearFilters();
                        } else {
                          Get.toNamed(AppRoutes.addParkingSession);
                        }
                      },
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 92),
                    itemCount: controller.sessions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final s = controller.sessions[idx];
                      final isActive = s.status == 'Active';
                      final statusColor = isActive ? AppColors.success : AppColors.accent;
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.addParkingSession, arguments: s),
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
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.local_parking_rounded, color: statusColor, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.locationName,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${controller.getVehicleName(s.vehicleId)} • ${s.parkingType}',
                                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (isActive)
                                  FilledButton.tonal(
                                    onPressed: () => _showEndSessionDialog(controller, s),
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('End Session', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                                  )
                                else
                                  Text(
                                    Formatters.currency(s.cost),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.adaptiveTextPrimary(ctx),
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${Formatters.dateFromString(s.startDate)} ${s.startTime}${!isActive ? ' • ${s.durationFormatted}' : ''}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.adaptiveTextSecondary(ctx),
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    ConfirmationDialog.show(
                                      title: 'Delete Session',
                                      message: 'Delete parking at "${s.locationName}"?',
                                      confirmText: 'Delete',
                                      isDestructive: true,
                                      onConfirm: () => controller.deleteSession(s.id),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
                Obx(() {
                  if (controller.locations.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.place_outlined,
                      title: 'No Saved Locations',
                      message: 'Save frequent parking garages, lots, and street spots for quick entry.',
                      actionText: 'Add Location',
                      onAction: () => _showAddLocationDialog(controller),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(6, 10, 6, 92),
                    itemCount: controller.locations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final loc = controller.locations[idx];
                      return CustomCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.place_rounded, color: AppColors.accent, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(loc.locationName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${loc.parkingType}${loc.address != null ? ' • ${loc.address}' : ''}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                              onPressed: () {
                                ConfirmationDialog.show(
                                  title: 'Delete Location',
                                  message: 'Remove saved location "${loc.locationName}"?',
                                  confirmText: 'Delete',
                                  isDestructive: true,
                                  onConfirm: () => controller.deleteLocation(loc.id),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_parking_fab',
        onPressed: () {
          if (_tabCtrl.index == 0) {
            Get.toNamed(AppRoutes.addParkingSession);
          } else {
            _showAddLocationDialog(controller);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_tabCtrl.index == 0 ? 'Add Session' : 'Add Location'),
      ),
    );
  }
}
