import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/trabajador.dart';

class TrabajadorProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Trabajador> _trabajadores = [];
  bool _cargando = false;

  List<Trabajador> get trabajadores => _trabajadores;
  List<Trabajador> get trabajadoresActivos =>
      _trabajadores.where((t) => t.activo).toList();
  bool get cargando => _cargando;

  Future<void> cargarTrabajadores() async {
    _cargando = true;
    notifyListeners();

    _trabajadores = await _dbHelper.obtenerTrabajadores();

    _cargando = false;
    notifyListeners();
  }

  Future<void> agregarTrabajador(Trabajador trabajador) async {
    await _dbHelper.insertarTrabajador(trabajador);
    await cargarTrabajadores();
  }

  Future<void> actualizarTrabajador(Trabajador trabajador) async {
    await _dbHelper.actualizarTrabajador(trabajador);
    await cargarTrabajadores();
  }

  Future<void> eliminarTrabajador(int id) async {
    await _dbHelper.eliminarTrabajador(id);
    await cargarTrabajadores();
  }

  Future<void> toggleActivo(Trabajador trabajador) async {
    final actualizado = trabajador.copyWith(activo: !trabajador.activo);
    await actualizarTrabajador(actualizado);
  }

  Trabajador? obtenerPorId(int id) {
    try {
      return _trabajadores.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
