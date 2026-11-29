// ignore_for_file: prefer_initializing_formals

import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:flutter/foundation.dart';

class ReporteController extends ChangeNotifier {
  ReporteController({
    required ReporteDao reporteDao,
    required ReporteRemoteSource reporteRemoteSource,
  }) : _reporteDao = reporteDao,
       _reporteRemoteSource = reporteRemoteSource;

  final ReporteDao _reporteDao;
  final ReporteRemoteSource _reporteRemoteSource;

  final List<Reporte> _todos = <Reporte>[];
  List<Reporte> _reportes = <Reporte>[];
  bool _isLoading = false;
  String? _mensajeError;
  int? _prioridadFiltrada;

  List<Reporte> get reportes => List<Reporte>.unmodifiable(_reportes);
  bool get isLoading => _isLoading;
  String? get mensajeError => _mensajeError;

  Future<void> cargar() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _mensajeError = null;
    notifyListeners();

    try {
      final modelos = await _reporteDao.obtenerTodos();
      _todos
        ..clear()
        ..addAll(modelos.map((modelo) => modelo.toEntity()));
      _aplicarFiltro();
    } catch (error) {
      _mensajeError = 'No se pudieron cargar los reportes: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> agregar(Reporte reporte) async {
    _mensajeError = null;

    try {
      final modelo = ReporteModel.fromEntity(reporte);
      await _reporteDao.insertar(modelo);
      await cargar();
    } catch (error) {
      _mensajeError = 'No se pudo agregar el reporte: $error';
      notifyListeners();
    }
  }

  Future<void> sincronizar() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _mensajeError = null;
    notifyListeners();

    try {
      final pendientes = await _reporteDao.obtenerNoSincronizados();

      for (final reporte in pendientes) {
        await _reporteRemoteSource.subirReporte(reporte.toMap());

        final id = reporte.id;
        if (id != null) {
          await _reporteDao.marcarSincronizado(id);
        }
      }

      _isLoading = false;
      await cargar();
    } catch (error) {
      _mensajeError = 'No hay red o falló la sincronización: $error';
      _isLoading = false;
      notifyListeners();
    }
  }

  void filtrarPorPrioridad(int? prioridad) {
    if (_prioridadFiltrada == prioridad) {
      return;
    }

    _prioridadFiltrada = prioridad;
    _aplicarFiltro();
    notifyListeners();
  }

  void _aplicarFiltro() {
    final prioridad = _prioridadFiltrada;
    if (prioridad == null) {
      _reportes = List<Reporte>.from(_todos);
      return;
    }

    _reportes = _todos.where((reporte) {
      return reporte.prioridad == prioridad;
    }).toList();
  }
}
