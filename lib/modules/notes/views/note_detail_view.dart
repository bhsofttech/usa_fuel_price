import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/note_controller.dart';

class NoteDetailView extends StatefulWidget {
  const NoteDetailView({super.key});

  @override
  State<NoteDetailView> createState() => _NoteDetailViewState();
}

class _NoteDetailViewState extends State<NoteDetailView> {
  final NoteController _controller = Get.find<NoteController>();
  late String _noteId;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    _noteId = arg is String ? arg : '';
    if (_noteId.isNotEmpty) {
      _controller.loadNoteDetails(_noteId);
    } else {
      _controller.selectedNote.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Note',
            onPressed: () {
              final n = _controller.selectedNote.value;
              if (n != null) {
                Get.toNamed(AppRoutes.addNote, arguments: n)?.then((_) {
                  _controller.loadNoteDetails(_noteId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Note',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final n = _controller.selectedNote.value;
        if (n == null) {
          return EmptyStateWidget(
            icon: Icons.note_alt_outlined,
            title: 'Note Not Found',
            message: 'This note could not be loaded or may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(n.vehicleId);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: n.title,
              subtitle: '$vehicleName • ${Formatters.dateString(n.noteDate)}',
              primaryLabel: 'Category',
              primaryValue: n.category,
              icon: Icons.note_alt_rounded,
              badges: [
                StatusPill(
                  label: n.category,
                  color: const Color(0xFFC4B5FD),
                  compact: true,
                ),
                if (n.odometer != null)
                  StatusPill(
                    label: Formatters.distance(n.odometer!),
                    color: const Color(0xFF38BDF8),
                    compact: true,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Content',
              icon: Icons.article_outlined,
              iconColor: AppColors.insurance,
              children: [
                Text(
                  n.description,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.adaptiveTextPrimary(context),
                    height: 1.5,
                  ),
                ),
                if (n.tagList.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: n.tagList.map((tag) {
                      return StatusPill(
                        label: '#$tag',
                        color: AppColors.adaptiveAccent(context),
                        compact: true,
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            if (n.photoList.isNotEmpty) ...[
              DetailSectionCard(
                title: 'Photos (${n.photoList.length})',
                icon: Icons.photo_library_outlined,
                trailing: Text(
                  'Tap to zoom',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                ),
                children: [
                  ...n.photoList.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final path = entry.value;
                    final file = File(path);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () {
                          if (file.existsSync()) {
                            showFullScreenImagePreview(
                              context,
                              file,
                              title: '${n.title} (${idx + 1}/${n.photoList.length})',
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            file,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              color: AppColors.adaptiveSurfaceVariant(context),
                              child: Text(
                                'Photo not accessible',
                                style: TextStyle(color: AppColors.adaptiveTextSecondary(context)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (n.additionalNotes != null && n.additionalNotes!.isNotEmpty)
              DetailSectionCard(
                title: 'Additional Remarks',
                icon: Icons.notes_rounded,
                children: [
                  Text(
                    n.additionalNotes!,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
          ],
        );
      }),
    );
  }

  void _confirmDelete(BuildContext context) {
    if (_noteId.isEmpty) return;
    ConfirmationDialog.show(
      title: 'Delete Vehicle Note',
      message: 'Are you sure you want to delete this note?',
      confirmText: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
      onConfirm: () async {
        await _controller.deleteNote(_noteId);
        if (mounted) Get.back();
      },
    );
  }
}
