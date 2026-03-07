import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tarea_provider.dart';
import '../providers/linea_provider.dart';
import '../providers/trabajador_provider.dart';
import '../models/tarea.dart';
import '../utils/constantes.dart';
import '../widgets/tarea_card.dart';
import 'form_tarea_screen.dart';
import 'detalle_tarea_screen.dart';

class TareasScreen extends StatefulWidget {
  const TareasScreen({super.key});

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  String _busqueda = '';
  final _controladorBusqueda = TextEditingController();

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTextos.tareas),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _mostrarFiltros,
            tooltip: 'Filtros',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _controladorBusqueda,
              decoration: InputDecoration(
                hintText: 'Buscar tareas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controladorBusqueda.clear();
                          setState(() => _busqueda = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) => setState(() => _busqueda = value),
            ),
          ),
          _FiltrosActivos(),
          Expanded(
            child: Consumer3<TareaProvider, LineaProvider, TrabajadorProvider>(
              builder: (context, tareaProvider, lineaProvider,
                  trabajadorProvider, _) {
                if (tareaProvider.cargando) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tareasFiltradas = _filtrarPorBusqueda(
                  tareaProvider.tareas,
                );

                if (tareasFiltradas.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.task_outlined,
                            size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          'No hay tareas',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => tareaProvider.cargarTareas(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: tareasFiltradas.length,
                    itemBuilder: (context, index) {
                      final tarea = tareasFiltradas[index];
                      final linea =
                          lineaProvider.obtenerPorId(tarea.lineaProduccionId);
                      final trabajador = tarea.trabajadorId != null
                          ? trabajadorProvider.obtenerPorId(tarea.trabajadorId!)
                          : null;

                      return TareaCard(
                        tarea: tarea,
                        linea: linea,
                        trabajador: trabajador,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalleTareaScreen(tarea: tarea),
                            ),
                          ).then((_) => tareaProvider.cargarTareas());
                        },
                        onEditar: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  FormTareaScreen(tarea: tarea),
                            ),
                          ).then((_) => tareaProvider.cargarTareas());
                        },
                        onEliminar: () => _confirmarEliminacion(tarea),
                        onCambiarEstado: (nuevoEstado) {
                          tareaProvider.cambiarEstado(tarea, nuevoEstado);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Tarea> _filtrarPorBusqueda(List<Tarea> tareas) {
    if (_busqueda.isEmpty) return tareas;
    final query = _busqueda.toLowerCase();
    return tareas.where((t) {
      return t.titulo.toLowerCase().contains(query) ||
          t.descripcion.toLowerCase().contains(query);
    }).toList();
  }

  void _confirmarEliminacion(Tarea tarea) {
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
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FiltrosSheet(
        onAplicar: (estado, lineaId) {
          context.read<TareaProvider>().aplicarFiltros(
                estado: estado,
                lineaId: lineaId,
              );
        },
        onLimpiar: () {
          context.read<TareaProvider>().aplicarFiltros(limpiar: true);
        },
      ),
    );
  }
}

class _FiltrosActivos extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TareaProvider>(
      builder: (context, provider, _) {
        final chips = <Widget>[];

        if (provider.filtroEstado != null) {
          chips.add(
            Chip(
              label: Text(provider.filtroEstado!.nombre),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                provider.aplicarFiltros(
                  lineaId: provider.filtroLinea,
                );
              },
              backgroundColor:
                  colorEstado(provider.filtroEstado!).withOpacity(0.15),
            ),
          );
        }

        if (provider.filtroLinea != null) {
          chips.add(
            Chip(
              label: const Text('Línea filtrada'),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                provider.aplicarFiltros(
                  estado: provider.filtroEstado,
                );
              },
              backgroundColor: AppColores.primario.withOpacity(0.15),
            ),
          );
        }

        if (chips.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Wrap(spacing: 8, children: chips),
        );
      },
    );
  }
}

class _FiltrosSheet extends StatefulWidget {
  final void Function(EstadoTarea?, int?) onAplicar;
  final VoidCallback onLimpiar;

  const _FiltrosSheet({required this.onAplicar, required this.onLimpiar});

  @override
  State<_FiltrosSheet> createState() => _FiltrosSheetState();
}

class _FiltrosSheetState extends State<_FiltrosSheet> {
  EstadoTarea? _estadoSeleccionado;
  int? _lineaSeleccionada;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, controller) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Filtrar Tareas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                'Estado',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: EstadoTarea.values.map((estado) {
                  final seleccionado = _estadoSeleccionado == estado;
                  return FilterChip(
                    label: Text(estado.nombre),
                    selected: seleccionado,
                    onSelected: (value) {
                      setState(() {
                        _estadoSeleccionado = value ? estado : null;
                      });
                    },
                    selectedColor: colorEstado(estado).withOpacity(0.2),
                    checkmarkColor: colorEstado(estado),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Línea de Producción',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Consumer<LineaProvider>(
                builder: (context, lineaProvider, _) {
                  return Wrap(
                    spacing: 8,
                    children: lineaProvider.lineasActivas.map((linea) {
                      final seleccionado = _lineaSeleccionada == linea.id;
                      return FilterChip(
                        label: Text(linea.nombre),
                        selected: seleccionado,
                        onSelected: (value) {
                          setState(() {
                            _lineaSeleccionada = value ? linea.id : null;
                          });
                        },
                        selectedColor: AppColores.primario.withOpacity(0.2),
                      );
                    }).toList(),
                  );
                },
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onLimpiar();
                        Navigator.pop(context);
                      },
                      child: const Text('Limpiar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        widget.onAplicar(
                            _estadoSeleccionado, _lineaSeleccionada);
                        Navigator.pop(context);
                      },
                      child: const Text('Aplicar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
