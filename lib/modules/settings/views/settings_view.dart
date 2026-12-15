import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../core/widgets/section_header.dart';
import '../controllers/settings_controller.dart';

class _MenuEntry {
  final String section;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color lightBg;
  final String route;
  final bool refreshStats;

  const _MenuEntry({
    required this.section,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.lightBg,
    required this.route,
    this.refreshStats = false,
  });
}

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsController());
    controller.loadStats();

    final entries = <_MenuEntry>[
      // Care & Maintenance
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Maintenance & Services',
        subtitle: 'Log oil changes, inspections and regular services',
        icon: Icons.build_circle_rounded,
        color: AppColors.maintenance,
        lightBg: AppColors.maintenanceLight,
        route: AppRoutes.maintenanceList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Service Reminders',
        subtitle: 'Date and mileage maintenance alerts',
        icon: Icons.notifications_active_rounded,
        color: AppColors.warning,
        lightBg: AppColors.warningLight,
        route: AppRoutes.reminderList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Repairs & Diagnostics',
        subtitle: 'Component repairs and repeat-issue tracking',
        icon: Icons.handyman_rounded,
        color: AppColors.danger,
        lightBg: AppColors.errorLight,
        route: AppRoutes.repairList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Tires & Wheels',
        subtitle: 'Tire sets, rotations and replacements',
        icon: Icons.tire_repair_rounded,
        color: AppColors.fuel,
        lightBg: AppColors.fuelLight,
        route: AppRoutes.tireList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Battery Health',
        subtitle: 'Battery age, specs and warranty tracking',
        icon: Icons.battery_charging_full_rounded,
        color: const Color(0xFFEAB308),
        lightBg: AppColors.warningLight,
        route: AppRoutes.batteryList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Inspection Checklists',
        subtitle: 'Pre-trip, seasonal and routine condition checks',
        icon: Icons.fact_check_rounded,
        color: AppColors.success,
        lightBg: AppColors.successLight,
        route: AppRoutes.checklistList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Vehicle Notes',
        subtitle: 'Observations, tags and photos',
        icon: Icons.note_alt_rounded,
        color: AppColors.insurance,
        lightBg: AppColors.insuranceLight,
        route: AppRoutes.noteList,
      ),
      _MenuEntry(
        section: 'Care & Maintenance',
        title: 'Activity Timeline',
        subtitle: 'Chronological log of all vehicle events',
        icon: Icons.timeline_rounded,
        color: AppColors.accent,
        lightBg: AppColors.infoLight,
        route: AppRoutes.activityTimeline,
      ),

      // Documents, Coverage & Safety
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Insurance Policies',
        subtitle: 'Coverage details, premiums and renewals',
        icon: Icons.verified_user_rounded,
        color: AppColors.insurance,
        lightBg: AppColors.insuranceLight,
        route: AppRoutes.insuranceList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Registration & Documents',
        subtitle: 'Registrations, titles, permits and files',
        icon: Icons.folder_copy_rounded,
        color: AppColors.info,
        lightBg: AppColors.infoLight,
        route: AppRoutes.regDocList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Loans & Leases',
        subtitle: 'Financing balances, payments and lease limits',
        icon: Icons.account_balance_rounded,
        color: AppColors.tax,
        lightBg: AppColors.taxLight,
        route: AppRoutes.loanLeaseList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Warranties & Claims',
        subtitle: 'Warranty coverage and claim history',
        icon: Icons.gpp_good_rounded,
        color: AppColors.success,
        lightBg: AppColors.successLight,
        route: AppRoutes.warrantyList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Official Inspections',
        subtitle: 'State, emissions and safety certificates',
        icon: Icons.verified_rounded,
        color: AppColors.warning,
        lightBg: AppColors.warningLight,
        route: AppRoutes.officialInspectionList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Parts & Accessories',
        subtitle: 'Purchased parts, installations and replacements',
        icon: Icons.settings_input_component_rounded,
        color: AppColors.accent,
        lightBg: AppColors.infoLight,
        route: AppRoutes.partList,
      ),
      _MenuEntry(
        section: 'Documents, Coverage & Safety',
        title: 'Emergency & Roadside',
        subtitle: 'Emergency contacts, roadside plans and incidents',
        icon: Icons.emergency_rounded,
        color: AppColors.error,
        lightBg: AppColors.errorLight,
        route: AppRoutes.emergencyHub,
      ),

      // Driving, Budgets & Insights
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Trip Log',
        subtitle: 'Personal and business trips with distances',
        icon: Icons.route_rounded,
        color: AppColors.info,
        lightBg: AppColors.infoLight,
        route: AppRoutes.tripList,
      ),
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Parking Sessions',
        subtitle: 'Active timer, saved spots and parking costs',
        icon: Icons.local_parking_rounded,
        color: AppColors.accent,
        lightBg: AppColors.infoLight,
        route: AppRoutes.parkingList,
      ),
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Fuel Economy & Usage',
        subtitle: 'Efficiency trends, comparisons and usage stats',
        icon: Icons.analytics_rounded,
        color: AppColors.fuel,
        lightBg: AppColors.fuelLight,
        route: AppRoutes.analyticsHub,
      ),
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Expense Budgets & Alerts',
        subtitle: 'Monthly or category spending limits',
        icon: Icons.pie_chart_rounded,
        color: AppColors.warning,
        lightBg: AppColors.warningLight,
        route: AppRoutes.budgetList,
      ),
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Financial Reports & Forecast',
        subtitle: 'Cost breakdown, forecasts and PDF/CSV export',
        icon: Icons.assessment_rounded,
        color: AppColors.info,
        lightBg: AppColors.infoLight,
        route: AppRoutes.financialAnalytics,
      ),
      _MenuEntry(
        section: 'Driving, Budgets & Insights',
        title: 'Valuation & Resale',
        subtitle: 'Estimated market value and depreciation',
        icon: Icons.trending_up_rounded,
        color: AppColors.success,
        lightBg: AppColors.successLight,
        route: AppRoutes.valuationResale,
      ),

      // App Setup & Data
      _MenuEntry(
        section: 'App Settings & Data',
        title: 'Preferences',
        subtitle: 'Theme, currency, units, date format and alerts',
        icon: Icons.tune_rounded,
        color: AppColors.accent,
        lightBg: AppColors.infoLight,
        route: AppRoutes.appPreferences,
      ),
      _MenuEntry(
        section: 'App Settings & Data',
        title: 'Payment Methods',
        subtitle: 'Manage cards, cash and wallets',
        icon: Icons.credit_card_rounded,
        color: AppColors.accent,
        lightBg: AppColors.infoLight,
        route: AppRoutes.paymentMethods,
        refreshStats: true,
      ),
      _MenuEntry(
        section: 'App Settings & Data',
        title: 'Expense Categories',
        subtitle: 'Customize categories and colors',
        icon: Icons.category_rounded,
        color: AppColors.maintenance,
        lightBg: AppColors.maintenanceLight,
        route: AppRoutes.categoryManagement,
        refreshStats: true,
      ),
      _MenuEntry(
        section: 'App Settings & Data',
        title: 'Data Management & Backup',
        subtitle: 'JSON backup, restore, and CSV export',
        icon: Icons.backup_rounded,
        color: AppColors.success,
        lightBg: AppColors.successLight,
        route: AppRoutes.dataManagement,
        refreshStats: true,
      ),
    ];

    final filtered = _query.isEmpty
        ? entries
        : entries.where((e) {
            final q = _query.toLowerCase();
            return e.title.toLowerCase().contains(q) ||
                e.subtitle.toLowerCase().contains(q) ||
                e.section.toLowerCase().contains(q);
          }).toList();

    final sections = <String>[];
    for (final item in filtered) {
      if (!sections.contains(item.section)) sections.add(item.section);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('More & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 36),
        children: [
          SearchFilterBar(
            controller: _searchCtrl,
            hintText: 'Search tools or settings (e.g. tires, units)...',
            searchQuery: _query,
            padding: const EdgeInsets.only(bottom: 14),
            onChanged: (v) => setState(() => _query = v.trim()),
            onClear: () => setState(() => _query = ''),
          ),

          if (_query.isEmpty) ...[
            Row(
              children: [
                _buildShortcutChip(
                  context,
                  label: 'Preferences',
                  icon: Icons.tune_rounded,
                  color: AppColors.accent,
                  onTap: () => Get.toNamed(AppRoutes.appPreferences),
                ),
                const SizedBox(width: 8),
                _buildShortcutChip(
                  context,
                  label: 'Analytics',
                  icon: Icons.analytics_rounded,
                  color: AppColors.fuel,
                  onTap: () => Get.toNamed(AppRoutes.analyticsHub),
                ),
                const SizedBox(width: 8),
                _buildShortcutChip(
                  context,
                  label: 'Emergency',
                  icon: Icons.emergency_rounded,
                  color: AppColors.error,
                  onTap: () => Get.toNamed(AppRoutes.emergencyHub),
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],

          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 42, color: AppColors.adaptiveTextMuted(context)),
                    const SizedBox(height: 10),
                    Text(
                      'No matching tools or settings found.',
                      style: TextStyle(color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  ],
                ),
              ),
            ),

          for (final sec in sections) ...[
            SectionHeader(title: sec),
            const SizedBox(height: 6),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (int i = 0; i < filtered.where((e) => e.section == sec).length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 62,
                        color: AppColors.adaptiveBorderSoft(context),
                      ),
                    _buildTile(
                      context,
                      filtered.where((e) => e.section == sec).elementAt(i),
                      controller,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }

  Widget _buildShortcutChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: CustomCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        borderRadius: 14,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: color),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.adaptiveTextPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, _MenuEntry item, SettingsController controller) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.adaptiveTintBg(context, item.lightBg, item.color),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(item.icon, color: item.color, size: 20),
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.adaptiveTextPrimary(context),
        ),
      ),
      subtitle: Text(
        item.subtitle,
        style: TextStyle(
          fontSize: 12,
          color: AppColors.adaptiveTextSecondary(context),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: AppColors.adaptiveTextMuted(context),
      ),
      onTap: () async {
        await Get.toNamed(item.route);
        if (item.refreshStats) {
          controller.loadStats();
        }
      },
    );
  }
}
