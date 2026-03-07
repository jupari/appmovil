import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/linea_provider.dart';
import '../models/linea_produccion.dart';
import '../utils/constantes.dart';

class LineasScreen extends StatefulWidget {
  const LineasScreen({super.key});

  @override
  State<LineasScreen> createState() => _LineasScreenState();
}

class _LineasScreenState extends State<LineasScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTextos.lineas),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _mostrarFormLinea(context),
          ),
        ],
      ),
      body: Consumer<LineaProvider>(
        builder: (context, provider, _) {
          if (provider.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.lineas.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.factory_outlined, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text(
                    'No hay líneas de producción',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _mostrarFormLinea(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Línea'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.cargarLineas(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.lineas.length,
              itemBuilder: (context, index) {
                final linea = provider.lineas[index];
                return _LineaCard(
                  linea: linea,
                  onEditar: () => _mostrarFormLinea(context, linea: linea),
                  onEliminar: () => _confirmarEliminacion(context, linea),
                  onToggle: () => provider.toggleActiva(linea),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormLinea(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _mostrarFormLinea(BuildContext context, {LineaProduccion? linea}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FormLineaSheet(linea: linea),
    );
  }

  void _confirmarEliminacion(BuildContext context, LineaProduccion linea) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Línea'),
        content:
            Text('¿Desea eliminar "${linea.nombre}"?\n\nEsta acción podría afectar las tareas asociadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<LineaProvider>().eliminarLinea(linea.id!);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _LineaCard extends StatelessWidget {
  final LineaProduccion linea;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onToggle;

  const _LineaCard({
    required this.linea,
    required this.onEditar,
    required this.onEliminar,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: linea.activa
                ? AppColores.primario.withOpacity(0.15)
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.factory,
            color: linea.activa ? AppColores.primario : Colors.grey,
          ),
        ),
        title: Text(
          linea.nombre,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: linea.activa ? null : Colors.grey,
          ),
        ),
        subtitle: linea.descripcion.isNotEmpty
            ? Text(
                linea.descripcion,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: linea.activa,
              onChanged: (_) => onToggle(),
              activeColor: AppColores.primario,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'editar') onEditar();
                if (value == 'eliminar') onEliminar();
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'editar',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Editar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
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
      ),
    );
  }
}

class _FormLineaSheet extends StatefulWidget {
  final LineaProduccion? linea;
  const _FormLineaSheet({this.linea});

  @override
  State<_FormLineaSheet> createState() => _FormLineaSheetState();
}

class _FormLineaSheetState extends State<_FormLineaSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descripcionCtrl;
  bool _guardando = false;

  bool get _esEdicion => widget.linea != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.linea?.nombre ?? '');
    _descripcionCtrl =
        TextEditingController(text: widget.linea?.descripcion ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              _esEdicion ? 'Editar Línea' : 'Nueva Línea de Producción',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                prefixIcon: Icon(Icons.factory),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El nombre es requerido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                prefixIcon: Icon(Icons.description),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _guardando ? null : _guardar,
                    child: Text(_esEdicion ? 'Actualizar' : 'Crear'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    try {
      final provider = context.read<LineaProvider>();
      if (_esEdicion) {
        await provider.actualizarLinea(
          widget.linea!.copyWith(
            nombre: _nombreCtrl.text.trim(),
            descripcion: _descripcionCtrl.text.trim(),
          ),
        );
      } else {
        await provider.agregarLinea(
          LineaProduccion(
            nombre: _nombreCtrl.text.trim(),
            descripcion: _descripcionCtrl.text.trim(),
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
}
