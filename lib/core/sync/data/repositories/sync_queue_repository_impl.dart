import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/core/storage/database/sync_database.dart';
import 'package:sysworks_talleres/core/sync/domain/entities/sync_item.dart';
import 'package:sysworks_talleres/core/sync/domain/entities/sync_stats.dart';
import 'package:sysworks_talleres/core/sync/domain/repositories/sync_queue_repository.dart';

class SyncQueueRepositoryImpl implements SyncQueueRepository {
  final SyncDatabase _db;
  final SharedPreferences _prefs;

  static const _kLastSyncAt = 'sync_last_sync_at';
  static const _table = SyncDatabase.tableSyncQueue;

  SyncQueueRepositoryImpl({
    required SyncDatabase db,
    required SharedPreferences prefs,
  })  : _db = db,
        _prefs = prefs;

  // ─── Write ──────────────────────────────────────────────────────────────────

  @override
  Future<void> enqueue(SyncItem item) async {
    final db = await _db.database;
    await db.insert(
      _table,
      _toRow(item),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> markProcessing(String id) async {
    final db = await _db.database;
    await db.update(
      _table,
      {
        'status': 'processing',
        'last_attempt_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markCompleted(String id) async {
    final db = await _db.database;
    await db.update(
      _table,
      {'status': 'completed'},
      where: 'id = ?',
      whereArgs: [id],
    );
    // Actualizar timestamp de última sincronización exitosa
    await _prefs.setString(_kLastSyncAt, DateTime.now().toIso8601String());
  }

  @override
  Future<void> markFailed(String id, String error) async {
    final db = await _db.database;
    // Obtener retryCount actual
    final rows = await db.query(
      _table,
      columns: ['retry_count'],
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return;

    final currentRetries = (rows.first['retry_count'] as int? ?? 0);
    final newRetries = currentRetries + 1;
    final isPermanentFail = newRetries >= AppConstants.syncRetryMaxAttempts;

    await db.update(
      _table,
      {
        'status': isPermanentFail ? 'permanent_failed' : 'failed',
        'retry_count': newRetries,
        'last_attempt_at': DateTime.now().toIso8601String(),
        'error_message': error,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> resetFailedItems() async {
    final db = await _db.database;
    await db.update(
      _table,
      {'status': 'pending', 'error_message': null},
      where: "status = 'failed'",
    );
  }

  @override
  Future<void> clearCompleted() async {
    final db = await _db.database;
    await db.delete(
      _table,
      where: "status = 'completed'",
    );
  }

  // ─── Read ───────────────────────────────────────────────────────────────────

  @override
  Future<List<SyncItem>> getPending({int limit = 50}) async {
    final db = await _db.database;
    final rows = await db.query(
      _table,
      where: "status = 'pending'",
      orderBy: 'created_at ASC',
      limit: limit,
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<List<SyncItem>> getFailed() async {
    final db = await _db.database;
    final rows = await db.query(
      _table,
      where: "status = 'failed'",
      orderBy: 'created_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<SyncStats> getStats() async {
    final db = await _db.database;

    final counts = await db.rawQuery('''
      SELECT status, COUNT(*) as cnt
      FROM $_table
      WHERE status IN ('pending', 'failed', 'processing')
      GROUP BY status
    ''');

    int pending = 0;
    int failed = 0;
    int processing = 0;

    for (final row in counts) {
      final status = row['status'] as String;
      final count = row['cnt'] as int;
      switch (status) {
        case 'pending':
          pending = count;
        case 'failed':
          failed = count;
        case 'processing':
          processing = count;
      }
    }

    final lastSyncStr = _prefs.getString(_kLastSyncAt);
    final lastSyncAt =
        lastSyncStr != null ? DateTime.tryParse(lastSyncStr) : null;

    return SyncStats(
      pendingCount: pending,
      failedCount: failed,
      processingCount: processing,
      lastSyncAt: lastSyncAt,
    );
  }

  @override
  Future<int> countOutstanding() async {
    final db = await _db.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as cnt FROM $_table WHERE status IN ('pending','failed','processing')",
    );
    return (result.first['cnt'] as int? ?? 0);
  }

  @override
  Future<int> countTodayByType(String entityType) async {
    final db = await _db.database;
    final todayStart = DateTime.now().copyWith(
      hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0,
    ).toIso8601String();
    final result = await db.rawQuery(
      "SELECT COUNT(*) as cnt FROM $_table WHERE entity_type = ? AND created_at >= ?",
      [entityType, todayStart],
    );
    return (result.first['cnt'] as int? ?? 0);
  }

  // ─── Serialization ──────────────────────────────────────────────────────────

  Map<String, dynamic> _toRow(SyncItem item) => {
        'id': item.id,
        'entity_type': item.entityType,
        'entity_local_id': item.entityLocalId,
        'action': item.action,
        'payload': item.payload,
        'status': item.status,
        'retry_count': item.retryCount,
        'last_attempt_at': item.lastAttemptAt?.toIso8601String(),
        'error_message': item.errorMessage,
        'created_at': item.createdAt.toIso8601String(),
      };

  SyncItem _fromRow(Map<String, dynamic> row) => SyncItem(
        id: row['id'] as String,
        entityType: row['entity_type'] as String,
        entityLocalId: row['entity_local_id'] as String,
        action: row['action'] as String,
        payload: row['payload'] as String,
        status: row['status'] as String,
        retryCount: row['retry_count'] as int,
        lastAttemptAt: row['last_attempt_at'] != null
            ? DateTime.tryParse(row['last_attempt_at'] as String)
            : null,
        errorMessage: row['error_message'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
}
