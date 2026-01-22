class Category {
  int? id;
  final String nombre;
  final String icono;
  final String color;
  final bool activa;
  final DateTime createdAt;

  Category({
    this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    this.activa = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Getter para compatibilidad
  bool get isActive => activa;

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      nombre: map['nombre'],
      icono: map['icono'],
      color: map['color'],
      activa: map['activa'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'icono': icono,
      'color': color,
      'activa': activa ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}