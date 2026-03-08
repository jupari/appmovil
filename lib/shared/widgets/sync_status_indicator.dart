import 'package:flutter/material.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';

enum SyncStatusType { synced, pending, syncing, failed }

/// Indicador compacto del estado de sincronización.
/// Se muestra en el AppBar o en tarjetas de órdenes.
class SyncStatusIndicator extends StatelessWidget {
  final SyncStatusType status;
  final int? pendingCount;

  const SyncStatusIndicator({
    super.key,
    required this.status,
    this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(),
        const SizedBox(width: 4),
        Text(_label, style: AppTypography.labelSmall.copyWith(color: _color)),
      ],
    );
  }

  Widget _buildIcon() {
    if (status == SyncStatusType.syncing) {
      return SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          color: _color,
        ),
      );
    }
    return Icon(_icon, size: 14, color: _color);
  }

  IconData get _icon => switch (status) {
        SyncStatusType.synced => Icons.cloud_done_outlined,
        SyncStatusType.pending => Icons.cloud_upload_outlined,
        SyncStatusType.syncing => Icons.sync,
        SyncStatusType.failed => Icons.cloud_off_outlined,
      };

  Color get _color => switch (status) {
        SyncStatusType.synced => AppColors.syncOk,
        SyncStatusType.pending => AppColors.syncPending,
        SyncStatusType.syncing => AppColors.primary,
        SyncStatusType.failed => AppColors.syncFailed,
      };

  String get _label => switch (status) {
        SyncStatusType.synced => 'Sincronizado',
        SyncStatusType.pending =>
          pendingCount != null ? '$pendingCount pendientes' : 'Pendiente',
        SyncStatusType.syncing => 'Sincronizando...',
        SyncStatusType.failed => 'Error de sync',
      };
}
