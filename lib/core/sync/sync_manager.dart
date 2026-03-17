import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/core/sync/domain/entities/sync_item.dart';
import 'package:sysworks_talleres/core/sync/domain/entities/sync_stats.dart';
import 'package:sysworks_talleres/core/sync/domain/repositories/sync_queue_repository.dart';

/// Resultado de un ciclo de sincronización.
class SyncResult {
  final int synced;
  final int failed;
  final bool wasOffline;
  final bool nothingToSync;
  final bool deviceNotEnrolled;
  final bool deviceRevoked;

  const SyncResult({
    required this.synced,
    required this.failed,
    this.wasOffline = false,
    this.nothingToSync = false,
    this.deviceNotEnrolled = false,
    this.deviceRevoked = false,
  });

  factory SyncResult.offline() =>
      const SyncResult(synced: 0, failed: 0, wasOffline: true, deviceNotEnrolled: false, deviceRevoked: false);

  factory SyncResult.empty() =>
      const SyncResult(synced: 0, failed: 0, nothingToSync: true, deviceNotEnrolled: false, deviceRevoked: false);

  bool get hasSuccess => synced > 0;
  bool get allFailed => failed > 0 && synced == 0;
}

/// Orquestador de la sincronización offline → servidor.
///
/// Responsabilidades:
///  - [enqueue]       Encolar operaciones pendientes grabadas offline.
///  - [processQueue]  Procesar cola en ciclos (llamado por background worker o manualmente).
///  - [retryFailed]   Reintentar items fallidos.
///  - [getStats]      Obtener contadores para la UI.
class SyncManager {
  final SyncQueueRepository _repo;
  final ApiClient _apiClient;
  final NetworkInfo _networkInfo;
  final Logger _logger;

  static const _uuid = Uuid();

  SyncManager({
    required SyncQueueRepository repo,
    required ApiClient apiClient,
    required NetworkInfo networkInfo,
    required Logger logger,
  })  : _repo = repo,
        _apiClient = apiClient,
        _networkInfo = networkInfo,
        _logger = logger;

  // ─── Enqueue ───────────────────────────────────────────────────────────────

  /// Encola un elemento para sincronizar.
  ///
  /// [entityType]    'operation' | 'damaged_garment' | 'evidence'
  /// [entityLocalId] UUID local del registro
  /// [action]        'create' | 'update' | 'delete'
  /// [payload]       Datos a enviar a la API (se serializa a JSON)
  Future<void> enqueue({
    required String entityType,
    required String entityLocalId,
    required String action,
    required Map<String, dynamic> payload,
  }) async {
    final item = SyncItem(
      id: _uuid.v4(),
      entityType: entityType,
      entityLocalId: entityLocalId,
      action: action,
      payload: jsonEncode(payload),
      status: 'pending',
      retryCount: 0,
      createdAt: DateTime.now(),
    );
    await _repo.enqueue(item);
    _logger.d('[SyncManager] Enqueued $entityType/$action → ${item.id}');
  }

  // ─── Process ──────────────────────────────────────────────────────────────

