import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_bloc.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_event.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_state.dart';

/// Página para registrar una prenda dañada con foto opcional.
///
/// Recibe [DamageRegistrationArgs] via [GoRouterState.extra].
/// Funciona offline-first: el reporte se encola en la cola de sync.
class DamageRegistrationPage extends StatelessWidget {
  final DamageRegistrationArgs args;

  const DamageRegistrationPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DamageRegistrationBloc>(
      create: (_) => sl<DamageRegistrationBloc>()
        ..add(LoadDamageTypesEvent(
          workshopId: args.workshopId,
          orderId: args.orderId,
        )),
      child: _DamageRegistrationView(orderCode: args.orderCode),
    );
  }
}

class _DamageRegistrationView extends StatefulWidget {
  final String orderCode;

  const _DamageRegistrationView({required this.orderCode});

  @override
  State<_DamageRegistrationView> createState() =>
      _DamageRegistrationViewState();
}

class _DamageRegistrationViewState extends State<_DamageRegistrationView> {
  int? _damageTypeId;
  int _quantity = 1;
  final _quantityController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _isFormValid => _damageTypeId != null && _quantity > 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reportar daño · ${widget.orderCode}'),
      ),
      body: BlocConsumer<DamageRegistrationBloc, DamageRegistrationState>(
        listener: (context, state) {
          if (state is DamageRegistrationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.wasOffline
                      ? 'Daño guardado. Se sincronizará cuando haya conexión.'
                      : 'Daño reportado correctamente.',
                ),
                backgroundColor:
                    state.wasOffline ? AppColors.warning : AppColors.success,
                duration: const Duration(seconds: 3),
              ),
            );
            context.pop();
          }
          if (state is DamageRegistrationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is DamageRegistrationDeviceRevoked) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is DamageRegistrationEnrollmentRequired) {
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
        builder: (context, state) => switch (state) {
          DamageRegistrationInitial() ||
          DamageRegistrationLoading() =>
            const Center(child: CircularProgressIndicator()),
          DamageRegistrationReady() =>
            _buildForm(context, state),
          DamageRegistrationError(:final message) =>
            _buildError(context, message),
          DamageRegistrationDeviceRevoked(:final workshopId, :final message) =>
            _buildEnrollmentRequired(context, workshopId, message,
                isRevoked: true),
          DamageRegistrationEnrollmentRequired(:final workshopId, :final message) =>
            _buildEnrollmentRequired(context, workshopId, message),
          DamageRegistrationSuccess() =>
            const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, DamageRegistrationReady state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Tipo de daño ──────────────────────────────────────────
          const _SectionLabel(label: 'Tipo de daño', icon: Icons.report_outlined),
          const SizedBox(height: 8),
          _DamageTypeDropdown(
            damageTypes: state.damageTypes,
            value: _damageTypeId,
            onChanged: (id) => setState(() => _damageTypeId = id),
          ),
          const SizedBox(height: 20),

          // ─── Cantidad ──────────────────────────────────────────────
          const _SectionLabel(
              label: 'Prendas dañadas', icon: Icons.format_list_numbered),
          const SizedBox(height: 8),
          TextFormField(
            controller: _quantityController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Cantidad',
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              signed: false,
              decimal: false,
            ),
            onChanged: (v) => setState(() => _quantity = int.tryParse(v) ?? 0),
          ),
          const SizedBox(height: 20),

          // ─── Notas ─────────────────────────────────────────────────
          const _SectionLabel(
              label: 'Notas (opcional)', icon: Icons.notes_outlined),
          const SizedBox(height: 8),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Describe el daño brevemente...',
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            maxLines: 3,
            maxLength: 250,
          ),
          const SizedBox(height: 20),

          // ─── Evidencia fotográfica ─────────────────────────────────
          const _SectionLabel(
              label: 'Evidencia fotográfica (opcional)',
              icon: Icons.camera_alt_outlined),
          const SizedBox(height: 8),
          _PhotoSection(state: state),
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
            label: const Text('Reportar daño'),
            onPressed: _isFormValid && !state.isSubmitting
                ? () => context
                    .read<DamageRegistrationBloc>()
                    .add(SubmitDamageEvent(
                      damageTypeId: _damageTypeId!,
                      quantity: _quantity,
                      notes: _notesController.text.trim().isEmpty
                          ? null
                          : _notesController.text.trim(),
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
            Text(message,
                style: AppTypography.bodyMedium, textAlign: TextAlign.center),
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

  Widget _buildEnrollmentRequired(
    BuildContext context,
    int workshopId,
    String message, {
    bool isRevoked = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRevoked ? Icons.lock_outline : Icons.qr_code_2,
              size: 56,
              color: AppColors.neutral400,
            ),
            const SizedBox(height: 16),
            Text(message,
                style: AppTypography.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (isRevoked)
              OutlinedButton(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              )
            else
              FilledButton.icon(
                onPressed: () => context.push(
                  AppRoutes.scanner,
                  extra: ScannerContext(workshopId: workshopId),
                ),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Vincular dispositivo'),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Sección de foto ──────────────────────────────────────────────────────────

class _PhotoSection extends StatelessWidget {
  final DamageRegistrationReady state;

  const _PhotoSection({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isCapturingPhoto) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (state.localImagePath != null) {
      return _PhotoPreview(imagePath: state.localImagePath!);
    }

    return _PhotoPicker();
  }
}

class _PhotoPreview extends StatelessWidget {
  final String imagePath;

  const _PhotoPreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(imagePath),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => context
                .read<DamageRegistrationBloc>()
                .add(const RemovePhotoEvent()),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Cámara'),
            onPressed: () => context
                .read<DamageRegistrationBloc>()
                .add(const TakePhotoEvent(fromGallery: false)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Galería'),
            onPressed: () => context
                .read<DamageRegistrationBloc>()
                .add(const TakePhotoEvent(fromGallery: true)),
          ),
        ),
      ],
    );
  }
}

// ─── Widgets auxiliares ───────────────────────────────────────────────────────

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

class _DamageTypeDropdown extends StatelessWidget {
  final List<DamageType> damageTypes;
  final int? value;
  final ValueChanged<int?> onChanged;

  const _DamageTypeDropdown({
    required this.damageTypes,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Selecciona el tipo de daño',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      isExpanded: true,
      items: damageTypes
          .map((d) => DropdownMenuItem(
                value: d.id,
                child: Text(
                  d.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}
