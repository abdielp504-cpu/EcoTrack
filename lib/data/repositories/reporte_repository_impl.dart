// ignore_for_file: prefer_initializing_formals

import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositories/reporte_repository.dart';

class ReporteRepositoryImpl implements ReporteRepository {
  ReporteRepositoryImpl({
    required ReporteDao reporteDao,
    required ReporteRemoteSource reporteRemoteSource,
  }) : _reporteDao = reporteDao,
       _reporteRemoteSource = reporteRemoteSource;

  final ReporteDao _reporteDao;
  final ReporteRemoteSource _reporteRemoteSource;

  void close() {
    _reporteRemoteSource.close();
  }

  @override
  Future<List<Reporte>> obtenerTodos() async {
    final modelos = await _reporteDao.obtenerTodos();
    return modelos.map((modelo) => modelo.toEntity()).toList();
  }

  @override
  Future<void> agregar(Reporte reporte) async {
    await _reporteDao.insertar(ReporteModel.fromEntity(reporte));
  }

  @override
  Future<List<Reporte>> obtenerPendientes() async {
    final modelos = await _reporteDao.obtenerNoSincronizados();
    return modelos.map((modelo) => modelo.toEntity()).toList();
  }

  @override
  Future<int> sincronizar() async {
    final pendientes = await _reporteDao.obtenerNoSincronizados();

    for (final modelo in pendientes) {
      final id = modelo.id;
      if (id == null) {
        throw StateError('Un reporte pendiente no tiene identificador.');
      }

      await _reporteRemoteSource.subirReporte(modelo.toMap());
      await _reporteDao.marcarSincronizado(id);
    }

    return pendientes.length;
  }
}
