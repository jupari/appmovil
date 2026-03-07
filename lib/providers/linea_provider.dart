import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/linea_produccion.dart';

class LineaProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<LineaProduccion> _lineas = [];
  bool _cargando = false;

  List<LineaProduccion> get lineas => _lineas;
  List<LineaProduccion> get lineasActivas =>
      _lineas.where((l) => l.activa).toList();
  bool get cargando => _cargando;

  Future<void> cargarLineas() async {
    _cargando = true;
    notifyListeners();

    _lineas = await _dbHelper.obtenerLineasProduccion();

    _cargando = false;
    notifyListeners();
  }

  Future<void> agregarLinea(LineaProduccion linea) async {
    await _dbHelper.insertarLineaProduccion(linea);
    await cargarLineas();
  }

  Future<void> actualizarLinea(LineaProduccion linea) async {
    await _dbHelper.actualizarLineaProduccion(linea);
    await cargarLineas();
  }

  Future<void> eliminarLinea(int id) async {
    await _dbHelper.eliminarLineaProduccion(id);
    await cargarLineas();
  }

  Future<void> toggleActiva(LineaProduccion linea) async {
    final actualizada = linea.copyWith(activa: !linea.activa);
    await actualizarLinea(actualizada);
  }

  LineaProduccion? obtenerPorId(int id) {
    try {
      return _lineas.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }
}
