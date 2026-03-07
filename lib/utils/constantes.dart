import 'package:flutter/material.dart';
import '../models/tarea.dart';

class AppColores {
  static const primario = Color(0xFF1565C0);
  static const secundario = Color(0xFF0288D1);
  static const acento = Color(0xFFFF6F00);
  static const fondo = Color(0xFFF5F5F5);
  static const superficie = Colors.white;
  static const error = Color(0xFFD32F2F);
  static const exito = Color(0xFF388E3C);
  static const advertencia = Color(0xFFF57C00);
  static const info = Color(0xFF0288D1);
}

class AppTextos {
  static const appNombre = 'Registro de Tareas';
  static const appSubtitulo = 'Línea de Producción';
  static const tareas = 'Tareas';
  static const lineas = 'Líneas de Producción';
  static const trabajadores = 'Trabajadores';
  static const inicio = 'Inicio';
}

Color colorEstado(EstadoTarea estado) {
  switch (estado) {
    case EstadoTarea.pendiente:
      return AppColores.advertencia;
    case EstadoTarea.enProceso:
      return AppColores.info;
    case EstadoTarea.completada:
      return AppColores.exito;
    case EstadoTarea.cancelada:
      return AppColores.error;
  }
}

IconData iconoEstado(EstadoTarea estado) {
  switch (estado) {
    case EstadoTarea.pendiente:
      return Icons.hourglass_empty;
    case EstadoTarea.enProceso:
      return Icons.play_circle_outline;
    case EstadoTarea.completada:
      return Icons.check_circle_outline;
    case EstadoTarea.cancelada:
      return Icons.cancel_outlined;
  }
}

Color colorPrioridad(Prioridad prioridad) {
  switch (prioridad) {
    case Prioridad.baja:
      return Colors.green;
    case Prioridad.media:
      return Colors.orange;
    case Prioridad.alta:
      return Colors.red;
  }
}

IconData iconoPrioridad(Prioridad prioridad) {
  switch (prioridad) {
    case Prioridad.baja:
      return Icons.arrow_downward;
    case Prioridad.media:
      return Icons.remove;
    case Prioridad.alta:
      return Icons.arrow_upward;
  }
}
