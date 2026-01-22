import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/models/payment_method.dart';

class Transaction {
  int? id;
  final String concepto;
  final double monto;
  final DateTime fecha;
  final int categoryId;
  final int paymentMethodId;
  final String tipo; // 'Ingreso' o 'Egreso'
  final DateTime createdAt;
  
  // Relaciones opcionales (se cargan por separado)
  Category? category;
  PaymentMethod? paymentMethod;

  Transaction({
    this.id,
    required this.concepto,
    required this.monto,
    required this.fecha,
    required this.categoryId,
    required this.paymentMethodId,
    required this.tipo,
    DateTime? createdAt,
    this.category,
    this.paymentMethod,
  }) : createdAt = createdAt ?? DateTime.now();

  // Getter para compatibilidad con el código existente
  String get descripcion => concepto;

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      concepto: map['concepto'],
      monto: map['monto'].toDouble(),
      fecha: DateTime.parse(map['fecha']),
      categoryId: map['category_id'],
      paymentMethodId: map['payment_method_id'],
      tipo: map['tipo'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'concepto': concepto,
      'monto': monto,
      'fecha': fecha.toIso8601String(),
      'category_id': categoryId,
      'payment_method_id': paymentMethodId,
      'tipo': tipo,
      'created_at': createdAt.toIso8601String(),
    };
  }
}