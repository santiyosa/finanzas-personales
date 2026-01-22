import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/repositories/category_repository.dart';

// Provider para obtener todas las categorías (incluye inactivas)
final allCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  return await CategoryRepository.getAll();
});

// Provider para obtener solo categorías activas
final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  return await CategoryRepository.getAllActive();
});

// Provider para manejar operaciones CRUD de categorías
final categoryNotifierProvider = StateNotifierProvider<CategoryNotifier, AsyncValue<List<Category>>>((ref) {
  return CategoryNotifier();
});

class CategoryNotifier extends StateNotifier<AsyncValue<List<Category>>> {
  CategoryNotifier() : super(const AsyncValue.loading()) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = const AsyncValue.loading();
    try {
      final categories = await CategoryRepository.getAll();
      state = AsyncValue.data(categories);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> createCategory({
    required String nombre,
    required String color,
    required String icono,
  }) async {
    try {
      await CategoryRepository.create(Category(
        nombre: nombre,
        color: color,
        icono: icono,
      ));
      await loadCategories(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updateCategory({
    required int id,
    String? nombre,
    String? color,
    String? icono,
  }) async {
    try {
      // Obtener categoría actual para mantener valores existentes
      final existingCategory = state.value?.firstWhere((cat) => cat.id == id);
      if (existingCategory != null) {
        await CategoryRepository.update(Category(
          id: id,
          nombre: nombre ?? existingCategory.nombre,
          color: color ?? existingCategory.color,
          icono: icono ?? existingCategory.icono,
          activa: existingCategory.activa,
          createdAt: existingCategory.createdAt,
        ));
      }
      await loadCategories(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<void> toggleCategoryStatus(int id) async {
    try {
      final categories = state.value ?? [];
      final category = categories.firstWhere((cat) => cat.id == id);
      
      if (category.isActive) {
        await CategoryRepository.deactivate(id);
      } else {
        await CategoryRepository.activate(id);
      }
      
      await loadCategories(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> isCategoryBeingUsed(int categoryId) async {
    return await CategoryRepository.isBeingUsed(categoryId);
  }
}