import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/app_preferences_controller.dart';

class AppPreferencesView extends StatelessWidget {
  const AppPreferencesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AppPreferencesController>()
        ? Get.find<AppPreferencesController>()
        : Get.put(AppPreferencesController());

    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final s = controller.settings.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            FormSectionCard(
              title: 'Appearance & Units',
              subtitle: 'Theme, currency, measurement and date formatting',
              icon: Icons.tune_rounded,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey('theme_${s.themeMode}'),
                  initialValue: s.themeMode,
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(labelText: 'Theme Mode'),
                  items: AppConstants.themeModes
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.updateSettings(s.copyWith(themeMode: v));
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('curr_${s.currencySymbol}'),
                  initialValue: s.currencySymbol,
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: const [
                    DropdownMenuItem(value: '\$', child: Text('\$ (USD)')),
                    DropdownMenuItem(value: '€', child: Text('€ (EUR)')),
                    DropdownMenuItem(value: '£', child: Text('£ (GBP)')),
                    DropdownMenuItem(value: '₹', child: Text('₹ (INR)')),
                    DropdownMenuItem(value: 'C\$', child: Text('C\$ (CAD)')),
                    DropdownMenuItem(value: 'A\$', child: Text('A\$ (AUD)')),
                  ],
                  onChanged: (v) {
                    if (v != null) controller.updateSettings(s.copyWith(currencySymbol: v));
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('date_${s.dateFormat}'),
                  initialValue: AppConstants.dateFormats.contains(s.dateFormat)
                      ? s.dateFormat
                      : AppConstants.dateFormats.first,
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(labelText: 'Date Format'),
                  items: AppConstants.dateFormats
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.updateSettings(s.copyWith(dateFormat: v));
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('time_${s.timeFormat}'),
                  initialValue: (s.timeFormat == '24h' || s.timeFormat == '12h') ? s.timeFormat : '12h',
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(labelText: 'Time Format'),
                  items: const [
                    DropdownMenuItem(value: '12h', child: Text('12-Hour (AM / PM)')),
                    DropdownMenuItem(value: '24h', child: Text('24-Hour')),
                  ],
                  onChanged: (v) {
                    if (v != null) controller.updateSettings(s.copyWith(timeFormat: v));
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('dist_${s.distanceUnit}'),
                        initialValue: s.distanceUnit,
                        dropdownColor: AppColors.adaptiveSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        decoration: const InputDecoration(labelText: 'Distance Unit'),
                        items: const [
                          DropdownMenuItem(value: 'mi', child: Text('Miles (mi)')),
                          DropdownMenuItem(value: 'km', child: Text('Kilometers (km)')),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.updateSettings(s.copyWith(distanceUnit: v));
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('econ_${s.fuelEconomyUnit}'),
                        initialValue: s.fuelEconomyUnit,
                        dropdownColor: AppColors.adaptiveSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        decoration: const InputDecoration(labelText: 'Economy Unit'),
                        items: const [
                          DropdownMenuItem(value: 'MPG', child: Text('MPG')),
                          DropdownMenuItem(value: 'KM/L', child: Text('KM/L')),
                          DropdownMenuItem(value: 'L/100KM', child: Text('L/100KM')),
                          DropdownMenuItem(value: 'mi/kWh', child: Text('mi/kWh (EV)')),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.updateSettings(s.copyWith(fuelEconomyUnit: v));
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('fuelUnit_${s.fuelUnit}'),
                  initialValue: AppConstants.fuelUnits.contains(s.fuelUnit)
                      ? s.fuelUnit
                      : AppConstants.fuelUnits.first,
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(labelText: 'Default Fuel Unit'),
                  items: AppConstants.fuelUnits
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.updateSettings(s.copyWith(fuelUnit: v));
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('irs_${s.irsBusinessRate}'),
                  initialValue: const [0.67, 0.70, 0.725].contains(s.irsBusinessRate)
                      ? s.irsBusinessRate.toString()
                      : '0.70',
                  dropdownColor: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(14),
                  decoration: const InputDecoration(
                    labelText: 'IRS Business Mileage Rate',
                    helperText: 'Used to estimate tax deductions on Business trips',
                  ),
                  items: const [
                    DropdownMenuItem(value: '0.67', child: Text('\$0.67 / mi (2024 IRS Rate)')),
                    DropdownMenuItem(value: '0.70', child: Text('\$0.70 / mi (2025 IRS Rate)')),
                    DropdownMenuItem(value: '0.725', child: Text('\$0.725 / mi (2026 IRS Rate)')),
                  ],
                  onChanged: (v) {
                    final parsed = double.tryParse(v ?? '');
                    if (parsed != null) {
                      controller.updateSettings(s.copyWith(irsBusinessRate: parsed));
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Notifications & Alerts',
              subtitle: 'Local reminder alerts and threshold warnings',
              icon: Icons.notifications_active_rounded,
              iconColor: AppColors.warning,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Enable Local Notifications',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  value: s.notificationsEnabled,
                  onChanged: (v) => controller.updateSettings(s.copyWith(notificationsEnabled: v)),
                ),
                if (s.notificationsEnabled) ...[
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Maintenance Reminders', style: TextStyle(fontSize: 14)),
                    value: s.maintReminders,
                    onChanged: (v) => controller.updateSettings(s.copyWith(maintReminders: v)),
                  ),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Insurance & Registration', style: TextStyle(fontSize: 14)),
                    value: s.insuranceReminders,
                    onChanged: (v) => controller.updateSettings(
                      s.copyWith(insuranceReminders: v, regReminders: v),
                    ),
                  ),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Loans & Leases', style: TextStyle(fontSize: 14)),
                    value: s.loanReminders,
                    onChanged: (v) => controller.updateSettings(
                      s.copyWith(loanReminders: v, leaseReminders: v),
                    ),
                  ),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Budget Threshold Alerts', style: TextStyle(fontSize: 14)),
                    value: s.budgetAlerts,
                    onChanged: (v) => controller.updateSettings(s.copyWith(budgetAlerts: v)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.shield_rounded, color: AppColors.success, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '100% Offline Privacy',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.adaptiveTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All vehicle records, receipts, and backups stay strictly on your device in local SQLite storage with zero cloud accounts or tracking.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.adaptiveTextSecondary(context),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
