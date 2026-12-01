import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class EmergenciaController extends ChangeNotifier {
  EmergenciaController(
    NotificationService notificaciones, {
    Notificador? notificador,
    AudioPlayer? player,
  }) : _notificaciones = notificador ?? notificaciones {
    _player = player;
  }

  static const double _umbralImpacto = 15.0;
  static const Duration _cooldownAlerta = Duration(seconds: 5);

  final Notificador _notificaciones;
  StreamSubscription<AccelerometerEvent>? _suscripcionAcelerometro;
  AudioPlayer? _player;
  DateTime? _ultimaAlerta;
  bool _alertaActiva = false;
  bool _disposed = false;
  String? _mensajeError;

  bool get alertaActiva => _alertaActiva;
  String? get mensajeError => _mensajeError;

  void iniciar() {
    if (_disposed || _suscripcionAcelerometro != null) return;

    _player ??= AudioPlayer();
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
    final player = _player;
    if (player != null) {
      unawaited(_detenerReproductor(player));
    }
  }

  void cancelar() {
    final suscripcion = _suscripcionAcelerometro;
    _suscripcionAcelerometro = null;
    if (suscripcion != null) {
      unawaited(_cancelarSuscripcion(suscripcion));
    }

    final player = _player;
    _player = null;
    if (player != null) {
      unawaited(_liberarReproductor(player));
    }
  }

  void detener() => cancelar();

  void descartarAlerta() => silenciarAlerta();

  void _dispararAlerta() {
    if (_disposed || _alertaActiva) return;
    _alertaActiva = true;
    notifyListeners();

    final ahora = DateTime.now();
    final ultimaAlerta = _ultimaAlerta;
    // El enfriamiento evita repetir sonidos y notificaciones, no la alerta visual.
    if (ultimaAlerta != null &&
        ahora.difference(ultimaAlerta) < _cooldownAlerta) {
      return;
    }
    _ultimaAlerta = ahora;

    unawaited(_mostrarNotificacion());

    final player = _player;
    if (player != null) {
      unawaited(_reproducirSonido(player));
    }
  }

  Future<void> _mostrarNotificacion() async {
    try {
      await _notificaciones.mostrarNotificacion(
        '¡Alerta de impacto!',
        'Se detectó una sacudida. Verifica que estés bien.',
      );
    } catch (error, stackTrace) {
      _actualizarError('No se pudo mostrar la notificación: $error');
      debugPrint('Error de notificación: $error\n$stackTrace');
    }
  }

  Future<void> _reproducirSonido(AudioPlayer player) async {
    try {
      await player.play(AssetSource('audio/alerta.mp3'));
    } catch (error, stackTrace) {
      _actualizarError('No se pudo reproducir la alerta: $error');
      debugPrint('Error de audio: $error\n$stackTrace');
    }
  }

  Future<void> _detenerReproductor(AudioPlayer player) async {
    try {
      await player.stop();
    } catch (error, stackTrace) {
      _actualizarError('No se pudo silenciar la alerta: $error');
      debugPrint('Error al silenciar audio: $error\n$stackTrace');
    }
  }

  Future<void> _liberarReproductor(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (error, stackTrace) {
      _actualizarError('No se pudo liberar el reproductor: $error');
      debugPrint('Error al liberar audio: $error\n$stackTrace');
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
