import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/tarea.dart';

class TareaProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Tarea> _tareas = [];
  Map<String, int> _estadisticas = {};
  bool _cargando = false;
  EstadoTarea? _filtroEstado;
  int? _filtroLinea;
  int? _filtroTrabajador;
  Prioridad? _filtroPrioridad;

  List<Tarea> get tareas => _tareas;
  Map<String, int> get estadisticas => _estadisticas;
  bool get cargando => _cargando;
  EstadoTarea? get filtroEstado => _filtroEstado;
  int? get filtroLinea => _filtroLinea;

  Future<void> cargarTareas() async {
    _cargando = true;
    notifyListeners();

    _tareas = await _dbHelper.obtenerTareas(
      estado: _filtroEstado,
      lineaProduccionId: _filtroLinea,
      trabajadorId: _filtroTrabajador,
      prioridad: _filtroPrioridad,
    );
    await _cargarEstadisticas();

    _cargando = false;
    notifyListeners();
  }

  Future<void> _cargarEstadisticas() async {
    _estadisticas = await _dbHelper.obtenerEstadisticas();
  }

  Future<void> agregarTarea(Tarea tarea) async {
    await _dbHelper.insertarTarea(tarea);
    await cargarTareas();
  }

  Future<void> actualizarTarea(Tarea tarea) async {
    await _dbHelper.actualizarTarea(tarea);
    await cargarTareas();
  }

  Future<void> eliminarTarea(int id) async {
    await _dbHelper.eliminarTarea(id);
    await cargarTareas();
  }

  Future<void> cambiarEstado(Tarea tarea, EstadoTarea nuevoEstado) async {
    final ahora = DateTime.now();
    final tareaActualizada = tarea.copyWith(
      estado: nuevoEstado,
      fechaActualizacion: ahora,
      fechaCompletado: nuevoEstado == EstadoTarea.completada ? ahora : null,
      clearFechaCompletado: nuevoEstado != EstadoTarea.completada,
    );
    await actualizarTarea(tareaActualizada);
  }

  void aplicarFiltros({
    EstadoTarea? estado,
    int? lineaId,
    int? trabajadorId,
    Prioridad? prioridad,
    bool limpiar = false,
  }) {
    if (limpiar) {
      _filtroEstado = null;
      _filtroLinea = null;
      _filtroTrabajador = null;
      _filtroPrioridad = null;
    } else {
      _filtroEstado = estado;
      _filtroLinea = lineaId;
      _filtroTrabajador = trabajadorId;
      _filtroPrioridad = prioridad;
    }
    cargarTareas();
  }
}
