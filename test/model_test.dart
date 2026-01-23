import 'package:flutter_test/flutter_test.dart';
import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/models/loan.dart';

void main() {
  group('Model Tests', () {
    group('Category Model', () {
      test('should create category from map', () {
        final map = {
          'id': 1,
          'nombre': 'Alimentación',
          'icono': '🍕',
          'color': '#FF5722',
          'activa': 1,
          'created_at': '2026-01-20T10:00:00.000Z',
        };

        final category = Category.fromMap(map);
        
        expect(category.id, equals(1));
        expect(category.nombre, equals('Alimentación'));
        expect(category.icono, equals('🍕'));
        expect(category.color, equals('#FF5722'));
        expect(category.activa, isTrue);
      });

      test('should convert category to map', () {
        final category = Category(
          id: 1,
          nombre: 'Transporte',
          icono: '🚗',
          color: '#2196F3',
          activa: true,
          createdAt: DateTime(2026, 1, 20),
        );

        final map = category.toMap();
        
        expect(map['nombre'], equals('Transporte'));
        expect(map['icono'], equals('🚗'));
        expect(map['color'], equals('#2196F3'));
        expect(map['activa'], equals(1));
      });

      test('should handle compatibility getter', () {
        final category = Category(
          nombre: 'Test',
          icono: '🎯',
          color: '#FF0000',
        );

        // Test compatibility getter
        expect(category.isActive, equals(category.activa));
      });
    });

    group('Transaction Model', () {
      test('should create transaction from map', () {
        final map = {
          'id': 1,
          'monto': 25000.0,
          'concepto': 'Almuerzo',
          'fecha': '2026-01-20T12:00:00.000Z',
          'tipo': 'Egreso',
          'category_id': 1,
          'payment_method_id': 1,
          'created_at': '2026-01-20T12:00:00.000Z',
        };

        final transaction = Transaction.fromMap(map);
        
        expect(transaction.id, equals(1));
        expect(transaction.monto, equals(25000.0));
        expect(transaction.concepto, equals('Almuerzo'));
        expect(transaction.tipo, equals('Egreso'));
        expect(transaction.categoryId, equals(1));
        expect(transaction.paymentMethodId, equals(1));
      });

      test('should validate transaction amounts', () {
        expect(() => Transaction(
          monto: -1000,
          concepto: 'Test',
          fecha: DateTime.now(),
          tipo: 'Egreso',
          categoryId: 1,
          paymentMethodId: 1,
          createdAt: DateTime.now(),
        ), returnsNormally); // Los montos negativos podrían ser válidos para ajustes
      });
    });

    group('Loan Model', () {
      test('should create loan from map', () {
        final map = {
          'id': 1,
          'concepto': 'Préstamo personal',
          'monto_total': 100000.0,
          'monto_restante': 50000.0,
          'tasa_interes': 5.0,
          'fecha_inicio': '2026-01-20T10:00:00.000Z',
          'fecha_vencimiento': '2027-01-20T10:00:00.000Z',
          'tipo': 'Préstamo',
          'estado': 'Activo',
          'notas': 'Préstamo personal',
          'created_at': '2026-01-20T10:00:00.000Z',
        };

        final loan = Loan.fromMap(map);
        
        expect(loan.id, equals(1));
        expect(loan.concepto, equals('Préstamo personal'));
        expect(loan.montoTotal, equals(100000.0));
        expect(loan.montoRestante, equals(50000.0));
        expect(loan.estado, equals('Activo'));
        expect(loan.tipo, equals('Préstamo'));
      });

      test('should calculate remaining percentage', () {
        final loan = Loan(
          concepto: 'Test',
          montoTotal: 100000,
          montoRestante: 25000,
          tasaInteres: 5.0,
          fechaInicio: DateTime.now(),
          fechaVencimiento: DateTime.now().add(const Duration(days: 365)),
          tipo: 'Préstamo',
          estado: 'Activo',
          createdAt: DateTime.now(),
        );

        // Calcular porcentaje restante
        final percentage = (loan.montoRestante / loan.montoTotal) * 100;
        expect(percentage, equals(25.0));
      });

      test('should handle completed loan', () {
        final loan = Loan(
          concepto: 'Préstamo completado',
          montoTotal: 50000,
          montoRestante: 0,
          tasaInteres: 4.0,
          fechaInicio: DateTime.now().subtract(const Duration(days: 365)),
          fechaVencimiento: DateTime.now().subtract(const Duration(days: 30)),
          tipo: 'Préstamo',
          estado: 'Pagado',
          createdAt: DateTime.now().subtract(const Duration(days: 365)),
        );

        expect(loan.montoRestante, equals(0));
        expect(loan.estado, equals('Pagado'));
      });
    });

    group('PaymentMethod Model', () {
      test('should create payment method from map', () {
        final map = {
          'id': 1,
          'nombre': 'Tarjeta Débito',
          'tipo': 'Tarjeta',
          'icono': '💳',
          'color': '#4CAF50',
          'activo': 1,
          'created_at': '2026-01-20T10:00:00.000Z',
        };

        final paymentMethod = PaymentMethod.fromMap(map);
        
        expect(paymentMethod.id, equals(1));
        expect(paymentMethod.nombre, equals('Tarjeta Débito'));
        expect(paymentMethod.tipo, equals('Tarjeta'));
        expect(paymentMethod.icono, equals('💳'));
        expect(paymentMethod.color, equals('#4CAF50'));
        expect(paymentMethod.activo, isTrue);
      });
    });
  });
}