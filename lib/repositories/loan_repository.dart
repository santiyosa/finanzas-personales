import '../models/loan.dart';
import '../services/database_service.dart';

class LoanRepository {
  static Future<List<Loan>> getAll() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'loans',
      orderBy: 'fecha_vencimiento ASC',
    );

    return List.generate(maps.length, (i) {
      return Loan.fromMap(maps[i]);
    });
  }

  static Future<List<Loan>> getPending() async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'loans',
      where: 'estado = ?',
      whereArgs: ['pendiente'],
      orderBy: 'fecha_vencimiento ASC',
    );

    return List.generate(maps.length, (i) {
      return Loan.fromMap(maps[i]);
    });
  }

  static Future<Loan?> getById(int id) async {
    final db = await DatabaseService().database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'loans',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Loan.fromMap(maps.first);
    }

    return null;
  }

  static Future<int> create(Loan loan) async {
    final db = await DatabaseService().database;
    
    return await db.insert(
      'loans',
      loan.toMap(),
    );
  }

  static Future<int> update(Loan loan) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'loans',
      loan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await DatabaseService().database;
    
    return await db.delete(
      'loans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> markAsPaid(int id) async {
    final db = await DatabaseService().database;
    
    return await db.update(
      'loans',
      {'estado': 'pagado', 'monto_restante': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<Map<String, dynamic>> getStatistics() async {
    final db = await DatabaseService().database;
    
    final pendingResult = await db.rawQuery('''
      SELECT COUNT(*) as count, SUM(monto_restante) as total
      FROM loans 
      WHERE estado = 'pendiente'
    ''');

    final paidResult = await db.rawQuery('''
      SELECT COUNT(*) as count, SUM(monto_total) as total
      FROM loans 
      WHERE estado = 'pagado'
    ''');

    return {
      'totalPendingCount': (pendingResult.first['count'] as int?) ?? 0,
      'totalPendingAmount': (pendingResult.first['total'] as num?)?.toDouble() ?? 0.0,
      'totalPaidCount': (paidResult.first['count'] as int?) ?? 0,
      'totalPaidAmount': (paidResult.first['total'] as num?)?.toDouble() ?? 0.0,
    };
  }
}