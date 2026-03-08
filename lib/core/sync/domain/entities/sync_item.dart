import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/core/constants/app_constants.dart';

/// Elemento de la cola de sincronización offline.
///
/// Representa una operación pendiente de enviar al servidor
/// (operación, prenda dañada, evidencia fotográfica).
class SyncItem extends Equatable {
  final String id;              // UUID local
  final String entityType;      // 'operation' | 'damaged_garment' | 'evidence'
  final String entityLocalId;   // ID local del registro
  final String action;          // 'create' | 'update' | 'delete'
  final String payload;         // JSON serializado listo para enviar a la API
  final String status;          // 'pending' | 'processing' | 'failed' | 'completed'
  final int retryCount;
  final DateTime? lastAttemptAt;
  final String? errorMessage;
  final DateTime createdAt;

  const SyncItem({
    required this.id,
    required this.entityType,
    required this.entityLocalId,
    required this.action,
    required this.payload,
    required this.status,
    required this.retryCount,
    this.lastAttemptAt,
    this.errorMessage,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isFailed => status == 'failed';
  bool get isCompleted => status == 'completed';

  /// Puede intentarse de nuevo si no superó el máximo de reintentos.
  bool get canRetry =>
      isFailed && retryCount < AppConstants.syncRetryMaxAttempts;

  SyncItem copyWith({
    String? status,
    int? retryCount,
    DateTime? lastAttemptAt,
    String? errorMessage,
  }) {
    return SyncItem(
      id: id,
      entityType: entityType,
      entityLocalId: entityLocalId,
      action: action,
      payload: payload,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, status, retryCount, errorMessage];
}
