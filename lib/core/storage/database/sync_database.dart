import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Base de datos SQLite para la cola de sincronización offline.
/// Usa sqflite directamente (sin ORM) para evitar code generation.
class SyncDatabase {
  static const _dbName = 'sysworks_sync.db';
  static const _dbVersion = 1;
  static const tableSyncQueue = 'sync_queue';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final path = p.join(docsDir.path, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableSyncQueue (
        id             TEXT PRIMARY KEY,
        entity_type    TEXT NOT NULL,
        entity_local_id TEXT NOT NULL,
        action         TEXT NOT NULL,
        payload        TEXT NOT NULL,
        status         TEXT NOT NULL DEFAULT 'pending',
        retry_count    INTEGER NOT NULL DEFAULT 0,
        last_attempt_at TEXT,
        error_message  TEXT,
        created_at     TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_sync_status ON $tableSyncQueue(status)',
    );
    await db.execute(
      'CREATE INDEX idx_sync_created ON $tableSyncQueue(created_at)',
    );
  }

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
