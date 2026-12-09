import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/emergency_assistance_controller.dart';

class EmergencyHubView extends StatefulWidget {
  const EmergencyHubView({super.key});

  @override
  State<EmergencyHubView> createState() => _EmergencyHubViewState();
}

class _EmergencyHubViewState extends State<EmergencyHubView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copyPhoneNumber(String name, String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    AppFeedback.showInfo('$name ($phone) copied to clipboard', title: 'Phone Copied');
  }

  Color _accidentStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'Resolved':
      case 'Closed':
      case 'Settled':
        return AppColors.success;
      case 'Under Repair':
      case 'Claim Filed':
        return AppColors.warning;
      case 'Recorded':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EmergencyAssistanceController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency & Roadside'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Quick Access'),
            Tab(text: 'Contacts'),
            Tab(text: 'Roadside'),
            Tab(text: 'Accidents'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Emergency Quick Access
                Obx(() {
                  final veh = controller.selectedVehicleFilter.value != 'all'
                      ? controller.activeVehicles.firstWhereOrNull((v) => v.id == controller.selectedVehicleFilter.value)
                      : (controller.activeVehicles.firstWhereOrNull((v) => v.isDefault) ?? controller.activeVehicles.firstOrNull);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    children: [
                      if (veh != null)
                        DetailSectionCard(
                          title: 'Vehicle Identity',
                          icon: Icons.directions_car_rounded,
                          iconColor: AppColors.error,
                          children: [
                            DetailKeyValueRow(
                              label: 'Vehicle',
                              value: '${veh.name} (${veh.year} ${veh.make} ${veh.model})',
                              showDivider: true,
                            ),
                            DetailKeyValueRow(
                              label: 'Plate / State',
                              value: veh.formattedPlate,
                              boldValue: true,
                              showDivider: veh.vin != null && veh.vin!.isNotEmpty,
                            ),
                            if (veh.vin != null && veh.vin!.isNotEmpty)
                              DetailKeyValueRow(label: 'VIN', value: veh.vin!, boldValue: true),
                          ],
                        ),
                      const SizedBox(height: 12),
                      DetailSectionCard(
                        title: 'US Emergency Numbers',
                        icon: Icons.emergency_rounded,
                        iconColor: AppColors.error,
                        children: [
                          DetailKeyValueRow(
                            label: '911 — Police / Fire / EMS',
                            value: 'Immediate life/safety emergencies',
                            boldValue: true,
                            valueColor: AppColors.error,
                            showDivider: true,
                          ),
                          DetailKeyValueRow(
                            label: '511 — Highway & Traffic',
                            value: 'State DOT road conditions & closures',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DetailSectionCard(
                        title: 'Active Insurance',
                        icon: Icons.verified_user_rounded,
                        iconColor: AppColors.insurance,
                        trailing: TextButton(
                          onPressed: () => Get.toNamed(AppRoutes.insuranceList),
                          child: const Text('View All'),
                        ),
                        children: [
                          if (controller.quickInsurance.isEmpty)
                            Text(
                              'No active insurance policy recorded.',
                              style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(context)),
                            )
                          else
                            ...controller.quickInsurance.take(2).map((p) {
                              final phone = p.providerPhone ?? p.agentPhone;
                              return Container(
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
                                        color: AppColors.insurance.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.policy_outlined, color: AppColors.insurance, size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${p.providerName} (#${p.policyNumber})',
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                          ),
                                          Text(
                                            phone ?? 'No phone saved',
                                            style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (p.insuranceCardPath != null && File(p.insuranceCardPath!).existsSync())
                                      IconButton(
                                        icon: const Icon(Icons.badge_outlined, color: AppColors.insurance, size: 20),
                                        tooltip: 'View Insurance Card',
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: Text('${p.providerName} ID Card'),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text('Policy #: ${p.policyNumber}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  const SizedBox(height: 8),
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(10),
                                                    child: Image.file(File(p.insuranceCardPath!), fit: BoxFit.contain),
                                                  ),
                                                ],
                                              ),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    if (phone != null)
                                      IconButton(
                                        icon: const Icon(Icons.copy_rounded, color: AppColors.success, size: 20),
                                        tooltip: 'Copy phone number',
                                        onPressed: () => _copyPhoneNumber(p.providerName, phone),
                                      ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DetailSectionCard(
                        title: 'Roadside & Key Contacts',
                        icon: Icons.support_agent_rounded,
                        iconColor: AppColors.warning,
                        children: [
                          if (controller.plans.isEmpty && controller.contacts.isEmpty)
                            Text(
                              'No roadside plans or emergency contacts saved.',
                              style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(context)),
                            )
                          else ...[
                            ...controller.plans.take(2).map(
                                  (pl) => Container(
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
                                            color: AppColors.warning.withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.car_crash_outlined, color: AppColors.warning, size: 18),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${pl.providerName} (Roadside)',
                                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                              ),
                                              Text(
                                                '${pl.phoneNumber}${pl.membershipNumber != null ? ' • #${pl.membershipNumber}' : ''}',
                                                style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.copy_rounded, color: AppColors.success, size: 20),
                                          tooltip: 'Copy phone number',
                                          onPressed: () => _copyPhoneNumber(pl.providerName, pl.phoneNumber),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ...controller.contacts.take(5).map(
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
                                            color: AppColors.accent.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.contact_phone_outlined, color: AppColors.accent, size: 18),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${c.contactName} (${c.contactType})',
                                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                              ),
                                              Text(
                                                c.phoneNumber,
                                                style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.copy_rounded, color: AppColors.success, size: 20),
                                          tooltip: 'Copy phone number',
                                          onPressed: () => _copyPhoneNumber(c.contactName, c.phoneNumber),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Get.toNamed(AppRoutes.regDocList),
                                icon: const Icon(Icons.folder_copy_outlined, size: 18),
                                label: const Text('Documents'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Get.toNamed(AppRoutes.addAccident),
                                icon: const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.error),
                                label: const Text('Report Accident'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),

                // Tab 2: Emergency Contacts
                Obx(() {
                  if (controller.contacts.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.contact_phone_outlined,
                      title: 'No Emergency Contacts',
                      message: 'Save mechanics, towing services, insurance agents, and personal contacts.',
                      actionText: 'Add Contact',
                      onAction: () => Get.toNamed(AppRoutes.addEmergencyContact),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final c = controller.contacts[idx];
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.addEmergencyContact, arguments: c),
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
                              child: const Icon(Icons.contact_phone_rounded, color: AppColors.accent, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          c.contactName,
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (c.isFavorite) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.star_rounded, color: AppColors.warning, size: 16),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${c.contactType} • ${c.phoneNumber}',
                                    style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(ctx)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, color: AppColors.success, size: 20),
                              tooltip: 'Copy phone number',
                              onPressed: () => _copyPhoneNumber(c.contactName, c.phoneNumber),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                              onPressed: () {
                                ConfirmationDialog.show(
                                  title: 'Delete Contact',
                                  message: 'Delete "${c.contactName}"?',
                                  confirmText: 'Delete',
                                  isDestructive: true,
                                  onConfirm: () => controller.deleteContact(c.id),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),

                // Tab 3: Roadside Plans & Events
                Obx(() {
                  if (controller.plans.isEmpty && controller.events.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.support_agent_outlined,
                      title: 'No Roadside Assistance Data',
                      message: 'Add roadside assistance memberships and service events.',
                      actionText: 'Add Plan / Event',
                      onAction: () => Get.toNamed(AppRoutes.addRoadside),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    children: [
                      if (controller.plans.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Membership Plans',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        ),
                        ...controller.plans.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CustomCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.warning.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.support_agent_rounded, color: AppColors.warning, size: 21),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                p.providerName,
                                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            StatusPill(label: p.status, color: AppColors.success, compact: true),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${p.phoneNumber}${p.expiryDate != null ? ' • Exp ${Formatters.dateFromString(p.expiryDate)}' : ''}',
                                          style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(context)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                    onPressed: () {
                                      ConfirmationDialog.show(
                                        title: 'Delete Plan',
                                        message: 'Delete "${p.providerName}" roadside assistance plan?',
                                        confirmText: 'Delete',
                                        isDestructive: true,
                                        onConfirm: () => controller.deletePlan(p.id),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (controller.events.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Assistance Events',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        ),
                        ...controller.events.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CustomCard(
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
                                    child: const Icon(Icons.car_repair_rounded, color: AppColors.accent, size: 21),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${e.assistanceType} • ${e.providerName}',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${Formatters.dateFromString(e.assistanceDate)} • ${e.location} • ${Formatters.currency(e.serviceCost)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.adaptiveTextSecondary(context),
                                            fontFeatures: const [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                    onPressed: () {
                                      ConfirmationDialog.show(
                                        title: 'Delete Event',
                                        message: 'Delete this "${e.assistanceType}" event record?',
                                        confirmText: 'Delete',
                                        isDestructive: true,
                                        onConfirm: () => controller.deleteEvent(e.id),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                }),

                // Tab 4: Accidents
                Obx(() {
                  if (controller.accidents.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.warning_amber_outlined,
                      title: 'No Accident Records',
                      message: 'Record accident details, claims, police reports, photos, and related expenses.',
                      actionText: 'Record Accident',
                      onAction: () => Get.toNamed(AppRoutes.addAccident),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.accidents.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final acc = controller.accidents[idx];
                      final sc = _accidentStatusColor(ctx, acc.status);
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.accidentDetail, arguments: acc),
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
                                    color: sc.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.warning_amber_rounded, color: sc, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        acc.accidentType,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${controller.getVehicleName(acc.vehicleId)} • ${Formatters.dateFromString(acc.accidentDate)}',
                                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(label: acc.status, color: sc, compact: true),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 14, color: AppColors.adaptiveTextSecondary(ctx)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    acc.location,
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'emergency_hub_fab',
        onPressed: () {
          if (_tabController.index == 1) {
            Get.toNamed(AppRoutes.addEmergencyContact);
          } else if (_tabController.index == 2) {
            Get.toNamed(AppRoutes.addRoadside);
          } else if (_tabController.index == 3) {
            Get.toNamed(AppRoutes.addAccident);
          } else {
            Get.toNamed(AppRoutes.addEmergencyContact);
          }
        },
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tabController.index == 2
              ? 'Add Roadside'
              : (_tabController.index == 3 ? 'Report Accident' : 'Add Contact'),
        ),
      ),
    );
  }
}
