import '../models/category.dart';
import '../services/database_service.dart';

class CategoryRepository {
  static Future<List<Category>> getAll() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      orderBy: 'nombre ASC',
    );

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  static Future<List<Category>> getAllActive() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'activa = ?',
      whereArgs: [1],
      orderBy: 'nombre ASC',
    );

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  static Future<Category?> getById(int id) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Category.fromMap(maps.first);
    }

    return null;
  }

  static Future<int> create(Category category) async {
    final db = await DatabaseService().database;
    
    return await db.insert(
      'categories',
      category.toMap(),
    );
  }

  static Future<int> update(Category category) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await DatabaseService().database;
    
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> activate(int id) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'categories',
      {'activa': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deactivate(int id) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'categories',
      {'activa': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<bool> isBeingUsed(int categoryId) async {
    final db = await DatabaseService().database;
    
    final result = await db.query(
      'transactions',
      where: 'categoria_id = ?',
      whereArgs: [categoryId],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}