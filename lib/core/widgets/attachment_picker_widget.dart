import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import '../../data/services/image_picker_service.dart';
import '../../data/services/storage_service.dart';
import '../constants/app_colors.dart';
import '../utils/app_feedback.dart';

void showFullScreenImagePreview(
  BuildContext context,
  File file, {
  String title = 'Attachment Preview',
}) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.adaptiveSurface(ctx),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 10),
            child: Row(
              children: [
                Icon(Icons.image_outlined, size: 18, color: AppColors.adaptiveAccent(ctx)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(ctx),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: AppColors.adaptiveTextSecondary(ctx)),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.7,
            ),
            child: InteractiveViewer(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(file, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class AttachmentPickerWidget extends StatelessWidget {
  final String label;
  final String? filePath;
  final String prefix;
  final ValueChanged<String?> onChanged;
  final bool allowManualFilePath;

  const AttachmentPickerWidget({
    super.key,
    required this.label,
    required this.filePath,
    required this.onChanged,
    this.prefix = 'doc',
    this.allowManualFilePath = true,
  });

  bool _isImage(String path) {
    final ext = p.extension(path).toLowerCase();
    return ext == '.jpg' || ext == '.jpeg' || ext == '.png' || ext == '.webp' || ext == '.gif';
  }

  Future<void> _pickManualFilePath(BuildContext context) async {
    final pathCtrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Attach Local PDF / Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the local file path to copy it safely into offline app storage.',
              style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(ctx)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pathCtrl,
              decoration: const InputDecoration(
                labelText: 'File Path',
                hintText: '/storage/emulated/0/Download/receipt.pdf',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, pathCtrl.text.trim()),
            child: const Text('Attach'),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      pathCtrl.dispose();
    });
    if (result != null && result.isNotEmpty) {
      final file = File(result);
      if (await file.exists()) {
        final saved = await StorageService.instance.saveDocumentLocally(result, prefix: prefix);
        onChanged(saved);
      } else {
        AppFeedback.showWarning('File was not found at that path.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = filePath != null && filePath!.isNotEmpty;
    final exists = hasFile && File(filePath!).existsSync();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.adaptiveTextSecondary(context),
          ),
        ),
        const SizedBox(height: 8),
        if (hasFile) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurfaceVariant(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.adaptiveBorder(context)),
            ),
            child: Row(
              children: [
                if (exists && _isImage(filePath!))
                  GestureDetector(
                    onTap: () => showFullScreenImagePreview(context, File(filePath!), title: label),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(filePath!),
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 32),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: exists
                          ? AppColors.adaptiveTintBg(context, AppColors.infoLight, AppColors.info)
                          : AppColors.adaptiveTintBg(context, AppColors.errorLight, AppColors.error),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      exists ? Icons.description_rounded : Icons.warning_amber_rounded,
                      color: exists ? AppColors.info : AppColors.error,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.basename(filePath!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        exists
                            ? '${(File(filePath!).lengthSync() / 1024).toStringAsFixed(1)} KB'
                            : 'File missing on device',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: exists ? AppColors.adaptiveTextSecondary(context) : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.error),
                  tooltip: 'Remove attachment',
                  onPressed: () => onChanged(null),
                ),
              ],
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurfaceVariant(context).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final path = await ImagePickerService.instance.pickAndSaveImage(context, prefix: prefix);
                    if (path != null) onChanged(path);
                  },
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text('Photo / Scan'),
                ),
                if (allowManualFilePath)
                  OutlinedButton.icon(
                    onPressed: () => _pickManualFilePath(context),
                    icon: const Icon(Icons.attach_file_rounded, size: 18),
                    label: const Text('Document Path'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class AttachmentPreviewTile extends StatelessWidget {
  final String title;
  final String? filePath;

  const AttachmentPreviewTile({
    super.key,
    required this.title,
    required this.filePath,
  });

  bool _isImage(String path) {
    final ext = p.extension(path).toLowerCase();
    return ext == '.jpg' || ext == '.jpeg' || ext == '.png' || ext == '.webp' || ext == '.gif';
  }

  @override
  Widget build(BuildContext context) {
    if (filePath == null || filePath!.isEmpty) return const SizedBox.shrink();
    final file = File(filePath!);
    final exists = file.existsSync();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.adaptiveTextSecondary(context),
          ),
        ),
        const SizedBox(height: 8),
        if (!exists)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveTintBg(context, AppColors.errorLight, AppColors.error),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Missing file: ${p.basename(filePath!)}',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.error),
                  ),
                ),
              ],
            ),
          )
        else if (_isImage(filePath!))
          GestureDetector(
            onTap: () => showFullScreenImagePreview(context, file, title: title),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    file,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Tap to zoom',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(p.basename(filePath!)),
                content: SelectableText(
                  'Stored locally at:\n${filePath!}\n\nSize: ${(file.lengthSync() / 1024).toStringAsFixed(1)} KB',
                  style: const TextStyle(fontSize: 13),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
                ],
              ),
            ),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.adaptiveSurfaceVariant(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.adaptiveBorder(context)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.error, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.basename(filePath!),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.adaptiveTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${(file.lengthSync() / 1024).toStringAsFixed(1)} KB • Tap for details',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.info_outline_rounded, size: 18, color: AppColors.adaptiveTextMuted(context)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
