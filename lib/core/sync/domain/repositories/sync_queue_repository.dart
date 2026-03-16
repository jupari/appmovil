import 'package:sysworks_talleres/core/sync/domain/entities/sync_item.dart';
import 'package:sysworks_talleres/core/sync/domain/entities/sync_stats.dart';

/// Contrato del repositorio de la cola de sincronización.
abstract interface class SyncQueueRepository {
  /// Encola un nuevo elemento para sincronizar.
  Future<void> enqueue(SyncItem item);

  /// Retorna hasta [limit] elementos con status='pending', ordenados por createdAt.
  Future<List<SyncItem>> getPending({int limit = 50});

  /// Retorna todos los elementos con status='failed' que pueden reintentarse.
  Future<List<SyncItem>> getFailed();

  /// Marca un elemento como 'processing'.
  Future<void> markProcessing(String id);

  /// Marca un elemento como 'completed'.
  Future<void> markCompleted(String id);

  /// Marca un elemento como 'failed' e incrementa retryCount.
  /// Si retryCount ya alcanzó el máximo, el status pasa a 'permanent_failed'.
  Future<void> markFailed(String id, String error);

  /// Resetea todos los 'failed' a 'pending' para reintentar.
  Future<void> resetFailedItems();

  /// Estadísticas rápidas de la cola.
  Future<SyncStats> getStats();

  /// Elimina todos los elementos completados (limpieza periódica).
  Future<void> clearCompleted();

  /// Cuenta items con status='failed' + 'pending' para badges en la UI.
  Future<int> countOutstanding();

  /// Cuenta items creados hoy por tipo de entidad (todos los status).
  Future<int> countTodayByType(String entityType);
}
