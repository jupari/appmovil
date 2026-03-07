import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tarea.dart';
import '../models/linea_produccion.dart';
import '../models/trabajador.dart';
import '../utils/constantes.dart';

class TareaCard extends StatelessWidget {
  final Tarea tarea;
  final LineaProduccion? linea;
  final Trabajador? trabajador;
  final VoidCallback? onTap;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;
  final void Function(EstadoTarea)? onCambiarEstado;

  const TareaCard({
    super.key,
    required this.tarea,
    this.linea,
    this.trabajador,
    this.onTap,
    this.onEditar,
    this.onEliminar,
    this.onCambiarEstado,
  });

  @override
  Widget build(BuildContext context) {
    final colorE = colorEstado(tarea.estado);
    final colorP = colorPrioridad(tarea.prioridad);
    final formato = DateFormat('dd/MM/yyyy HH:mm', 'es');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorE.withOpacity(0.4), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tarea.titulo,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ChipEstado(estado: tarea.estado),
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) {
                      if (value == 'editar') onEditar?.call();
                      if (value == 'eliminar') onEliminar?.call();
                    },
                    itemBuilder: (context) => [
                      if (onEditar != null)
                        const PopupMenuItem(
                          value: 'editar',
                          child: ListTile(
                            leading: Icon(Icons.edit),
                            title: Text('Editar'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      if (onEliminar != null)
                        const PopupMenuItem(
                          value: 'eliminar',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text('Eliminar',
                                style: TextStyle(color: Colors.red)),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (tarea.descripcion.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  tarea.descripcion,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _InfoChip(
                    icon: iconoPrioridad(tarea.prioridad),
                    label: tarea.prioridad.nombre,
                    color: colorP,
                  ),
                  if (linea != null)
                    _InfoChip(
                      icon: Icons.factory,
                      label: linea!.nombre,
                      color: AppColores.primario,
                    ),
                  if (trabajador != null)
                    _InfoChip(
                      icon: Icons.person,
                      label: trabajador!.nombreCompleto,
                      color: Colors.teal,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.schedule, size: 12, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    formato.format(tarea.fechaCreacion),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                          fontSize: 11,
                        ),
                  ),
                  if (tarea.estado != EstadoTarea.completada &&
                      tarea.estado != EstadoTarea.cancelada) ...[
                    const Spacer(),
                    _AccionesRapidas(
                      estado: tarea.estado,
                      onCambiarEstado: onCambiarEstado,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipEstado extends StatelessWidget {
  final EstadoTarea estado;
  const _ChipEstado({required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconoEstado(estado), size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            estado.nombre,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccionesRapidas extends StatelessWidget {
  final EstadoTarea estado;
  final void Function(EstadoTarea)? onCambiarEstado;

  const _AccionesRapidas({required this.estado, this.onCambiarEstado});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (estado == EstadoTarea.pendiente)
          IconButton(
            icon: const Icon(Icons.play_arrow, size: 18),
            color: AppColores.info,
            tooltip: 'Iniciar',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => onCambiarEstado?.call(EstadoTarea.enProceso),
          ),
        if (estado == EstadoTarea.enProceso)
          IconButton(
            icon: const Icon(Icons.check, size: 18),
            color: AppColores.exito,
            tooltip: 'Completar',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => onCambiarEstado?.call(EstadoTarea.completada),
          ),
      ],
    );
  }
}
