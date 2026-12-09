import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/note_controller.dart';
import '../widgets/note_card.dart';

class NoteListView extends StatefulWidget {
  const NoteListView({super.key});

  @override
  State<NoteListView> createState() => _NoteListViewState();
}

class _NoteListViewState extends State<NoteListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NoteController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Notes & Log'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.timeline_rounded, size: 20),
              tooltip: 'Activity Timeline',
              onPressed: () => Get.toNamed(AppRoutes.activityTimeline),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchController,
              hintText: 'Search notes, tags...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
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
          SizedBox(
            height: 44,
            child: Obx(() {
              final cats = ['all', ...AppConstants.vehicleNoteCategories];
              final selectedCategory = controller.selectedCategoryFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: cats.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final cat = cats[idx];
                  final isSel = selectedCategory == cat;
                  return ModernFilterPill(
                    label: cat == 'all' ? 'All Categories' : cat,
                    selected: isSel,
                    accentColor: AppColors.insurance,
                    onTap: () => controller.onCategoryFilterChanged(cat),
                  );
                },
              );
            }),
          ),
          Obx(() {
            final activeTag = controller.selectedTagFilter.value;
            if (activeTag.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  InputChip(
                    label: Text(
                      'Tag: #$activeTag',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    onDeleted: () => controller.onTagFilterChanged(''),
                    deleteIconColor: AppColors.adaptiveTextSecondary(context),
                  ),
                ],
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.notes.isEmpty) {
                final hasFilters = controller.searchQuery.value.isNotEmpty ||
                    controller.selectedVehicleFilter.value != 'all' ||
                    controller.selectedCategoryFilter.value != 'all' ||
                    controller.selectedTagFilter.value.isNotEmpty;
                return EmptyStateWidget(
                  icon: Icons.note_alt_outlined,
                  title: hasFilters ? 'No Matching Notes' : 'No Vehicle Notes',
                  message: hasFilters
                      ? 'Try clearing your search or filters to view all notes.'
                      : 'Keep track of modifications, road trips, driving observations, and DIY ideas.',
                  actionText: hasFilters ? 'Clear Filters' : 'Write a Note',
                  onAction: () {
                    if (hasFilters) {
                      _searchController.clear();
                      controller.clearFilters();
                    } else {
                      Get.toNamed(AppRoutes.addNote);
                    }
                  },
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                itemCount: controller.notes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (ctx, index) {
                  final note = controller.notes[index];
                  final vName = controller.getVehicleName(note.vehicleId);

                  return NoteCard(
                    note: note,
                    vehicleName: vName,
                    onTap: () => Get.toNamed(AppRoutes.noteDetail, arguments: note.id),
                    onTagTap: controller.onTagFilterChanged,
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_notes',
        onPressed: () => Get.toNamed(AppRoutes.addNote),
        backgroundColor: AppColors.insurance,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Note'),
      ),
    );
  }
}
