import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tarea_provider.dart';
import '../providers/linea_provider.dart';
import '../providers/trabajador_provider.dart';
import '../models/tarea.dart';
import '../utils/constantes.dart';
import 'form_tarea_screen.dart';

class DetalleTareaScreen extends StatelessWidget {
  final Tarea tarea;

  const DetalleTareaScreen({super.key, required this.tarea});

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('dd/MM/yyyy HH:mm', 'es');
    final colorE = colorEstado(tarea.estado);
    final colorP = colorPrioridad(tarea.prioridad);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Tarea'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => FormTareaScreen(tarea: tarea),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmarEliminacion(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorE.withOpacity(0.4), width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tarea.titulo,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: colorE.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colorE.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(iconoEstado(tarea.estado),
                                  size: 14, color: colorE),
                              const SizedBox(width: 4),
                              Text(
                                tarea.estado.nombre,
                                style: TextStyle(
                                  color: colorE,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (tarea.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        tarea.descripcion,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[700],
                            ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(iconoPrioridad(tarea.prioridad),
                            size: 16, color: colorP),
                        const SizedBox(width: 4),
                        Text(
                          'Prioridad ${tarea.prioridad.nombre}',
                          style: TextStyle(
                              color: colorP, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info section
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColores.primario,
                          ),
                    ),
                    const Divider(),
                    Consumer<LineaProvider>(
                      builder: (context, lineaProvider, _) {
                        final linea =
                            lineaProvider.obtenerPorId(tarea.lineaProduccionId);
                        return _InfoFila(
                          icon: Icons.factory,
                          label: 'Línea de Producción',
                          value: linea?.nombre ?? 'Línea #${tarea.lineaProduccionId}',
                        );
                      },
                    ),
                    if (tarea.trabajadorId != null)
                      Consumer<TrabajadorProvider>(
                        builder: (context, trabajadorProvider, _) {
                          final trabajador =
                              trabajadorProvider.obtenerPorId(tarea.trabajadorId!);
                          return _InfoFila(
                            icon: Icons.person,
                            label: 'Trabajador',
                            value: trabajador?.nombreCompleto ??
                                'Trabajador #${tarea.trabajadorId}',
                          );
                        },
                      )
                    else
                      const _InfoFila(
                        icon: Icons.person_outline,
                        label: 'Trabajador',
                        value: 'Sin asignar',
                      ),
                    _InfoFila(
                      icon: Icons.schedule,
                      label: 'Creada',
                      value: formato.format(tarea.fechaCreacion),
                    ),
                    _InfoFila(
                      icon: Icons.update,
                      label: 'Actualizada',
                      value: formato.format(tarea.fechaActualizacion),
                    ),
                    if (tarea.fechaCompletado != null)
                      _InfoFila(
                        icon: Icons.check_circle,
                        label: 'Completada',
                        value: formato.format(tarea.fechaCompletado!),
                        valueColor: AppColores.exito,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Actions
            if (tarea.estado != EstadoTarea.completada &&
                tarea.estado != EstadoTarea.cancelada) ...[
              Text(
                'Cambiar Estado',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              _AccionesEstado(tarea: tarea),
            ],
          ],
        ),
      ),
    );
  }

  void _confirmarEliminacion(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Tarea'),
        content: Text('¿Desea eliminar "${tarea.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<TareaProvider>().eliminarTarea(tarea.id!);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _InfoFila extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoFila({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccionesEstado extends StatelessWidget {
  final Tarea tarea;
  const _AccionesEstado({required this.tarea});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TareaProvider>();

    return Column(
      children: [
        if (tarea.estado == EstadoTarea.pendiente)
          _BotonEstado(
            label: 'Iniciar Tarea',
            icon: Icons.play_circle,
            color: AppColores.info,
            onPressed: () async {
              await provider.cambiarEstado(tarea, EstadoTarea.enProceso);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        if (tarea.estado == EstadoTarea.enProceso) ...[
          _BotonEstado(
            label: 'Marcar como Completada',
            icon: Icons.check_circle,
            color: AppColores.exito,
            onPressed: () async {
              await provider.cambiarEstado(tarea, EstadoTarea.completada);
              if (context.mounted) Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
          _BotonEstado(
            label: 'Poner en Pausa',
            icon: Icons.pause_circle,
            color: AppColores.advertencia,
            onPressed: () async {
              await provider.cambiarEstado(tarea, EstadoTarea.pendiente);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
        const SizedBox(height: 8),
        _BotonEstado(
          label: 'Cancelar Tarea',
          icon: Icons.cancel,
          color: AppColores.error,
          outlined: true,
          onPressed: () async {
            await provider.cambiarEstado(tarea, EstadoTarea.cancelada);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

class _BotonEstado extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final bool outlined;

  const _BotonEstado({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, color: color),
          label: Text(label, style: TextStyle(color: color)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: color),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
