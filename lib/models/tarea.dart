enum EstadoTarea {
  pendiente,
  enProceso,
  completada,
  cancelada,
}

enum Prioridad {
  baja,
  media,
  alta,
}

extension EstadoTareaExtension on EstadoTarea {
  String get nombre {
    switch (this) {
      case EstadoTarea.pendiente:
        return 'Pendiente';
      case EstadoTarea.enProceso:
        return 'En Proceso';
      case EstadoTarea.completada:
        return 'Completada';
      case EstadoTarea.cancelada:
        return 'Cancelada';
    }
  }
}

extension PrioridadExtension on Prioridad {
  String get nombre {
    switch (this) {
      case Prioridad.baja:
        return 'Baja';
      case Prioridad.media:
        return 'Media';
      case Prioridad.alta:
        return 'Alta';
    }
  }
}

class Tarea {
  final int? id;
  final String titulo;
  final String descripcion;
  final EstadoTarea estado;
  final Prioridad prioridad;
  final int lineaProduccionId;
  final int? trabajadorId;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;
  final DateTime? fechaCompletado;

  Tarea({
    this.id,
    required this.titulo,
    required this.descripcion,
    required this.estado,
    required this.prioridad,
    required this.lineaProduccionId,
    this.trabajadorId,
    required this.fechaCreacion,
    required this.fechaActualizacion,
    this.fechaCompletado,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'estado': estado.index,
      'prioridad': prioridad.index,
      'linea_produccion_id': lineaProduccionId,
      'trabajador_id': trabajadorId,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion.toIso8601String(),
      'fecha_completado': fechaCompletado?.toIso8601String(),
    };
  }

  factory Tarea.fromMap(Map<String, dynamic> map) {
    return Tarea(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      descripcion: map['descripcion'] as String,
      estado: EstadoTarea.values[map['estado'] as int],
      prioridad: Prioridad.values[map['prioridad'] as int],
      lineaProduccionId: map['linea_produccion_id'] as int,
      trabajadorId: map['trabajador_id'] as int?,
      fechaCreacion: DateTime.parse(map['fecha_creacion'] as String),
      fechaActualizacion: DateTime.parse(map['fecha_actualizacion'] as String),
      fechaCompletado: map['fecha_completado'] != null
          ? DateTime.parse(map['fecha_completado'] as String)
          : null,
    );
  }

  Tarea copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    EstadoTarea? estado,
    Prioridad? prioridad,
    int? lineaProduccionId,
    int? trabajadorId,
    bool clearTrabajador = false,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
    DateTime? fechaCompletado,
    bool clearFechaCompletado = false,
  }) {
    return Tarea(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      estado: estado ?? this.estado,
      prioridad: prioridad ?? this.prioridad,
      lineaProduccionId: lineaProduccionId ?? this.lineaProduccionId,
      trabajadorId: clearTrabajador ? null : (trabajadorId ?? this.trabajadorId),
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      fechaCompletado: clearFechaCompletado
          ? null
          : (fechaCompletado ?? this.fechaCompletado),
    );
  }
}
