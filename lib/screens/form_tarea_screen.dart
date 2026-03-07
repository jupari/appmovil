import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tarea_provider.dart';
import '../providers/linea_provider.dart';
import '../providers/trabajador_provider.dart';
import '../models/tarea.dart';
import '../utils/constantes.dart';

class FormTareaScreen extends StatefulWidget {
  final Tarea? tarea;

  const FormTareaScreen({super.key, this.tarea});

  @override
  State<FormTareaScreen> createState() => _FormTareaScreenState();
}

class _FormTareaScreenState extends State<FormTareaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloCtrl;
  late final TextEditingController _descripcionCtrl;

  EstadoTarea _estado = EstadoTarea.pendiente;
  Prioridad _prioridad = Prioridad.media;
  int? _lineaId;
  int? _trabajadorId;
  bool _guardando = false;

  bool get _esEdicion => widget.tarea != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tarea;
    _tituloCtrl = TextEditingController(text: t?.titulo ?? '');
    _descripcionCtrl = TextEditingController(text: t?.descripcion ?? '');
    _estado = t?.estado ?? EstadoTarea.pendiente;
    _prioridad = t?.prioridad ?? Prioridad.media;
    _lineaId = t?.lineaProduccionId;
    _trabajadorId = t?.trabajadorId;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Tarea' : 'Nueva Tarea'),
        actions: [
          if (_guardando)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _guardar,
              child: const Text('Guardar'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SeccionFormulario(
              titulo: 'Información General',
              children: [
                TextFormField(
                  controller: _tituloCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    hintText: 'Ingrese el título de la tarea',
                    prefixIcon: Icon(Icons.title),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'El título es requerido';
                    }
                    if (value.trim().length < 3) {
                      return 'El título debe tener al menos 3 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descripcionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    hintText: 'Describa la tarea detalladamente',
                    prefixIcon: Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SeccionFormulario(
              titulo: 'Clasificación',
              children: [
                _CampoSelector<Prioridad>(
                  label: 'Prioridad',
                  icon: Icons.flag,
                  valor: _prioridad,
                  opciones: Prioridad.values,
                  etiqueta: (p) => p.nombre,
                  color: (p) => colorPrioridad(p),
                  onChanged: (p) => setState(() => _prioridad = p),
                ),
                const SizedBox(height: 12),
                if (_esEdicion) ...[
                  _CampoSelector<EstadoTarea>(
                    label: 'Estado',
                    icon: Icons.info_outline,
                    valor: _estado,
                    opciones: EstadoTarea.values,
                    etiqueta: (e) => e.nombre,
                    color: (e) => colorEstado(e),
                    onChanged: (e) => setState(() => _estado = e),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _SeccionFormulario(
              titulo: 'Asignación',
              children: [
                Consumer<LineaProvider>(
                  builder: (context, lineaProvider, _) {
                    return DropdownButtonFormField<int>(
                      value: _lineaId,
                      decoration: const InputDecoration(
                        labelText: 'Línea de Producción *',
                        prefixIcon: Icon(Icons.factory),
                      ),
                      items: lineaProvider.lineasActivas
                          .map(
                            (linea) => DropdownMenuItem(
                              value: linea.id,
                              child: Text(linea.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _lineaId = value),
                      validator: (value) {
                        if (value == null) {
                          return 'Seleccione una línea de producción';
                        }
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                Consumer<TrabajadorProvider>(
                  builder: (context, trabajadorProvider, _) {
                    return DropdownButtonFormField<int?>(
                      value: _trabajadorId,
                      decoration: const InputDecoration(
                        labelText: 'Trabajador Asignado',
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Sin asignar'),
                        ),
                        ...trabajadorProvider.trabajadoresActivos.map(
                          (t) => DropdownMenuItem(
                            value: t.id,
                            child: Text(t.nombreCompleto),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _trabajadorId = value),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: Icon(_esEdicion ? Icons.save : Icons.add_task),
              label: Text(_esEdicion ? 'Guardar Cambios' : 'Crear Tarea'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final ahora = DateTime.now();
      final tareaProvider = context.read<TareaProvider>();

      if (_esEdicion) {
        final actualizada = widget.tarea!.copyWith(
          titulo: _tituloCtrl.text.trim(),
          descripcion: _descripcionCtrl.text.trim(),
          estado: _estado,
          prioridad: _prioridad,
          lineaProduccionId: _lineaId!,
          trabajadorId: _trabajadorId,
          clearTrabajador: _trabajadorId == null,
          fechaActualizacion: ahora,
          fechaCompletado: _estado == EstadoTarea.completada
              ? (widget.tarea!.fechaCompletado ?? ahora)
              : null,
          clearFechaCompletado: _estado != EstadoTarea.completada,
        );
        await tareaProvider.actualizarTarea(actualizada);
      } else {
        final nueva = Tarea(
          titulo: _tituloCtrl.text.trim(),
          descripcion: _descripcionCtrl.text.trim(),
          estado: EstadoTarea.pendiente,
          prioridad: _prioridad,
          lineaProduccionId: _lineaId!,
          trabajadorId: _trabajadorId,
          fechaCreacion: ahora,
          fechaActualizacion: ahora,
        );
        await tareaProvider.agregarTarea(nueva);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _esEdicion ? 'Tarea actualizada' : 'Tarea creada exitosamente',
            ),
            backgroundColor: AppColores.exito,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColores.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
}

class _SeccionFormulario extends StatelessWidget {
  final String titulo;
  final List<Widget> children;

  const _SeccionFormulario({required this.titulo, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColores.primario,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _CampoSelector<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final T valor;
  final List<T> opciones;
  final String Function(T) etiqueta;
  final Color Function(T) color;
  final void Function(T) onChanged;

  const _CampoSelector({
    required this.label,
    required this.icon,
    required this.valor,
    required this.opciones,
    required this.etiqueta,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: opciones.map((opcion) {
            final seleccionado = opcion == valor;
            final c = color(opcion);
            return ChoiceChip(
              label: Text(etiqueta(opcion)),
              selected: seleccionado,
              onSelected: (_) => onChanged(opcion),
              selectedColor: c.withOpacity(0.2),
              labelStyle: TextStyle(
                color: seleccionado ? c : null,
                fontWeight:
                    seleccionado ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(
                color: seleccionado ? c : Colors.grey[300]!,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
