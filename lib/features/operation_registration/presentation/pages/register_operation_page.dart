import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_bloc.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_event.dart';
import 'package:sysworks_talleres/features/operation_registration/presentation/bloc/operation_registration_state.dart';

/// Página de registro de operaciones de producción.
///
/// Recibe [RegisterOperationArgs] via [GoRouterState.extra].
/// Funciona offline-first: la operación se encola y se sincroniza luego.
class RegisterOperationPage extends StatelessWidget {
  final RegisterOperationArgs args;

  const RegisterOperationPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OperationRegistrationBloc>(
      create: (_) => sl<OperationRegistrationBloc>()
        ..add(LoadCatalogEvent(
          workshopId: args.workshopId,
          preselectedOrderId: args.orderId,
          scannedCode: args.scannedCode,
        )),
      child: const _RegisterOperationView(),
    );
  }
}

class _RegisterOperationView extends StatefulWidget {
  const _RegisterOperationView();

  @override
  State<_RegisterOperationView> createState() => _RegisterOperationViewState();
}

class _RegisterOperationViewState extends State<_RegisterOperationView> {
  // Selecciones del formulario (estado local del widget)
  int? _orderId;
  int? _activityId;
  int? _operatorId;
  int _quantity = 1;
  bool _initialized = false;

  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  /// Inicializa los campos preseleccionados solo una vez
  /// (cuando el bloc entrega el estado Ready por primera vez).
  void _initFromState(OperationRegistrationReady state) {
    if (_initialized) return;
    _orderId = state.preselectedOrderId;
    _activityId = state.preselectedActivityId;
    _initialized = true;
  }

  bool get _isFormValid =>
      _orderId != null &&
      _activityId != null &&
      _operatorId != null &&
      _quantity > 0;

