class LineaProduccion {
  final int? id;
  final String nombre;
  final String descripcion;
  final bool activa;

  LineaProduccion({
    this.id,
    required this.nombre,
    required this.descripcion,
    this.activa = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'activa': activa ? 1 : 0,
    };
  }

  factory LineaProduccion.fromMap(Map<String, dynamic> map) {
    return LineaProduccion(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      descripcion: map['descripcion'] as String,
      activa: (map['activa'] as int) == 1,
    );
  }

  LineaProduccion copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    bool? activa,
  }) {
    return LineaProduccion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      activa: activa ?? this.activa,
    );
  }
}
