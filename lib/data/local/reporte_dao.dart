import 'package:ecotrack_rutasegura/data/local/database_helper.dart';
import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:sqflite/sqflite.dart';

class ReporteDao {
  ReporteDao({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  static const List<String> _columnas = <String>[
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
    final datos = reporte.toMap()..remove('id');
    return db.insert('reportes', datos);
  }

  Future<List<ReporteModel>> obtenerTodos() async {
    final Database db = await _databaseHelper.database;
    final filas = await db.query(
      'reportes',
      columns: _columnas,
      orderBy: 'fecha DESC',
    );
    return filas.map(ReporteModel.fromMap).toList();
  }

  Future<ReporteModel?> obtenerPorCodigo(String codigo) async {
    final Database db = await _databaseHelper.database;
    final filas = await db.query(
      'reportes',
      columns: _columnas,
      where: 'codigo = ?',
      whereArgs: <Object>[codigo],
      limit: 1,
    );
    if (filas.isEmpty) {
      return null;
    }
    return ReporteModel.fromMap(filas.first);
  }

  Future<List<ReporteModel>> obtenerNoSincronizados() async {
    final Database db = await _databaseHelper.database;
    final filas = await db.query(
      'reportes',
      columns: _columnas,
      where: 'sincronizado = ?',
      whereArgs: <Object>[0],
    );
    return filas.map(ReporteModel.fromMap).toList();
  }

  Future<int> marcarSincronizado(int id) async {
    final Database db = await _databaseHelper.database;
    return db.update(
      'reportes',
      <String, Object>{'sincronizado': 1},
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }
}
