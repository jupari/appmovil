import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trabajador_provider.dart';
import '../models/trabajador.dart';
import '../utils/constantes.dart';

class TrabajadoresScreen extends StatefulWidget {
  const TrabajadoresScreen({super.key});

  @override
  State<TrabajadoresScreen> createState() => _TrabajadoresScreenState();
}

class _TrabajadoresScreenState extends State<TrabajadoresScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTextos.trabajadores),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _mostrarFormTrabajador(context),
          ),
        ],
      ),
      body: Consumer<TrabajadorProvider>(
        builder: (context, provider, _) {
          if (provider.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.trabajadores.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text(
                    'No hay trabajadores registrados',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _mostrarFormTrabajador(context),
                    icon: const Icon(Icons.person_add),
                    label: const Text('Agregar Trabajador'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.cargarTrabajadores(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.trabajadores.length,
              itemBuilder: (context, index) {
                final trabajador = provider.trabajadores[index];
                return _TrabajadorCard(
                  trabajador: trabajador,
                  onEditar: () =>
                      _mostrarFormTrabajador(context, trabajador: trabajador),
                  onEliminar: () =>
                      _confirmarEliminacion(context, trabajador),
                  onToggle: () => provider.toggleActivo(trabajador),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormTrabajador(context),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  void _mostrarFormTrabajador(BuildContext context,
      {Trabajador? trabajador}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FormTrabajadorSheet(trabajador: trabajador),
    );
  }

  void _confirmarEliminacion(BuildContext context, Trabajador trabajador) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Trabajador'),
        content: Text(
            '¿Desea eliminar a "${trabajador.nombreCompleto}"?\n\nEsta acción podría afectar las tareas asignadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<TrabajadorProvider>().eliminarTrabajador(trabajador.id!);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _TrabajadorCard extends StatelessWidget {
  final Trabajador trabajador;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onToggle;

  const _TrabajadorCard({
    required this.trabajador,
    required this.onEditar,
    required this.onEliminar,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final activo = trabajador.activo;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: activo
              ? AppColores.primario.withOpacity(0.15)
              : Colors.grey[200],
          child: Text(
            trabajador.nombre[0].toUpperCase(),
            style: TextStyle(
              color: activo ? AppColores.primario : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          trabajador.nombreCompleto,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: activo ? null : Colors.grey,
          ),
        ),
        subtitle: Text(
          'Código: ${trabajador.codigo}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: activo,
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

class _FormTrabajadorSheet extends StatefulWidget {
  final Trabajador? trabajador;
  const _FormTrabajadorSheet({this.trabajador});

  @override
  State<_FormTrabajadorSheet> createState() => _FormTrabajadorSheetState();
}

class _FormTrabajadorSheetState extends State<_FormTrabajadorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _codigoCtrl;
  bool _guardando = false;

  bool get _esEdicion => widget.trabajador != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.trabajador?.nombre ?? '');
    _apellidoCtrl =
        TextEditingController(text: widget.trabajador?.apellido ?? '');
    _codigoCtrl = TextEditingController(text: widget.trabajador?.codigo ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _codigoCtrl.dispose();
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
              _esEdicion ? 'Editar Trabajador' : 'Nuevo Trabajador',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El nombre es requerido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _apellidoCtrl,
              decoration: const InputDecoration(
                labelText: 'Apellido *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El apellido es requerido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codigoCtrl,
              decoration: const InputDecoration(
                labelText: 'Código de Empleado *',
                prefixIcon: Icon(Icons.badge),
                hintText: 'Ej: TRB001',
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El código es requerido';
                return null;
              },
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
                    child: Text(_esEdicion ? 'Actualizar' : 'Registrar'),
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
      final provider = context.read<TrabajadorProvider>();
      if (_esEdicion) {
        await provider.actualizarTrabajador(
          widget.trabajador!.copyWith(
            nombre: _nombreCtrl.text.trim(),
            apellido: _apellidoCtrl.text.trim(),
            codigo: _codigoCtrl.text.trim(),
          ),
        );
      } else {
        await provider.agregarTrabajador(
          Trabajador(
            nombre: _nombreCtrl.text.trim(),
            apellido: _apellidoCtrl.text.trim(),
            codigo: _codigoCtrl.text.trim(),
          ),
        );
      }
      if (mounted) Navigator.pop(context);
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
