import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'finanzas_app.db';
  static const int _databaseVersion = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    String path = join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
    
    return _database!;
  }

  static Future<void> initialize() async {
    if (_database != null) return;

    String path = join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    // Crear tabla de categorías
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        icono TEXT NOT NULL,
        color TEXT NOT NULL,
        activa INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // Crear tabla de métodos de pago
    await db.execute('''
      CREATE TABLE payment_methods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        tipo TEXT NOT NULL,
        icono TEXT NOT NULL,
        color TEXT NOT NULL,
        activo INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // Crear tabla de transacciones
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        concepto TEXT NOT NULL,
        monto REAL NOT NULL,
        fecha TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        payment_method_id INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id),
        FOREIGN KEY (payment_method_id) REFERENCES payment_methods (id)
      )
    ''');

    // Crear tabla de préstamos
    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        concepto TEXT NOT NULL,
        monto_total REAL NOT NULL,
        monto_restante REAL NOT NULL,
        tasa_interes REAL NOT NULL,
        fecha_inicio TEXT NOT NULL,
        fecha_vencimiento TEXT NOT NULL,
        tipo TEXT NOT NULL,
        estado TEXT NOT NULL,
        notas TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Insertar datos de ejemplo solo si no hay datos existentes
    await _insertSampleDataIfEmpty(db);
  }

  static Future<void> _insertSampleDataIfEmpty(Database db) async {
    // Verificar si ya existen datos
    final categoryCount = await db.query('categories');
    final paymentMethodCount = await db.query('payment_methods');
    final transactionCount = await db.query('transactions');
    
    // Solo insertar datos de ejemplo si las tablas están vacías
    if (categoryCount.isEmpty && paymentMethodCount.isEmpty && transactionCount.isEmpty) {
      await _insertSampleData(db);
    }
  }

  static Future<void> _insertSampleData(Database db) async {
    // Categorías de ejemplo
    await db.insert('categories', {
      'nombre': 'Alimentación',
      'icono': '🍔',
      'color': '#FF5722',
      'activa': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'nombre': 'Transporte',
      'icono': '🚗',
      'color': '#2196F3',
      'activa': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'nombre': 'Entretenimiento',
      'icono': '🎬',
      'color': '#9C27B0',
      'activa': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'nombre': 'Salud',
      'icono': '⚕️',
      'color': '#4CAF50',
      'activa': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Métodos de pago de ejemplo
    await db.insert('payment_methods', {
      'nombre': 'Efectivo',
      'tipo': 'Efectivo',
      'icono': '💵',
      'color': '#4CAF50',
      'activo': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('payment_methods', {
      'nombre': 'Tarjeta de Débito',
      'tipo': 'Tarjeta',
      'icono': '💳',
      'color': '#FF9800',
      'activo': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('payment_methods', {
      'nombre': 'Transferencia',
      'tipo': 'Digital',
      'icono': '📱',
      'color': '#2196F3',
      'activo': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    // No insertar transacciones de ejemplo para evitar valores hardcodeados en el dashboard
    // Solo se proporcionan categorías y métodos de pago básicos para que el usuario pueda empezar
  }

  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // Método para limpiar todos los datos de la aplicación
  static Future<void> clearAllData() async {
    final db = await DatabaseService().database;
    
    // Eliminar todos los registros de todas las tablas
    await db.delete('transactions');
    await db.delete('loans');
    await db.delete('categories');
    await db.delete('payment_methods');
    
    // Reinsertar datos de ejemplo básicos
    await _insertSampleData(db);
  }

  // Método para obtener conteos de datos para mostrar al usuario
  static Future<Map<String, int>> getDataCounts() async {
    final db = await DatabaseService().database;
    
    final transactionsCount = await db.query('transactions');
    final loansCount = await db.query('loans');
    final categoriesCount = await db.query('categories');
    final paymentMethodsCount = await db.query('payment_methods');
    
    return {
      'transactions': transactionsCount.length,
      'loans': loansCount.length,
      'categories': categoriesCount.length,
      'paymentMethods': paymentMethodsCount.length,
    };
  }
}