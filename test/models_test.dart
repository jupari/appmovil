import 'package:flutter_test/flutter_test.dart';
import 'package:appmovil/models/tarea.dart';
import 'package:appmovil/models/linea_produccion.dart';
import 'package:appmovil/models/trabajador.dart';

void main() {
  group('Tarea Model', () {
    final now = DateTime(2024, 1, 15, 10, 0);

    test('toMap y fromMap son inversos', () {
      final tarea = Tarea(
        id: 1,
        titulo: 'Revisar ensamblaje',
        descripcion: 'Verificar tornillos del panel A',
        estado: EstadoTarea.enProceso,
        prioridad: Prioridad.alta,
        lineaProduccionId: 2,
        trabajadorId: 3,
        fechaCreacion: now,
        fechaActualizacion: now,
      );

      final map = tarea.toMap();
      final reconstruida = Tarea.fromMap(map);

      expect(reconstruida.id, tarea.id);
      expect(reconstruida.titulo, tarea.titulo);
      expect(reconstruida.descripcion, tarea.descripcion);
      expect(reconstruida.estado, tarea.estado);
      expect(reconstruida.prioridad, tarea.prioridad);
      expect(reconstruida.lineaProduccionId, tarea.lineaProduccionId);
      expect(reconstruida.trabajadorId, tarea.trabajadorId);
    });

    test('copyWith actualiza campos correctamente', () {
      final tarea = Tarea(
        titulo: 'Tarea original',
        descripcion: 'Descripción original',
        estado: EstadoTarea.pendiente,
        prioridad: Prioridad.media,
        lineaProduccionId: 1,
        fechaCreacion: now,
        fechaActualizacion: now,
      );

      final actualizada = tarea.copyWith(
        titulo: 'Tarea actualizada',
        estado: EstadoTarea.enProceso,
      );

      expect(actualizada.titulo, 'Tarea actualizada');
      expect(actualizada.estado, EstadoTarea.enProceso);
      expect(actualizada.descripcion, tarea.descripcion);
      expect(actualizada.prioridad, tarea.prioridad);
    });

    test('copyWith con clearTrabajador limpia el trabajador', () {
      final tarea = Tarea(
        titulo: 'Tarea',
        descripcion: 'Desc',
        estado: EstadoTarea.pendiente,
        prioridad: Prioridad.media,
        lineaProduccionId: 1,
        trabajadorId: 5,
        fechaCreacion: now,
        fechaActualizacion: now,
      );

      final sinTrabajador = tarea.copyWith(clearTrabajador: true);
      expect(sinTrabajador.trabajadorId, isNull);
    });

    test('toMap maneja fechaCompletado null', () {
      final tarea = Tarea(
        titulo: 'Sin completar',
        descripcion: '',
        estado: EstadoTarea.pendiente,
        prioridad: Prioridad.baja,
        lineaProduccionId: 1,
        fechaCreacion: now,
        fechaActualizacion: now,
      );

      final map = tarea.toMap();
      expect(map['fecha_completado'], isNull);
    });

    test('EstadoTarea nombres en español', () {
      expect(EstadoTarea.pendiente.nombre, 'Pendiente');
      expect(EstadoTarea.enProceso.nombre, 'En Proceso');
      expect(EstadoTarea.completada.nombre, 'Completada');
      expect(EstadoTarea.cancelada.nombre, 'Cancelada');
    });

    test('Prioridad nombres en español', () {
      expect(Prioridad.baja.nombre, 'Baja');
      expect(Prioridad.media.nombre, 'Media');
      expect(Prioridad.alta.nombre, 'Alta');
    });
  });

  group('LineaProduccion Model', () {
    test('toMap y fromMap son inversos', () {
      final linea = LineaProduccion(
        id: 1,
        nombre: 'Línea A',
        descripcion: 'Línea principal',
        activa: true,
      );

      final map = linea.toMap();
      final reconstruida = LineaProduccion.fromMap(map);

      expect(reconstruida.id, linea.id);
      expect(reconstruida.nombre, linea.nombre);
      expect(reconstruida.descripcion, linea.descripcion);
      expect(reconstruida.activa, linea.activa);
    });

    test('activa se serializa como integer', () {
      final activa = LineaProduccion(nombre: 'A', descripcion: '', activa: true);
      final inactiva = LineaProduccion(nombre: 'B', descripcion: '', activa: false);

      expect(activa.toMap()['activa'], 1);
      expect(inactiva.toMap()['activa'], 0);
    });

    test('copyWith actualiza campos', () {
      final linea = LineaProduccion(
        id: 1,
        nombre: 'Línea A',
        descripcion: 'Original',
      );

      final actualizada = linea.copyWith(nombre: 'Línea B', activa: false);
      expect(actualizada.nombre, 'Línea B');
      expect(actualizada.activa, false);
      expect(actualizada.descripcion, 'Original');
    });
  });

  group('Trabajador Model', () {
    test('nombreCompleto concatena nombre y apellido', () {
      final trabajador = Trabajador(
        nombre: 'Juan',
        apellido: 'García',
        codigo: 'TRB001',
      );

      expect(trabajador.nombreCompleto, 'Juan García');
    });

    test('toMap y fromMap son inversos', () {
      final trabajador = Trabajador(
        id: 1,
        nombre: 'María',
        apellido: 'López',
        codigo: 'TRB002',
        activo: true,
      );

      final map = trabajador.toMap();
      final reconstruido = Trabajador.fromMap(map);

      expect(reconstruido.id, trabajador.id);
      expect(reconstruido.nombre, trabajador.nombre);
      expect(reconstruido.apellido, trabajador.apellido);
      expect(reconstruido.codigo, trabajador.codigo);
      expect(reconstruido.activo, trabajador.activo);
    });

    test('activo se serializa como integer', () {
      final activo = Trabajador(nombre: 'A', apellido: 'B', codigo: 'C', activo: true);
      final inactivo = Trabajador(nombre: 'A', apellido: 'B', codigo: 'C', activo: false);

      expect(activo.toMap()['activo'], 1);
      expect(inactivo.toMap()['activo'], 0);
    });
  });
}
