import '../models/payment_method.dart';
import '../services/database_service.dart';

class PaymentMethodRepository {
  static Future<List<PaymentMethod>> getAll() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'payment_methods',
      orderBy: 'nombre ASC',
    );

    return List.generate(maps.length, (i) {
      return PaymentMethod.fromMap(maps[i]);
    });
  }

  static Future<List<PaymentMethod>> getAllActive() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'payment_methods',
      where: 'activo = ?',
      whereArgs: [1],
      orderBy: 'nombre ASC',
    );

    return List.generate(maps.length, (i) {
      return PaymentMethod.fromMap(maps[i]);
    });
  }

  static Future<PaymentMethod?> getById(int id) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'payment_methods',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return PaymentMethod.fromMap(maps.first);
    }

    return null;
  }

  static Future<int> create(PaymentMethod paymentMethod) async {
    final db = await DatabaseService().database;
    
    return await db.insert(
      'payment_methods',
      paymentMethod.toMap(),
    );
  }

  static Future<int> update(PaymentMethod paymentMethod) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'payment_methods',
      paymentMethod.toMap(),
      where: 'id = ?',
      whereArgs: [paymentMethod.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await DatabaseService().database;
    
    return await db.delete(
      'payment_methods',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> activate(int id) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'payment_methods',
      {'activo': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deactivate(int id) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'payment_methods',
      {'activo': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<bool> isBeingUsed(int paymentMethodId) async {
    final db = await DatabaseService().database;
    
    final result = await db.query(
      'transactions',
      where: 'metodo_pago_id = ?',
      whereArgs: [paymentMethodId],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}