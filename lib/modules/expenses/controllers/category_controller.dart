import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/expense_category_model.dart';
import '../../../data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository = CategoryRepository();

  final RxList<ExpenseCategoryModel> categories = <ExpenseCategoryModel>[].obs;
  final RxMap<String, double> categoryTotals = <String, double>{}.obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadCategoryTotals();
  }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;
      final list = await _repository.getAllCategories(searchQuery: searchQuery.value);
      categories.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategoryTotals({String? vehicleId}) async {
    try {
      final totals = await _repository.getCategoryWiseTotals(vehicleId: vehicleId);
      categoryTotals.assignAll(totals);
    } catch (e) {
      debugPrint('Error loading category totals: $e');
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadCategories();
  }

  Future<bool> isNameTaken(String name, {String? excludeId}) =>
      _repository.isCategoryNameTaken(name.trim(), excludeId: excludeId);

  Future<bool> addCategory({
    required String name,
    String? iconName,
    int? colorHex,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      AppFeedback.showWarning('Category name cannot be empty', title: 'Validation');
      return false;
    }

    try {
      final isTaken = await _repository.isCategoryNameTaken(cleanName);
      if (isTaken) {
        AppFeedback.showWarning('A category with this name already exists', title: 'Duplicate');
        return false;
      }

      final newCat = ExpenseCategoryModel(
        id: IdGenerator.generate('cat'),
        name: cleanName,
        iconName: iconName ?? 'category_outlined',
        colorHex: colorHex ?? 0xFF2563EB,
        isCustom: true,
        createdAt: DateTime.now().toIso8601String(),
      );

      await _repository.insertCategory(newCat);
      await loadCategories();
      await loadCategoryTotals();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Category "$cleanName" created');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to create category: $e');
      return false;
    }
  }

  Future<bool> updateCategory(
    ExpenseCategoryModel category, {
    required String newName,
    String? iconName,
    int? colorHex,
  }) async {
    final cleanName = newName.trim();
    if (cleanName.isEmpty) {
      AppFeedback.showWarning('Category name cannot be empty', title: 'Validation');
      return false;
    }

    try {
      final isTaken = await _repository.isCategoryNameTaken(cleanName, excludeId: category.id);
      if (isTaken) {
        AppFeedback.showWarning('A category with this name already exists', title: 'Duplicate');
        return false;
      }

      final updated = category.copyWith(
        name: cleanName,
        iconName: iconName ?? category.iconName,
        colorHex: colorHex ?? category.colorHex,
      );

      await _repository.updateCategory(updated);
      await loadCategories();
      await loadCategoryTotals();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Category updated');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to update category: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(ExpenseCategoryModel category) async {
    try {
      await _repository.deleteCategory(category.id);
      await loadCategories();
      await loadCategoryTotals();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Category "${category.name}" removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError(
        e.toString().replaceAll('Exception: ', ''),
        title: 'Cannot Delete',
      );
      return false;
    }
  }
}
