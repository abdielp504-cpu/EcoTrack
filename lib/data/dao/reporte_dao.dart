import 'package:ecotrack_rutasegura/data/dao/database_helper.dart';
import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:sqflite/sqflite.dart';

class ReporteDao {
  ReporteDao({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  static const _columnas = <String>[
    'id',
    'codigo',
    'titulo',
    'descripcion',
    'categoria',
    'prioridad',
    'fecha',
    'sincronizado',
  ];

  final DatabaseHelper _databaseHelper;

  Future<int> insertar(ReporteModel reporte) async {
    final Database db = await _databaseHelper.database;
    final map = reporte.toMap();
    map.remove('id');
    return db.insert('reportes', map);
  }

  Future<List<ReporteModel>> obtenerTodos() async {
    final Database db = await _databaseHelper.database;
    final rows = await db.query(
      'reportes',
      columns: _columnas,
      orderBy: 'fecha DESC',
    );
    return rows.map(ReporteModel.fromMap).toList();
  }

  Future<List<ReporteModel>> obtenerNoSincronizados() async {
    final Database db = await _databaseHelper.database;
    final rows = await db.query(
      'reportes',
      columns: _columnas,
      // whereArgs evita SQL dinámico e impide la inyección al pasar el valor como parámetro.
      where: 'sincronizado = ?',
      whereArgs: <Object>[0],
    );
    return rows.map(ReporteModel.fromMap).toList();
  }

  Future<int> marcarSincronizado(int id) async {
    final Database db = await _databaseHelper.database;
    // whereArgs conserva el ? fuera de la cadena y evita interpolar el identificador.
    return db.update(
      'reportes',
      <String, Object>{'sincronizado': 1},
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  Future<int> eliminar(int id) async {
    final Database db = await _databaseHelper.database;
    // El parámetro posicional se usa con whereArgs, sin concatenar el valor al SQL.
    return db.delete('reportes', where: 'id = ?', whereArgs: <Object>[id]);
  }
}
