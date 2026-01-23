import 'package:flutter_test/flutter_test.dart';
import 'package:finanzas_app/services/database_service.dart';
import 'package:finanzas_app/repositories/category_repository.dart';
import 'package:finanzas_app/repositories/payment_method_repository.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';
import 'package:finanzas_app/repositories/loan_repository.dart';
import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/models/transaction.dart' as app;
import 'package:finanzas_app/models/loan.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('Database Tests', () {
    setUpAll(() {
      // Inicializar sqflite para testing
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      // Reinicializar la base de datos para cada test
      await DatabaseService.initialize();
    });

    group('Category Repository Tests', () {
      test('should create and retrieve categories', () async {
        final category = Category(
          nombre: 'Test Alimentación',
          icono: '🍕',
          color: '#FF5722',
        );

        final categoryId = await CategoryRepository.create(category);
        expect(categoryId, isNotNull);

        final categories = await CategoryRepository.getAll();
        expect(categories.any((c) => c.nombre == 'Test Alimentación'), isTrue);
      });

      test('should update category', () async {
        final category = Category(
          nombre: 'Test Original',
          icono: '🍕',
          color: '#FF5722',
        );

        final categoryId = await CategoryRepository.create(category);
        final createdCategory = await CategoryRepository.getById(categoryId);
        expect(createdCategory, isNotNull);
        
        createdCategory!.nombre = 'Test Actualizado';
        await CategoryRepository.update(createdCategory);
        
        final updated = await CategoryRepository.getById(categoryId);
        expect(updated!.nombre, equals('Test Actualizado'));
      });

      test('should delete category', () async {
        final category = Category(
          nombre: 'Test Borrar',
          icono: '🍕',
          color: '#FF5722',
        );

        final categoryId = await CategoryRepository.create(category);
        await CategoryRepository.delete(categoryId);
        
        final categories = await CategoryRepository.getAll();
        expect(categories.any((c) => c.id == categoryId), isFalse);
      });
    });

    group('Payment Method Repository Tests', () {
      test('should create and retrieve payment methods', () async {
        final paymentMethod = PaymentMethod(
          nombre: 'Test Tarjeta',
          tipo: 'Tarjeta',
          icono: '💳',
          color: '#2196F3',
        );

        final paymentMethodId = await PaymentMethodRepository.create(paymentMethod);
        expect(paymentMethodId, isNotNull);

        final paymentMethods = await PaymentMethodRepository.getAll();
        expect(paymentMethods.any((p) => p.nombre == 'Test Tarjeta'), isTrue);
      });
    });

    group('Transaction Repository Tests', () {
      test('should create and retrieve transactions', () async {
        // Crear categoría y método de pago primero
        final categoryId = await CategoryRepository.create(Category(
          nombre: 'Test Cat',
          icono: '🍕',
          color: '#FF5722',
        ));

        final paymentMethodId = await PaymentMethodRepository.create(PaymentMethod(
          nombre: 'Test Payment',
          tipo: 'Efectivo',
          icono: '💵',
          color: '#4CAF50',
        ));

        final transaction = app.Transaction(
          monto: 50000,
          descripcion: 'Test transaction',
          fecha: DateTime.now(),
          tipo: 'Egreso',
          categoryId: categoryId,
          paymentMethodId: paymentMethodId,
        );

        final transactionId = await TransactionRepository.create(transaction);
        expect(transactionId, isNotNull);

        final transactions = await TransactionRepository.getAll();
        expect(transactions.any((t) => t.descripcion == 'Test transaction'), isTrue);
      });

      test('should calculate monthly expense total', () async {
        // Crear datos de prueba
        final categoryId = await CategoryRepository.create(Category(
          nombre: 'Test Cat',
          icono: '🍕',
          color: '#FF5722',
        ));

        final paymentMethodId = await PaymentMethodRepository.create(PaymentMethod(
          nombre: 'Test Payment',
          tipo: 'Efectivo',
          icono: '💵',
          color: '#4CAF50',
        ));

        // Crear transacciones del mes actual
        final now = DateTime.now();
        await TransactionRepository.create(app.Transaction(
          monto: 25000,
          descripcion: 'Gasto 1',
          fecha: DateTime(now.year, now.month, 5),
          tipo: 'Egreso',
          categoryId: categoryId,
          paymentMethodId: paymentMethodId,
        ));

        await TransactionRepository.create(app.Transaction(
          monto: 35000,
          descripcion: 'Gasto 2',
          fecha: DateTime(now.year, now.month, 15),
          tipo: 'Egreso',
          categoryId: categoryId,
          paymentMethodId: paymentMethodId,
        ));

        final startOfMonth = DateTime(now.year, now.month, 1);
        final endOfMonth = DateTime(now.year, now.month + 1, 0);

        final total = await TransactionRepository.getMonthlyExpenseTotal(
          startDate: startOfMonth,
          endDate: endOfMonth,
        );

        expect(total, equals(60000));
      });
    });

    group('Loan Repository Tests', () {
      test('should create and retrieve loans', () async {
        final loan = Loan(
          concepto: 'Test loan',
          montoTotal: 100000,
          montoRestante: 100000,
          tasaInteres: 5.0,
          fechaInicio: DateTime.now(),
          fechaVencimiento: DateTime.now().add(const Duration(days: 365)),
          tipo: 'Préstamo',
          estado: 'Activo',
          createdAt: DateTime.now(),
        );

        final loanId = await LoanRepository.create(loan);
        expect(loanId, isNotNull);

        final loans = await LoanRepository.getAll();
        expect(loans.any((l) => l.concepto == 'Test loan'), isTrue);
      });

      test('should calculate loan statistics', () async {
        // Crear préstamos de prueba
        await LoanRepository.create(Loan(
          concepto: 'Préstamo pendiente 1',
          montoTotal: 100000,
          montoRestante: 50000,
          tasaInteres: 5.0,
          fechaInicio: DateTime.now(),
          fechaVencimiento: DateTime.now().add(const Duration(days: 365)),
          tipo: 'Préstamo',
          estado: 'pendiente',
          createdAt: DateTime.now(),
        ));

        await LoanRepository.create(Loan(
          concepto: 'Préstamo pagado',
          montoTotal: 80000,
          montoRestante: 0,
          tasaInteres: 4.0,
          fechaInicio: DateTime.now().subtract(const Duration(days: 365)),
          fechaVencimiento: DateTime.now().subtract(const Duration(days: 30)),
          tipo: 'Préstamo',
          estado: 'pagado',
          createdAt: DateTime.now().subtract(const Duration(days: 365)),
        ));

        final stats = await LoanRepository.getStatistics();
        
        expect(stats['totalPendingCount'], equals(1));
        expect(stats['totalPendingAmount'], equals(50000));
        expect(stats['totalPaidCount'], equals(1));
        expect(stats['totalPaidAmount'], equals(80000));
      });
    });
  });
}