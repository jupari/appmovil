import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sysworks_talleres/app/router/route_guards.dart';
import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/shared/widgets/empty_state_widget.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_bloc.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_event.dart';
import 'package:sysworks_talleres/features/workshops/presentation/bloc/workshops_state.dart';
import 'package:sysworks_talleres/features/workshops/presentation/widgets/workshop_card.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';

/// Lista de talleres accesibles por el usuario autenticado.
/// Carga datos del caché y los refresca en background si hay conexión.
class WorkshopsPage extends StatelessWidget {
  const WorkshopsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WorkshopsBloc>.value(
      value: sl<WorkshopsBloc>()..add(const WorkshopsLoadEvent()),
      child: const _WorkshopsView(),
    );
  }
}

class _WorkshopsView extends StatelessWidget {
  const _WorkshopsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Talleres'),
        actions: [
          BlocBuilder<WorkshopsBloc, WorkshopsState>(
            builder: (context, state) {
              if (state is WorkshopsRefreshing) {
                return const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<WorkshopsBloc, WorkshopsState>(
        builder: (context, state) {
          return switch (state) {
            WorkshopsInitial() || WorkshopsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            WorkshopsRefreshing(:final current) =>
              _WorkshopsList(workshops: current, isRefreshing: true),
            WorkshopsLoaded(:final workshops) =>
              _WorkshopsList(workshops: workshops),
            WorkshopsError(:final message, :final stale) =>
              stale != null && stale.isNotEmpty
                  ? _WorkshopsList(workshops: stale, errorBanner: message)
                  : _ErrorView(message: message),
          };
        },
      ),
    );
  }
}

// ─── Lista de talleres ────────────────────────────────────────────────────────

class _WorkshopsList extends StatelessWidget {
  final List<Workshop> workshops;
  final bool isRefreshing;
  final String? errorBanner;

  const _WorkshopsList({
    required this.workshops,
    this.isRefreshing = false,
    this.errorBanner,
  });

  @override
  Widget build(BuildContext context) {
    if (workshops.isEmpty && !isRefreshing) {
      return EmptyStateWidget(
        icon: Icons.factory_outlined,
        title: 'Sin talleres asignados',
        subtitle: 'No tienes talleres accesibles. Contacta a tu administrador.',
        actionLabel: 'Reintentar',
        onAction: () => context
            .read<WorkshopsBloc>()
            .add(const WorkshopsLoadEvent(forceRefresh: true)),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<WorkshopsBloc>().add(const WorkshopsRefreshEvent());
        await context.read<WorkshopsBloc>().stream.firstWhere(
              (s) => s is WorkshopsLoaded || s is WorkshopsError,
            );
      },
      child: Column(
        children: [
          if (errorBanner != null) _OfflineBanner(message: errorBanner!),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: workshops.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final workshop = workshops[index];
                return WorkshopCard(
                  workshop: workshop,
                  onTap: () => context
                      .push(AppRoutes.workshopDetailPath(workshop.id)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error view ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.cloud_off_outlined,
      title: 'No se pudieron cargar los talleres',
      subtitle: message,
      actionLabel: 'Reintentar',
      onAction: () => context
          .read<WorkshopsBloc>()
          .add(const WorkshopsLoadEvent(forceRefresh: true)),
    );
  }
}

// ─── Offline banner ───────────────────────────────────────────────────────────

class _OfflineBanner extends StatelessWidget {
  final String message;
  const _OfflineBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: AppColors.warningLight,
      child: Row(
        children: [
          const Icon(Icons.warning_amber_outlined,
              size: 16, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
