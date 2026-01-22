class PaymentMethod {
  int? id;
  final String nombre;
  final String tipo;
  final String icono;
  final String color;
  final bool activo;
  final DateTime createdAt;

  PaymentMethod({
    this.id,
    required this.nombre,
    required this.tipo,
    required this.icono,
    required this.color,
    this.activo = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Getter para compatibilidad
  bool get isActive => activo;

  factory PaymentMethod.fromMap(Map<String, dynamic> map) {
    return PaymentMethod(
      id: map['id'],
      nombre: map['nombre'],
      tipo: map['tipo'],
      icono: map['icono'],
      color: map['color'],
      activo: map['activo'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo,
      'icono': icono,
      'color': color,
      'activo': activo ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}