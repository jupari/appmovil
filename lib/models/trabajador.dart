class Trabajador {
  final int? id;
  final String nombre;
  final String apellido;
  final String codigo;
  final bool activo;

  Trabajador({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.codigo,
    this.activo = true,
  });

  String get nombreCompleto => '$nombre $apellido';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'codigo': codigo,
      'activo': activo ? 1 : 0,
    };
  }

  factory Trabajador.fromMap(Map<String, dynamic> map) {
    return Trabajador(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      apellido: map['apellido'] as String,
      codigo: map['codigo'] as String,
      activo: (map['activo'] as int) == 1,
    );
  }

  Trabajador copyWith({
    int? id,
    String? nombre,
    String? apellido,
    String? codigo,
    bool? activo,
  }) {
    return Trabajador(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      codigo: codigo ?? this.codigo,
      activo: activo ?? this.activo,
    );
  }
}
