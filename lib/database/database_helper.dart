import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tarea.dart';
import '../models/linea_produccion.dart';
import '../models/trabajador.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'appmovil.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE lineas_produccion (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        activa INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE trabajadores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        codigo TEXT NOT NULL UNIQUE,
        activo INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE tareas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        estado INTEGER NOT NULL DEFAULT 0,
        prioridad INTEGER NOT NULL DEFAULT 1,
        linea_produccion_id INTEGER NOT NULL,
        trabajador_id INTEGER,
        fecha_creacion TEXT NOT NULL,
        fecha_actualizacion TEXT NOT NULL,
        fecha_completado TEXT,
        FOREIGN KEY (linea_produccion_id) REFERENCES lineas_produccion (id),
        FOREIGN KEY (trabajador_id) REFERENCES trabajadores (id)
      )
    ''');

    // Insert sample data
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // Sample production lines
    await db.insert('lineas_produccion', {
      'nombre': 'Línea A',
      'descripcion': 'Línea de ensamblaje principal',
      'activa': 1,
    });
    await db.insert('lineas_produccion', {
      'nombre': 'Línea B',
      'descripcion': 'Línea de acabados y empaque',
      'activa': 1,
    });
    await db.insert('lineas_produccion', {
      'nombre': 'Línea C',
      'descripcion': 'Línea de control de calidad',
      'activa': 1,
    });

    // Sample workers
    await db.insert('trabajadores', {
      'nombre': 'Juan',
      'apellido': 'García',
      'codigo': 'TRB001',
      'activo': 1,
    });
    await db.insert('trabajadores', {
      'nombre': 'María',
      'apellido': 'López',
      'codigo': 'TRB002',
      'activo': 1,
    });
    await db.insert('trabajadores', {
      'nombre': 'Carlos',
      'apellido': 'Martínez',
      'codigo': 'TRB003',
      'activo': 1,
    });
  }

  // ─── Tareas ────────────────────────────────────────────────────────────────

  Future<int> insertarTarea(Tarea tarea) async {
    final db = await database;
    final map = tarea.toMap();
    map.remove('id');
    return await db.insert('tareas', map);
  }

  Future<List<Tarea>> obtenerTareas({
    EstadoTarea? estado,
    int? lineaProduccionId,
    int? trabajadorId,
    Prioridad? prioridad,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (estado != null) {
      conditions.add('estado = ?');
      args.add(estado.index);
    }
    if (lineaProduccionId != null) {
      conditions.add('linea_produccion_id = ?');
      args.add(lineaProduccionId);
    }
    if (trabajadorId != null) {
      conditions.add('trabajador_id = ?');
      args.add(trabajadorId);
    }
    if (prioridad != null) {
      conditions.add('prioridad = ?');
      args.add(prioridad.index);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final List<Map<String, dynamic>> maps = await db.query(
      'tareas',
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'fecha_creacion DESC',
    );

    return maps.map(Tarea.fromMap).toList();
  }

  Future<Tarea?> obtenerTareaPorId(int id) async {
    final db = await database;
    final maps = await db.query('tareas', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Tarea.fromMap(maps.first);
  }

  Future<int> actualizarTarea(Tarea tarea) async {
    final db = await database;
    return await db.update(
      'tareas',
      tarea.toMap(),
      where: 'id = ?',
      whereArgs: [tarea.id],
    );
  }

  Future<int> eliminarTarea(int id) async {
    final db = await database;
    return await db.delete('tareas', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> obtenerEstadisticas() async {
    final db = await database;
    final result = <String, int>{};
    for (final estado in EstadoTarea.values) {
      final count = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM tareas WHERE estado = ?',
        [estado.index],
      ));
      result[estado.name] = count ?? 0;
    }
    result['total'] = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM tareas'),
        ) ??
        0;
    return result;
  }

  // ─── Líneas de Producción ──────────────────────────────────────────────────

  Future<int> insertarLineaProduccion(LineaProduccion linea) async {
    final db = await database;
    final map = linea.toMap();
    map.remove('id');
    return await db.insert('lineas_produccion', map);
  }

  Future<List<LineaProduccion>> obtenerLineasProduccion({
    bool soloActivas = false,
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'lineas_produccion',
      where: soloActivas ? 'activa = 1' : null,
      orderBy: 'nombre ASC',
    );
    return maps.map(LineaProduccion.fromMap).toList();
  }

  Future<int> actualizarLineaProduccion(LineaProduccion linea) async {
    final db = await database;
    return await db.update(
      'lineas_produccion',
      linea.toMap(),
      where: 'id = ?',
      whereArgs: [linea.id],
    );
  }

  Future<int> eliminarLineaProduccion(int id) async {
    final db = await database;
    return await db.delete(
      'lineas_produccion',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─── Trabajadores ──────────────────────────────────────────────────────────

  Future<int> insertarTrabajador(Trabajador trabajador) async {
    final db = await database;
    final map = trabajador.toMap();
    map.remove('id');
    return await db.insert('trabajadores', map);
  }

  Future<List<Trabajador>> obtenerTrabajadores({
    bool soloActivos = false,
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'trabajadores',
      where: soloActivos ? 'activo = 1' : null,
      orderBy: 'apellido ASC, nombre ASC',
    );
    return maps.map(Trabajador.fromMap).toList();
  }

  Future<int> actualizarTrabajador(Trabajador trabajador) async {
    final db = await database;
    return await db.update(
      'trabajadores',
      trabajador.toMap(),
      where: 'id = ?',
      whereArgs: [trabajador.id],
    );
  }

  Future<int> eliminarTrabajador(int id) async {
    final db = await database;
    return await db.delete(
      'trabajadores',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
