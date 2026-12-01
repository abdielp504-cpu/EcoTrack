import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    final existingDatabase = _database;
    if (existingDatabase != null) {
      return existingDatabase;
    }

    _database = await _abrirBase();
    return _database!;
  }

  Future<Database> _abrirBase() async {
    final databasePath = await getDatabasesPath();
    final fullPath = path.join(databasePath, 'ecotrack.db');

    return openDatabase(
      fullPath,
      version: 2,
      onCreate: (Database db, int version) => _crearTablaReportes(db),
      onUpgrade: (Database db, int versionAnterior, int versionNueva) async {
        // Se recrea la tabla para quitar esquemas antiguos incompatibles.
        await db.execute('DROP TABLE IF EXISTS reportes');
        await _crearTablaReportes(db);
      },
    );
  }
}

Future<void> _crearTablaReportes(Database db) async {
  await db.execute('''
    CREATE TABLE reportes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      codigo TEXT NOT NULL,
      titulo TEXT NOT NULL,
      descripcion TEXT NOT NULL,
      categoria TEXT NOT NULL,
      prioridad INTEGER NOT NULL,
      fecha TEXT NOT NULL,
      sincronizado INTEGER NOT NULL DEFAULT 0
    )
  ''');
}