  /// Ejecuta un ciclo completo de sincronización.
  ///
  /// Agrupa items pendientes por tipo de entidad y los envía en lote al servidor.
  /// Llamado por el background worker y por `triggerImmediateSync`.
  Future<SyncResult> processQueue() async {
    final isOnline = await _networkInfo.isConnected;
    if (!isOnline) {
      _logger.d('[SyncManager] Offline — skip processQueue');
      return SyncResult.offline();
    }

    final pending = await _repo.getPending();
    if (pending.isEmpty) {
      debugPrint('[SyncManager] Nothing to sync');
      _logger.d('[SyncManager] Nothing to sync');
      return SyncResult.empty();
    }

    debugPrint('[SyncManager] Processing ${pending.length} items (online=$isOnline)');

    int synced = 0;
    int failed = 0;
    bool deviceNotEnrolled = false;
    bool deviceRevoked = false;

    // ─── Operaciones ────────────────────────────────────────────────────────
    final operations =
        pending.where((i) => i.entityType == 'operation').toList();
    if (operations.isNotEmpty) {
      final r = await _syncBatch(
        items: operations,
        endpoint: ApiEndpoints.operationsBulk,
        payloadKey: 'operations',
      );
      synced += r.synced;
      failed += r.failed;
      deviceNotEnrolled = deviceNotEnrolled || r.deviceNotEnrolled;
      deviceRevoked = deviceRevoked || r.deviceRevoked;
    }

    // ─── Prendas dañadas ─────────────────────────────────────────────────────
    final damagedGarments =
        pending.where((i) => i.entityType == 'damaged_garment').toList();
    if (damagedGarments.isNotEmpty) {
      final r = await _syncBatch(
        items: damagedGarments,
        endpoint: ApiEndpoints.damagedGarmentsBulk,
        payloadKey: 'damaged_garments',
      );
      synced += r.synced;
      failed += r.failed;
      deviceNotEnrolled = deviceNotEnrolled || r.deviceNotEnrolled;
      deviceRevoked = deviceRevoked || r.deviceRevoked;
    }

    // ─── Evidencias (upload individual, se gestiona en Fase 9) ──────────────

    _logger.i('[SyncManager] Done — synced=$synced, failed=$failed');
    return SyncResult(
      synced: synced,
      failed: failed,
      deviceNotEnrolled: deviceNotEnrolled,
      deviceRevoked: deviceRevoked,
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Future<({int synced, int failed, bool deviceNotEnrolled, bool deviceRevoked})> _syncBatch({
    required List<SyncItem> items,
    required String endpoint,
    required String payloadKey,
  }) async {
    // Marcar todos como 'processing'
    for (final item in items) {
      await _repo.markProcessing(item.id);
    }

    try {
      final payloads = items
          .map((i) => jsonDecode(i.payload) as Map<String, dynamic>)
          .toList();

      debugPrint('[SyncManager] POST $endpoint → ${payloads.length} items');
      debugPrint('[SyncManager] payload: ${jsonEncode({payloadKey: payloads})}');

      final response = await _apiClient.post(endpoint, data: {payloadKey: payloads});
      debugPrint('[SyncManager] Response: ${response.data}');

      // Éxito — marcar todos completados
      for (final item in items) {
        await _repo.markCompleted(item.id);
      }
      return (synced: items.length, failed: 0, deviceNotEnrolled: false, deviceRevoked: false);
    } on DeviceNotEnrolledException catch (e, stack) {
      debugPrint('[SyncManager] ENROLLMENT REQUIRED $endpoint: $e');
      _logger.w('[SyncManager] Enrollment required in $endpoint: $e\n$stack');
      for (final item in items) {
        await _repo.markFailed(item.id, e.toString());
      }
      return (synced: 0, failed: items.length, deviceNotEnrolled: true, deviceRevoked: false);
    } on DeviceRevokedException catch (e, stack) {
      debugPrint('[SyncManager] DEVICE REVOKED $endpoint: $e');
      _logger.w('[SyncManager] Device revoked in $endpoint: $e\n$stack');
      for (final item in items) {
        await _repo.markFailed(item.id, e.toString());
      }
      return (synced: 0, failed: items.length, deviceNotEnrolled: false, deviceRevoked: true);
    } catch (e, stack) {
      debugPrint('[SyncManager] ERROR $endpoint: $e');
      _logger.e('[SyncManager] Batch $endpoint failed: $e\n$stack');
      for (final item in items) {
        await _repo.markFailed(item.id, e.toString());
      }
      return (synced: 0, failed: items.length, deviceNotEnrolled: false, deviceRevoked: false);
    }
  }

  // ─── Retry & Stats ────────────────────────────────────────────────────────

  /// Mueve todos los items 'failed' de vuelta a 'pending' para reintento.
  Future<void> retryFailed() => _repo.resetFailedItems();

  /// Estadísticas actuales de la cola.
  Future<SyncStats> getStats() => _repo.getStats();

  /// Limpia registros completados (ejecutar periódicamente).
  Future<void> clearCompleted() => _repo.clearCompleted();
}
