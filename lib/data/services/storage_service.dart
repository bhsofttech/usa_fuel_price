import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../core/utils/id_generator.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  StorageService._init();

  Future<String> saveImageLocally(String sourcePath, {String prefix = 'img'}) async {
    final file = File(sourcePath);
    if (!await file.exists()) {
      return sourcePath;
    }

    final directory = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(directory.path, 'media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }

    final ext = p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final newFileName = '${IdGenerator.generate(prefix)}$ext';
    final targetPath = p.join(mediaDir.path, newFileName);

    await file.copy(targetPath);
    return targetPath;
  }

  Future<void> deleteLocalFile(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting local file: $e');
    }
  }

  Future<String> saveDocumentLocally(String sourcePath, {String prefix = 'doc'}) async {
    return saveImageLocally(sourcePath, prefix: prefix);
  }

  Future<bool> fileExists(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return false;
    try {
      return await File(filePath).exists();
    } catch (_) {
      return false;
    }
  }

  static Future<void> deleteFile(String? filePath) async {
    await instance.deleteLocalFile(filePath);
  }
}
