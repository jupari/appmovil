import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tarea_provider.dart';
import '../providers/linea_provider.dart';
import '../providers/trabajador_provider.dart';
import '../models/tarea.dart';
import '../utils/constantes.dart';
import 'tareas_screen.dart';
import 'lineas_screen.dart';
import 'trabajadores_screen.dart';
import 'form_tarea_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _indiceActual = 0;

  void _irATareas() => setState(() => _indiceActual = 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  Future<void> _cargarDatos() async {
    if (!mounted) return;
    await Future.wait([
      context.read<TareaProvider>().cargarTareas(),
      context.read<LineaProvider>().cargarLineas(),
      context.read<TrabajadorProvider>().cargarTrabajadores(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      _DashboardTab(onVerTareas: _irATareas),
      const TareasScreen(),
      const LineasScreen(),
      const TrabajadoresScreen(),
    ];
    return Scaffold(
      body: IndexedStack(
        index: _indiceActual,
        children: pantallas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (index) {
          setState(() => _indiceActual = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: AppTextos.inicio,
          ),
          NavigationDestination(
            icon: Icon(Icons.task_outlined),
            selectedIcon: Icon(Icons.task),
            label: AppTextos.tareas,
          ),
          NavigationDestination(
            icon: Icon(Icons.factory_outlined),
            selectedIcon: Icon(Icons.factory),
            label: 'Líneas',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Trabajadores',
          ),
        ],
      ),
      floatingActionButton: _indiceActual == 1
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FormTareaScreen(),
                  ),
                );
                if (mounted) {
                  context.read<TareaProvider>().cargarTareas();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Nueva Tarea'),
            )
          : null,
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final VoidCallback onVerTareas;

  const _DashboardTab({required this.onVerTareas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTextos.appNombre,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              AppTextos.appSubtitulo,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TareaProvider>().cargarTareas();
              context.read<LineaProvider>().cargarLineas();
              context.read<TrabajadorProvider>().cargarTrabajadores();
            },
          ),
        ],
      ),
      body: Consumer<TareaProvider>(
        builder: (context, provider, _) {
          if (provider.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = provider.estadisticas;
          final total = stats['total'] ?? 0;

          return RefreshIndicator(
            onRefresh: () => provider.cargarTareas(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen General',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _TarjetaResumen(
                    titulo: 'Total de Tareas',
                    valor: total,
                    icon: Icons.assignment,
                    color: AppColores.primario,
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.4,
                    children: EstadoTarea.values.map((estado) {
                      return _TarjetaEstado(
                        estado: estado,
                        valor: stats[estado.name] ?? 0,
                        total: total,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Acciones Rápidas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _AccionesRapidas(onVerTareas: onVerTareas),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  final String titulo;
  final int valor;
  final IconData icon;
  final Color color;

  const _TarjetaResumen({
    required this.titulo,
    required this.valor,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                Text(
                  valor.toString(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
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

class _TarjetaEstado extends StatelessWidget {
  final EstadoTarea estado;
  final int valor;
  final int total;

  const _TarjetaEstado({
    required this.estado,
    required this.valor,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(estado);
    final porcentaje = total > 0 ? (valor / total * 100).toStringAsFixed(0) : '0';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(iconoEstado(estado), color: color, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    estado.nombre,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  valor.toString(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    '$porcentaje%',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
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

class _AccionesRapidas extends StatelessWidget {
  final VoidCallback onVerTareas;

  const _AccionesRapidas({required this.onVerTareas});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BotonAccion(
            icon: Icons.add_task,
            label: 'Nueva Tarea',
            color: AppColores.primario,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormTareaScreen()),
              );
              if (context.mounted) {
                context.read<TareaProvider>().cargarTareas();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _BotonAccion(
            icon: Icons.list_alt,
            label: 'Ver Tareas',
            color: AppColores.secundario,
            onTap: onVerTareas,
          ),
        ),
      ],
    );
  }
}

class _BotonAccion extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BotonAccion({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
