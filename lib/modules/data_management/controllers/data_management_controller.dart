import 'dart:io';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/backup_model.dart';
import '../../../data/repositories/backup_data_repository.dart';
import '../../settings/controllers/app_preferences_controller.dart';

class DataManagementController extends GetxController {
  final BackupDataRepository _repository = BackupDataRepository();

  final RxList<BackupHistoryModel> backups = <BackupHistoryModel>[].obs;
  final RxList<ImportHistoryModel> imports = <ImportHistoryModel>[].obs;
  final RxList<File> availableCsvFiles = <File>[].obs;
  final RxMap<String, dynamic> dbInfo = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      backups.assignAll(await _repository.getBackupHistory());
      imports.assignAll(await _repository.getImportHistory());
      availableCsvFiles.assignAll(await _repository.listExportCsvFiles());
      dbInfo.assignAll(await _repository.getDatabaseInfo());
    } catch (e) {
      AppFeedback.showError('Failed to load backup & storage data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createBackup() async {
    try {
      isLoading.value = true;
      final bkp = await _repository.createBackup();
      await loadAll();
      AppFeedback.showSuccess('Saved ${bkp.fileName}', title: 'Backup Created');
    } catch (e) {
      AppFeedback.showError('Backup failed: $e', title: 'Backup Error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> restoreBackup(BackupHistoryModel backup) async {
    try {
      isLoading.value = true;
      await _repository.restoreBackup(backup.filePath);
      await loadAll();
      await _refreshDependents(reloadPreferences: true);
      AppFeedback.showSuccess(
        'Database restored from ${backup.fileName}',
        title: 'Restored',
      );
    } catch (e) {
      AppFeedback.showError('$e', title: 'Restore Failed');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteBackup(BackupHistoryModel backup) async {
    try {
      isLoading.value = true;
      await _repository.deleteBackup(backup);
      await loadAll();
      AppFeedback.showSuccess('Backup deleted');
    } catch (e) {
      AppFeedback.showError('Failed to delete backup: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportTableCsv(String tableName) async {
    try {
      isLoading.value = true;
      final path = await _repository.exportTableCsv(tableName);
      availableCsvFiles.assignAll(await _repository.listExportCsvFiles());
      AppFeedback.showSuccess(
        'Saved ${p.basename(path)} to exports',
        title: 'CSV Exported',
      );
    } catch (e) {
      AppFeedback.showError('$e', title: 'Export Error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> importExpensesCsv(String filePath) async {
    try {
      isLoading.value = true;
      final res = await _repository.importExpensesFromCsv(filePath);
      await loadAll();
      await _refreshDependents();
      AppFeedback.showSuccess(
        'Imported ${res.importedCount} record(s), skipped ${res.skippedCount}',
        title: 'Import Complete',
      );
    } catch (e) {
      AppFeedback.showError('$e', title: 'Import Failed');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _refreshDependents({bool reloadPreferences = false}) async {
    if (reloadPreferences && Get.isRegistered<AppPreferencesController>()) {
      await Get.find<AppPreferencesController>().loadSettings();
    }
    await ControllerSync.onVehiclesChanged();
    ControllerSync.onRecordsChanged();
    ControllerSync.onCategoriesOrPaymentsChanged();
  }
}
