class BackupHistoryModel {
  final String id;
  final String fileName;
  final String filePath;
  final int fileSizeBytes;
  final int recordCount;
  final String backupType; // Manual, Safety
  final String createdAt;

  const BackupHistoryModel({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSizeBytes,
    required this.recordCount,
    this.backupType = 'Manual',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'file_name': fileName,
      'file_path': filePath,
      'file_size_bytes': fileSizeBytes,
      'record_count': recordCount,
      'backup_type': backupType,
      'created_at': createdAt,
    };
  }

  factory BackupHistoryModel.fromMap(Map<String, dynamic> map) {
    return BackupHistoryModel(
      id: map['id'] as String,
      fileName: map['file_name'] as String,
      filePath: map['file_path'] as String,
      fileSizeBytes: (map['file_size_bytes'] as num?)?.toInt() ?? 0,
      recordCount: (map['record_count'] as num?)?.toInt() ?? 0,
      backupType: (map['backup_type'] as String?) ?? 'Manual',
      createdAt: map['created_at'] as String,
    );
  }
}

class ImportHistoryModel {
  final String id;
  final String fileName;
  final String targetModule;
  final int importedCount;
  final int skippedCount;
  final String createdAt;

  const ImportHistoryModel({
    required this.id,
    required this.fileName,
    required this.targetModule,
    required this.importedCount,
    required this.skippedCount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'file_name': fileName,
      'target_module': targetModule,
      'imported_count': importedCount,
      'skipped_count': skippedCount,
      'created_at': createdAt,
    };
  }

  factory ImportHistoryModel.fromMap(Map<String, dynamic> map) {
    return ImportHistoryModel(
      id: map['id'] as String,
      fileName: map['file_name'] as String,
      targetModule: map['target_module'] as String,
      importedCount: (map['imported_count'] as num?)?.toInt() ?? 0,
      skippedCount: (map['skipped_count'] as num?)?.toInt() ?? 0,
      createdAt: map['created_at'] as String,
    );
  }
}
