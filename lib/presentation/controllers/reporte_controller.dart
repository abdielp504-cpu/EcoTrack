// ignore_for_file: prefer_initializing_formals

import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositories/reporte_repository.dart';
import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:flutter/foundation.dart';

class ReporteController extends ChangeNotifier {
  ReporteController({
    required ReporteRepository reporteRepository,
    required Notificador notificador,
  }) : _reporteRepository = reporteRepository,
       _notificador = notificador;

  final ReporteRepository _reporteRepository;
  final Notificador _notificador;

  final List<Reporte> _todos = <Reporte>[];
  List<Reporte> _reportes = <Reporte>[];
  bool _isLoading = false;
  String? _mensajeError;
  int? _prioridadFiltrada;

  List<Reporte> get reportes => List<Reporte>.unmodifiable(_reportes);
  bool get isLoading => _isLoading;
  String? get mensajeError => _mensajeError;
  int? get prioridadFiltrada => _prioridadFiltrada;

  Future<void> cargar() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _mensajeError = null;
    notifyListeners();

    try {
      _todos
        ..clear()
        ..addAll(await _reporteRepository.obtenerTodos());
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
      await _reporteRepository.agregar(reporte);
      await cargar();
      await _notificador.mostrarNotificacion(
        'Reporte registrado',
        'Se guardó el reporte ${reporte.codigo}.',
      );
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
      final cantidad = await _reporteRepository.sincronizar();
      _isLoading = false;
      await cargar();
      await _notificador.mostrarNotificacion(
        'Sincronización completada',
        'Se sincronizaron $cantidad reportes.',
      );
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
