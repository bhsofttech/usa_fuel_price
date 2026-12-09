import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/data_management_controller.dart';

class DataManagementView extends StatefulWidget {
  const DataManagementView({super.key});

  @override
  State<DataManagementView> createState() => _DataManagementViewState();
}

class _DataManagementViewState extends State<DataManagementView> {
  late final DataManagementController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<DataManagementController>()
        ? Get.find<DataManagementController>()
        : Get.put(DataManagementController());
  }

  Future<void> _showImportCsvDialog() async {
    final selectedPath = await showDialog<String>(
      context: context,
      builder: (ctx) => _ImportCsvDialog(files: _controller.availableCsvFiles),
    );
    if (selectedPath != null && selectedPath.isNotEmpty) {
      await _controller.importExpensesCsv(selectedPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(title: const Text('Data Management & Backup')),
      body: Obx(() {
        final info = controller.dbInfo;
        final isBusy = controller.isLoading.value;
        final healthy = info['integrityOk'] == true;
        return RefreshIndicator(
          onRefresh: controller.loadAll,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              if (isBusy) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(),
                ),
                const SizedBox(height: 12),
              ],
              DetailSectionCard(
                title: 'Local Database Health & Storage',
                icon: Icons.storage_rounded,
                iconColor: AppColors.accent,
                trailing: StatusPill(
                  label: healthy ? 'Healthy' : 'Unknown',
                  color: healthy ? AppColors.success : AppColors.warning,
                  compact: true,
                ),
                children: [
                  DetailKeyValueRow(
                    label: 'Database Integrity',
                    value: healthy ? 'OK (Verified)' : 'Unknown',
                    valueColor: healthy ? AppColors.success : null,
                    boldValue: true,
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Core Records',
                    value: '${info['totalCoreRecords'] ?? 0}',
                    boldValue: true,
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Database Size',
                    value: '${(((info['dbSizeBytes'] as num?) ?? 0) / 1024).toStringAsFixed(1)} KB',
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Attachments Size',
                    value: '${(((info['mediaSizeBytes'] as num?) ?? 0) / 1024).toStringAsFixed(1)} KB',
                    showDivider: true,
                  ),
                  DetailKeyValueRow(
                    label: 'Backups Size',
                    value: '${(((info['backupSizeBytes'] as num?) ?? 0) / 1024).toStringAsFixed(1)} KB',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'Local Backups',
                icon: Icons.backup_rounded,
                iconColor: AppColors.success,
                trailing: FilledButton.tonalIcon(
                  onPressed: isBusy ? null : controller.createBackup,
                  icon: const Icon(Icons.backup_rounded, size: 16),
                  label: const Text('Create Backup'),
                ),
                children: [
                  if (controller.backups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No local backups created yet.',
                        style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(context)),
                      ),
                    )
                  else
                    ...controller.backups.map(
                      (b) => Container(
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
                                color: AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.folder_zip_outlined, color: AppColors.success, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.fileName,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${b.backupType} • ${(b.fileSizeBytes / 1024).toStringAsFixed(1)} KB • ${Formatters.dateFromString(b.createdAt)}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.adaptiveTextSecondary(context),
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.restore_rounded, color: AppColors.accent, size: 20),
                              tooltip: 'Restore Backup',
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      ConfirmationDialog.show(
                                        title: 'Restore Database Backup',
                                        message: 'Restoring will replace current data with "${b.fileName}". A safety backup will be created first.',
                                        confirmText: 'Restore',
                                        isDestructive: true,
                                        onConfirm: () => controller.restoreBackup(b),
                                      );
                                    },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                              tooltip: 'Delete Backup',
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      ConfirmationDialog.show(
                                        title: 'Delete Backup',
                                        message: 'Permanently delete backup file "${b.fileName}"?',
                                        confirmText: 'Delete',
                                        isDestructive: true,
                                        onConfirm: () => controller.deleteBackup(b),
                                      );
                                    },
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              DetailSectionCard(
                title: 'CSV Data Export & Import',
                icon: Icons.import_export_rounded,
                iconColor: AppColors.accentIndigo,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : () => controller.exportTableCsv(DatabaseTables.vehicles),
                        icon: const Icon(Icons.directions_car_outlined, size: 16),
                        label: const Text('Export Vehicles'),
                      ),
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : () => controller.exportTableCsv(DatabaseTables.expenses),
                        icon: const Icon(Icons.receipt_long_outlined, size: 16),
                        label: const Text('Export Expenses'),
                      ),
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : () => controller.exportTableCsv(DatabaseTables.fuelRecords),
                        icon: const Icon(Icons.local_gas_station_outlined, size: 16),
                        label: const Text('Export Fuel'),
                      ),
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : () => controller.exportTableCsv(DatabaseTables.maintenanceRecords),
                        icon: const Icon(Icons.build_outlined, size: 16),
                        label: const Text('Export Maintenance'),
                      ),
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : () => controller.exportTableCsv(DatabaseTables.vehicleTrips),
                        icon: const Icon(Icons.route_outlined, size: 16),
                        label: const Text('Export Trips'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isBusy ? null : _showImportCsvDialog,
                      icon: const Icon(Icons.file_upload_outlined, size: 18),
                      label: const Text('Import Expenses CSV'),
                    ),
                  ),
                ],
              ),
              if (controller.imports.isNotEmpty) ...[
                const SizedBox(height: 14),
                DetailSectionCard(
                  title: 'Recent CSV Imports',
                  icon: Icons.history_rounded,
                  iconColor: AppColors.accent,
                  children: [
                    ...controller.imports.take(10).map(
                          (imp) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveSurfaceVariant(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: const Icon(Icons.file_present_outlined, size: 18, color: AppColors.accent),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(imp.fileName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                      Text(
                                        '${imp.targetModule} • ${imp.importedCount} imported, ${imp.skippedCount} skipped • ${Formatters.dateFromString(imp.createdAt)}',
                                        style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _ImportCsvDialog extends StatefulWidget {
  final List<File> files;
  const _ImportCsvDialog({required this.files});

  @override
  State<_ImportCsvDialog> createState() => _ImportCsvDialogState();
}

class _ImportCsvDialogState extends State<_ImportCsvDialog> {
  final TextEditingController _pathCtrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _pathCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final val = _pathCtrl.text.trim();
    if (val.isEmpty) {
      setState(() => _errorText = 'Please select a file or enter a valid CSV path');
      return;
    }
    Navigator.pop(context, val);
  }

  @override
  Widget build(BuildContext context) {
    final secondaryColor = AppColors.adaptiveTextSecondary(context);
    return AlertDialog(
      title: const Text('Import Expenses CSV'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.files.isNotEmpty) ...[
              Text(
                'Exported CSV Files (tap to select)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: secondaryColor),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.files.length,
                  itemBuilder: (_, idx) {
                    final file = widget.files[idx];
                    final name = p.basename(file.path);
                    final isSelected = _pathCtrl.text.trim() == file.path;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isSelected ? Icons.check_circle : Icons.description_outlined,
                        size: 18,
                        color: isSelected ? AppColors.primary : secondaryColor,
                      ),
                      title: Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      onTap: () {
                        setState(() {
                          _pathCtrl.text = file.path;
                          _errorText = null;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _pathCtrl,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                labelText: 'Local CSV File Path',
                hintText: 'Columns: vehicle_id, title, expense_date, amount',
                errorText: _errorText,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Validate & Import'),
        ),
      ],
    );
  }
}