  /// Filtra actividades según la orden seleccionada.
  /// Si la orden tiene actividades requeridas, muestra solo esas.
  /// Si no, muestra todo el catálogo.
  List<Activity> _filteredActivities(OperationRegistrationReady state) {
    if (_orderId == null) return state.activities;

    final selectedOrder = state.orders.cast<ProductionOrder?>().firstWhere(
          (o) => o!.id == _orderId,
          orElse: () => null,
        );

    if (selectedOrder == null || selectedOrder.requiredActivities.isEmpty) {
      return state.activities;
    }

    final requiredIds =
        selectedOrder.requiredActivities.map((a) => a.activityId).toSet();
    return state.activities.where((a) => requiredIds.contains(a.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar operación')),
      body: BlocConsumer<OperationRegistrationBloc,
          OperationRegistrationState>(
        listener: (context, state) {
          if (state is OperationRegistrationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.wasOffline
                      ? 'Operación guardada. Se sincronizará cuando haya conexión.'
                      : 'Operación registrada correctamente.',
                ),
                backgroundColor:
                    state.wasOffline ? AppColors.warning : AppColors.success,
                duration: const Duration(seconds: 3),
              ),
            );
            context.pop();
          }
          if (state is OperationRegistrationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is OperationRegistrationDeviceRevoked) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is OperationRegistrationEnrollmentRequired) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.warning,
              ),
            );

            context.push(
              AppRoutes.scanner,
              extra: ScannerContext(workshopId: state.workshopId),
            );
          }
        },
        builder: (context, state) {
          if (state is OperationRegistrationReady) {
            _initFromState(state);
          }

          return switch (state) {
            OperationRegistrationInitial() ||
            OperationRegistrationLoading() =>
              const Center(child: CircularProgressIndicator()),
            OperationRegistrationDeviceRevoked(:final message) =>
              _buildEnrollmentRequired(
                icon: Icons.lock_outline,
                title: 'Dispositivo revocado',
                message: message,
              ),
            OperationRegistrationEnrollmentRequired(:final message) =>
              _buildEnrollmentRequired(
                icon: Icons.qr_code_2,
                title: 'Dispositivo no enrolado',
                message: message,
              ),
            OperationRegistrationReady() =>
              _buildForm(context, state),
            OperationRegistrationError(:final message) =>
              _buildError(context, message),
            OperationRegistrationSuccess() =>
              const Center(child: CircularProgressIndicator()),
          };
        },
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    OperationRegistrationReady state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Orden de producción ───────────────────────────────────
          const _SectionLabel(label: 'Orden de producción', icon: Icons.assignment_outlined),
          const SizedBox(height: 8),
          _OrderDropdown(
            orders: state.orders,
            value: _orderId,
            onChanged: (id) => setState(() {
              _orderId = id;
              // Resetear actividad al cambiar de orden
              _activityId = null;
            }),
          ),
          const SizedBox(height: 20),

          // ─── Operario ──────────────────────────────────────────────
          const _SectionLabel(label: 'Operario', icon: Icons.person_outline),
          const SizedBox(height: 8),
          _OperatorDropdown(
            operators: state.operators,
            value: _operatorId,
            onChanged: (id) => setState(() => _operatorId = id),
          ),
          const SizedBox(height: 20),

          // ─── Actividad ─────────────────────────────────────────────
          const _SectionLabel(label: 'Actividad', icon: Icons.work_outline),
          const SizedBox(height: 8),
          _ActivityDropdown(
            key: ValueKey('activity_order_$_orderId'),
            activities: _filteredActivities(state),
            value: _activityId,
            onChanged: (id) => setState(() => _activityId = id),
          ),
          const SizedBox(height: 20),

          // ─── Cantidad ──────────────────────────────────────────────
          const _SectionLabel(
              label: 'Unidades completadas', icon: Icons.format_list_numbered),
          const SizedBox(height: 8),
          TextFormField(
            controller: _quantityController,
            decoration: const InputDecoration(
              hintText: 'Cantidad',
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              signed: false,
              decimal: false,
            ),
            onChanged: (v) {
              final qty = int.tryParse(v) ?? 0;
              setState(() => _quantity = qty);
            },
          ),
          const SizedBox(height: 32),

          // ─── Botón enviar ──────────────────────────────────────────
          FilledButton.icon(
            icon: state.isSubmitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Registrar operación'),
            onPressed: _isFormValid && !state.isSubmitting
                ? () => context
                    .read<OperationRegistrationBloc>()
                    .add(SubmitOperationEvent(
                      orderId: _orderId!,
                      activityId: _activityId!,
                      operatorId: _operatorId!,
                      quantity: _quantity,
                    ))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined,
                size: 56, color: AppColors.neutral400),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnrollmentRequired({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppColors.warning),
            const SizedBox(height: 16),
            Text(title, style: AppTypography.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.neutral600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Widgets auxiliares del formulario ────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SectionLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.neutral600),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.neutral700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _OrderDropdown extends StatelessWidget {
  final List<ProductionOrder> orders;
  final int? value;
  final ValueChanged<int?> onChanged;

  const _OrderDropdown({
    required this.orders,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Selecciona una orden',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      isExpanded: true,
      items: orders
          .map((o) => DropdownMenuItem(
                value: o.id,
                child: Text(
                  '${o.orderCode}  ·  ${o.garmentType}',
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _OperatorDropdown extends StatelessWidget {
  final List<WorkshopOperator> operators;
  final int? value;
  final ValueChanged<int?> onChanged;

  const _OperatorDropdown({
    required this.operators,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Selecciona un operario',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      isExpanded: true,
      items: operators
          .map((o) => DropdownMenuItem(
                value: o.id,
                child: Text(
                  o.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _ActivityDropdown extends StatelessWidget {
  final List<Activity> activities;
  final int? value;
  final ValueChanged<int?> onChanged;

  const _ActivityDropdown({
    super.key,
    required this.activities,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Selecciona una actividad',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      isExpanded: true,
      items: activities
          .map((a) => DropdownMenuItem(
                value: a.id,
                child: Text(
                  a.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}
