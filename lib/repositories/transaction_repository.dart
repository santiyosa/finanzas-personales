import '../models/transaction.dart';
import '../models/category.dart';
import '../models/payment_method.dart';
import '../services/database_service.dart';

class TransactionRepository {
  static Future<List<Transaction>> getAll() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, 
             c.nombre as category_nombre, c.icono as category_icono, c.color as category_color,
             p.nombre as payment_nombre, p.tipo as payment_tipo, p.icono as payment_icono, p.color as payment_color
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN payment_methods p ON t.payment_method_id = p.id
      ORDER BY t.fecha DESC
    ''');

    return List.generate(maps.length, (i) {
      final map = maps[i];
      final transaction = Transaction.fromMap(map);
      
      // Agregar información de categoría y método de pago
      if (map['category_nombre'] != null) {
        transaction.category = Category(
          id: transaction.categoryId,
          nombre: map['category_nombre']?.toString() ?? '',
          icono: map['category_icono']?.toString() ?? '',
          color: map['category_color']?.toString() ?? '',
        );
      }
      
      if (map['payment_nombre'] != null) {
        transaction.paymentMethod = PaymentMethod(
          id: transaction.paymentMethodId,
          nombre: map['payment_nombre']?.toString() ?? '',
          tipo: map['payment_tipo']?.toString() ?? 'Tarjeta',
          icono: map['payment_icono']?.toString() ?? '',
          color: map['payment_color']?.toString() ?? '',
        );
      }
      
      return transaction;
    });
  }

  static Future<List<Transaction>> getByDateRange(DateTime start, DateTime end) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, 
             c.nombre as category_nombre, c.icono as category_icono, c.color as category_color,
             p.nombre as payment_nombre, p.tipo as payment_tipo, p.icono as payment_icono, p.color as payment_color
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN payment_methods p ON t.payment_method_id = p.id
      WHERE t.fecha BETWEEN ? AND ?
      ORDER BY t.fecha DESC
    ''', [start.toIso8601String(), end.toIso8601String()]);

    return maps.map((map) {
      final transaction = Transaction.fromMap(map);
      
      if (map['category_nombre'] != null) {
        transaction.category = Category(
          id: transaction.categoryId,
          nombre: map['category_nombre']?.toString() ?? '',
          icono: map['category_icono']?.toString() ?? '',
          color: map['category_color']?.toString() ?? '',
        );
      }
      
      if (map['payment_nombre'] != null) {
        transaction.paymentMethod = PaymentMethod(
          id: transaction.paymentMethodId,
          nombre: map['payment_nombre']?.toString() ?? '',
          tipo: map['payment_tipo']?.toString() ?? 'Tarjeta',
          icono: map['payment_icono']?.toString() ?? '',
          color: map['payment_color']?.toString() ?? '',
        );
      }
      
      return transaction;
    }).toList();
  }

  static Future<List<Transaction>> getByCategory(int categoryId) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, 
             c.nombre as category_nombre, c.icono as category_icono, c.color as category_color,
             p.nombre as payment_nombre, p.tipo as payment_tipo, p.icono as payment_icono, p.color as payment_color
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN payment_methods p ON t.payment_method_id = p.id
      WHERE t.category_id = ?
      ORDER BY t.fecha DESC
    ''', [categoryId]);

    return List.generate(maps.length, (i) {
      final map = maps[i];
      final transaction = Transaction.fromMap(map);
      
      if (map['category_nombre'] != null) {
        transaction.category = Category(
          id: transaction.categoryId,
          nombre: map['category_nombre']?.toString() ?? '',
          icono: map['category_icono']?.toString() ?? '',
          color: map['category_color']?.toString() ?? '',
        );
      }
      
      if (map['payment_nombre'] != null) {
        transaction.paymentMethod = PaymentMethod(
          id: transaction.paymentMethodId,
          nombre: map['payment_nombre']?.toString() ?? '',
          tipo: map['payment_tipo']?.toString() ?? 'Tarjeta',
          icono: map['payment_icono']?.toString() ?? '',
          color: map['payment_color']?.toString() ?? '',
        );
      }
      
      return transaction;
    });
  }

  static Future<List<Transaction>> getByPaymentMethod(int paymentMethodId) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, 
             c.nombre as category_nombre, c.icono as category_icono, c.color as category_color,
             p.nombre as payment_nombre, p.tipo as payment_tipo, p.icono as payment_icono, p.color as payment_color
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN payment_methods p ON t.payment_method_id = p.id
      WHERE t.payment_method_id = ?
      ORDER BY t.fecha DESC
    ''', [paymentMethodId]);

    return List.generate(maps.length, (i) {
      final map = maps[i];
      final transaction = Transaction.fromMap(map);
      
      if (map['category_nombre'] != null) {
        transaction.category = Category(
          id: transaction.categoryId,
          nombre: map['category_nombre']?.toString() ?? '',
          icono: map['category_icono']?.toString() ?? '',
          color: map['category_color']?.toString() ?? '',
        );
      }
      
      if (map['payment_nombre'] != null) {
        transaction.paymentMethod = PaymentMethod(
          id: transaction.paymentMethodId,
          nombre: map['payment_nombre']?.toString() ?? '',
          tipo: map['payment_tipo']?.toString() ?? 'Tarjeta',
          icono: map['payment_icono']?.toString() ?? '',
          color: map['payment_color']?.toString() ?? '',
        );
      }
      
      return transaction;
    });
  }

  static Future<int> create(Transaction transaction) async {
    final db = await DatabaseService().database;
    
    return await db.insert(
      'transactions',
      transaction.toMap(),
    );
  }

  static Future<int> update(Transaction transaction) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await DatabaseService().database;
    
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<Map<String, double>> getTotalAmountByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await DatabaseService().database;
    
    final result = await db.rawQuery('''
      SELECT tipo, SUM(monto) as total 
      FROM transactions 
      WHERE fecha BETWEEN ? AND ?
      GROUP BY tipo
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    Map<String, double> totals = {
      'Ingreso': 0.0,
      'Egreso': 0.0,
    };

    for (final row in result) {
      final tipo = row['tipo'] as String;
      final total = (row['total'] as num).toDouble();
      totals[tipo] = total;
    }

    return totals;
  }

  // Nueva función para obtener solo el total de egresos del mes
  static Future<double> getMonthlyExpenseTotal({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await DatabaseService().database;
    
    final result = await db.rawQuery('''
      SELECT SUM(monto) as total 
      FROM transactions 
      WHERE fecha BETWEEN ? AND ? AND tipo = 'Egreso'
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  static Future<List<Transaction>> getCurrentMonthTransactions() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return await getByDateRange(startOfMonth, endOfMonth);
  }

  static Future<double> getCurrentMonthTotal() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    final totals = await getTotalAmountByDateRange(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
    
    return (totals['Egreso'] ?? 0.0) - (totals['Ingreso'] ?? 0.0);
  }

  static Future<Map<String, double>> getAmountsByCategory({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await DatabaseService().database;
    
    final result = await db.rawQuery('''
      SELECT c.nombre as category_name, SUM(t.monto) as total 
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.fecha BETWEEN ? AND ? AND t.tipo = 'Egreso'
      GROUP BY c.id, c.nombre
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    Map<String, double> amounts = {};

    for (final row in result) {
      final categoryName = (row['category_name'] as String?) ?? 'Sin categoría';
      final total = (row['total'] as num).toDouble();
      amounts[categoryName] = total;
    }

    return amounts;
  }
}