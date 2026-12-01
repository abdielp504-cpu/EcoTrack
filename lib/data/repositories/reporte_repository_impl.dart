// ignore_for_file: prefer_initializing_formals

import 'dart:async' show TimeoutException;
import 'dart:io' show SocketException;

import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart' as anterior;
import 'package:ecotrack_rutasegura/data/local/reporte_dao.dart' as local;
import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:ecotrack_rutasegura/data/remote/api_service.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositories/reporte_repository.dart';
import 'package:http/http.dart' as http;

class ReporteRepositoryImpl implements ReporteRepository {
  ReporteRepositoryImpl({
    required anterior.ReporteDao reporteDao,
    required ReporteRemoteSource reporteRemoteSource,
  }) : _dao = null,
       _api = null,
       _reporteDaoAnterior = reporteDao,
       _reporteRemoteSource = reporteRemoteSource,
       _token = 'token-demo';

  ReporteRepositoryImpl.conApi(
    local.ReporteDao dao,
    ApiService api, {
    String token = 'token-demo',
  }) : _dao = dao,
       _api = api,
       _reporteDaoAnterior = null,
       _reporteRemoteSource = null,
       _token = token;

  final local.ReporteDao? _dao;
  final ApiService? _api;
  final anterior.ReporteDao? _reporteDaoAnterior;
  final ReporteRemoteSource? _reporteRemoteSource;
  final String _token;

  void close() {
    if (_api != null) {
      _api.close();
    } else {
      _reporteRemoteSource!.close();
    }
  }

  @override
  Future<List<Reporte>> obtenerTodos() async {
    final modelos = _dao != null
        ? await _dao.obtenerTodos()
        : await _reporteDaoAnterior!.obtenerTodos();
    return modelos.map((modelo) => modelo.toEntity()).toList();
  }

  @override
  Future<void> agregar(Reporte reporte) => guardar(reporte);

  Future<void> guardar(Reporte reporte) async {
    final pendiente = ReporteModel.desdeEntidad(
      reporte.copiarCon(sincronizado: false),
    );
    if (_dao != null) {
      await _dao.insertar(pendiente);
    } else {
      await _reporteDaoAnterior!.insertar(pendiente);
    }
  }

  @override
  Future<List<Reporte>> obtenerPendientes() async {
    final modelos = _dao != null
        ? await _dao.obtenerNoSincronizados()
        : await _reporteDaoAnterior!.obtenerNoSincronizados();
    return modelos.map((modelo) => modelo.toEntity()).toList();
  }

  @override
  Future<int> sincronizar() async {
    final pendientes = _dao != null
        ? await _dao.obtenerNoSincronizados()
        : await _reporteDaoAnterior!.obtenerNoSincronizados();
    var sincronizados = 0;

    for (final modelo in pendientes) {
      final id = modelo.id;
      if (id == null) {
        throw StateError('Un reporte pendiente no tiene identificador.');
      }

      try {
        final enviado = _api != null
            ? await _api.enviarReporte(modelo.toMap(), _token)
            : await _enviarConFuenteAnterior(modelo);
        if (!enviado) {
          continue;
        }

        final filasMarcadas = _dao != null
            ? await _dao.marcarSincronizado(id)
            : await _reporteDaoAnterior!.marcarSincronizado(id);
        if (filasMarcadas > 0) {
          sincronizados++;
        }
      } on SocketException {
        return sincronizados;
      } on TimeoutException {
        return sincronizados;
      } on http.ClientException {
        return sincronizados;
      }
    }

    return sincronizados;
  }

  Future<bool> _enviarConFuenteAnterior(ReporteModel modelo) async {
    await _reporteRemoteSource!.subirReporte(modelo.toMap(), token: _token);
    return true;
  }
}
