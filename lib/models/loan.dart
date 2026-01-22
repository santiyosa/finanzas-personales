enum LoanStatus { 
  pendiente, 
  pagado, 
  vencido 
}

class Loan {
  int? id;
  final String concepto;
  final double montoTotal;
  final double montoRestante;
  final double tasaInteres;
  final DateTime fechaInicio;
  final DateTime fechaVencimiento;
  final String tipo; // 'Préstamo' o 'Crédito'
  final String estado; // 'Activo', 'Pagado', 'Vencido'
  final String? notas;
  final DateTime createdAt;

  Loan({
    this.id,
    required this.concepto,
    required this.montoTotal,
    required this.montoRestante,
    required this.tasaInteres,
    required this.fechaInicio,
    required this.fechaVencimiento,
    required this.tipo,
    required this.estado,
    this.notas,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Getters para compatibilidad
  double get monto => montoTotal;
  String get nombreDeudor => concepto;
  DateTime get fechaPrestamo => fechaInicio;

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'],
      concepto: map['concepto'],
      montoTotal: map['monto_total'].toDouble(),
      montoRestante: map['monto_restante'].toDouble(),
      tasaInteres: map['tasa_interes'].toDouble(),
      fechaInicio: DateTime.parse(map['fecha_inicio']),
      fechaVencimiento: DateTime.parse(map['fecha_vencimiento']),
      tipo: map['tipo'],
      estado: map['estado'],
      notas: map['notas'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'concepto': concepto,
      'monto_total': montoTotal,
      'monto_restante': montoRestante,
      'tasa_interes': tasaInteres,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_vencimiento': fechaVencimiento.toIso8601String(),
      'tipo': tipo,
      'estado': estado,
      'notas': notas,
      'created_at': createdAt.toIso8601String(),
    };
  }
}