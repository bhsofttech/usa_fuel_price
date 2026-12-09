import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/models/vehicle_note_model.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class NoteController extends GetxController {
  final NoteRepository _repository = NoteRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleNoteModel> notes = <VehicleNoteModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final Rx<VehicleNoteModel?> selectedNote = Rx<VehicleNoteModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isDetailLoading = false.obs;

  // Filters
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedCategoryFilter = 'all'.obs;
  final RxString selectedTagFilter = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadNotes();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadNotes() async {
    try {
      isLoading.value = true;
      final vId = selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null;

      final list = await _repository.getNotes(
        vehicleId: vId,
        category: selectedCategoryFilter.value != 'all' ? selectedCategoryFilter.value : null,
        tag: selectedTagFilter.value.isNotEmpty ? selectedTagFilter.value : null,
        searchQuery: searchQuery.value,
      );
      notes.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load notes: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadNotes();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadNotes();
  }

  void onCategoryFilterChanged(String category) {
    selectedCategoryFilter.value = category;
    loadNotes();
  }

  void onTagFilterChanged(String tag) {
    selectedTagFilter.value = tag;
    loadNotes();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedCategoryFilter.value = 'all';
    selectedTagFilter.value = '';
    loadNotes();
  }

  Future<void> loadNoteDetails(String id) async {
    if (id.isEmpty) {
      selectedNote.value = null;
      return;
    }
    try {
      isDetailLoading.value = true;
      final n = await _repository.getNoteById(id);
      selectedNote.value = n;
    } catch (e) {
      selectedNote.value = null;
      AppFeedback.showError('Failed to load note details: $e');
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> saveNote({
    String? id,
    required String vehicleId,
    required String title,
    required String category,
    required String noteDate,
    double? odometer,
    required String description,
    String? photoPaths,
    String? tags,
    String? additionalNotes,
  }) async {
    try {
      final now = DateTime.now().toIso8601String();

      if (id == null) {
        final newNote = VehicleNoteModel(
          id: IdGenerator.generate('note'),
          vehicleId: vehicleId,
          title: title.trim(),
          category: category,
          noteDate: noteDate,
          odometer: odometer,
          description: description.trim(),
          photoPaths: photoPaths,
          tags: tags?.trim().isNotEmpty == true ? tags!.trim() : null,
          additionalNotes: additionalNotes?.trim().isNotEmpty == true ? additionalNotes!.trim() : null,
          createdAt: now,
          updatedAt: now,
        );

        await _repository.insertNote(newNote);
        AppFeedback.showSuccess('Vehicle note saved');
      } else {
        final existing = await _repository.getNoteById(id);
        if (existing == null) {
          AppFeedback.showError('Note not found');
          return false;
        }

        final updated = existing.copyWith(
          vehicleId: vehicleId,
          title: title.trim(),
          category: category,
          noteDate: noteDate,
          odometer: odometer,
          description: description.trim(),
          photoPaths: photoPaths,
          tags: tags?.trim().isNotEmpty == true ? tags!.trim() : null,
          additionalNotes: additionalNotes?.trim().isNotEmpty == true ? additionalNotes!.trim() : null,
          updatedAt: now,
        );

        await _repository.updateNote(updated);
        AppFeedback.showSuccess('Vehicle note updated');
      }

      await loadNotes();
      _refreshDependentControllers();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save note: $e');
      return false;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id);
      await loadNotes();
      _refreshDependentControllers();
      AppFeedback.showInfo('Note was removed', title: 'Deleted');
    } catch (e) {
      AppFeedback.showError('Failed to delete note: $e');
    }
  }

  void _refreshDependentControllers() {
    ControllerSync.onRecordsChanged();
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((veh) => veh.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
