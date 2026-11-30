import 'dart:async';

import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class EmergenciaController extends ChangeNotifier {
  EmergenciaController(NotificationService notificaciones)
    : _notificaciones = notificaciones;

  static const double _umbralImpacto = 15.0;

  final NotificationService _notificaciones;
  StreamSubscription<AccelerometerEvent>? _suscripcionAcelerometro;
  bool _alertaActiva = false;
  bool _disposed = false;
  String? _mensajeError;

  bool get alertaActiva => _alertaActiva;
  String? get mensajeError => _mensajeError;

  void iniciar() {
    if (_disposed || _suscripcionAcelerometro != null) return;

    _suscripcionAcelerometro = accelerometerEventStream().listen(
      (evento) {
        if (evento.x.abs() > _umbralImpacto ||
            evento.y.abs() > _umbralImpacto ||
            evento.z.abs() > _umbralImpacto) {
          _dispararAlerta();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        _actualizarError('No se pudo leer el acelerómetro: $error');
        debugPrint('Error del acelerómetro: $error\n$stackTrace');
      },
    );
  }

  void simularImpacto() {
    _dispararAlerta();
  }

  void silenciarAlerta() {
    if (!_alertaActiva) return;
    _alertaActiva = false;
    notifyListeners();
  }

  void cancelar() {
    final suscripcion = _suscripcionAcelerometro;
    _suscripcionAcelerometro = null;
    if (suscripcion != null) {
      unawaited(_cancelarSuscripcion(suscripcion));
    }
  }

  void _dispararAlerta() {
    if (_disposed || _alertaActiva) return;
    _alertaActiva = true;
    notifyListeners();
    unawaited(_mostrarNotificacion());
  }

  Future<void> _mostrarNotificacion() async {
    try {
      await _notificaciones.mostrar(
        titulo: '¡Alerta de impacto!',
        cuerpo: 'Se detectó una sacudida. Verifica que estés bien.',
      );
    } catch (error, stackTrace) {
      _actualizarError('No se pudo mostrar la notificación: $error');
      debugPrint('Error de notificación: $error\n$stackTrace');
    }
  }

  Future<void> _cancelarSuscripcion(
    StreamSubscription<AccelerometerEvent> suscripcion,
  ) async {
    try {
      await suscripcion.cancel();
    } catch (error, stackTrace) {
      _actualizarError('No se pudo cancelar el acelerómetro: $error');
      debugPrint('Error al cancelar acelerómetro: $error\n$stackTrace');
    }
  }

  void _actualizarError(String mensaje) {
    if (_disposed || _mensajeError == mensaje) return;
    _mensajeError = mensaje;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    cancelar();
    super.dispose();
  }
}
