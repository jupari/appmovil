import 'package:equatable/equatable.dart';

/// Resumen del estado de la cola de sincronización.
class SyncStats extends Equatable {
  final int pendingCount;
  final int failedCount;
  final int processingCount;
  final DateTime? lastSyncAt;

  const SyncStats({
    required this.pendingCount,
    required this.failedCount,
    required this.processingCount,
    this.lastSyncAt,
  });

  factory SyncStats.empty() => const SyncStats(
        pendingCount: 0,
        failedCount: 0,
        processingCount: 0,
      );

  bool get hasPending => pendingCount > 0;
  bool get hasFailed => failedCount > 0;
  bool get isClean => pendingCount == 0 && failedCount == 0;
  int get totalOutstanding => pendingCount + failedCount + processingCount;

  @override
  List<Object?> get props =>
      [pendingCount, failedCount, processingCount, lastSyncAt];
}
