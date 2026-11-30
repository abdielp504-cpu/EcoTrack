import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class AlertaImpactoController extends ChangeNotifier {
  AlertaImpactoController({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  static const double _umbralImpacto = 15.0;
  static const Duration _cooldownSonido = Duration(seconds: 3);

  final AudioPlayer _player;
  StreamSubscription<AccelerometerEvent>? _suscripcionAcelerometro;
  DateTime? _ultimoSonido;
  bool _alertaActiva = false;
  bool _escuchando = false;
  bool _disposed = false;
  String? _mensajeError;

  bool get alertaActiva => _alertaActiva;
  String? get mensajeError => _mensajeError;

  void iniciar() {
    if (_disposed || _suscripcionAcelerometro != null) return;

    _escuchando = true;
    _suscripcionAcelerometro = accelerometerEventStream().listen(
      (evento) {
        if (!_escuchando) return;
        if (evento.x.abs() > _umbralImpacto ||
            evento.y.abs() > _umbralImpacto ||
            evento.z.abs() > _umbralImpacto) {
          _activarAlerta();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        _actualizarError('No se pudo leer el acelerómetro: $error');
      },
    );
  }

  void simularImpacto() {
    _activarAlerta();
  }

  void detener() {
    _escuchando = false;
    final suscripcion = _suscripcionAcelerometro;
    _suscripcionAcelerometro = null;
    unawaited(suscripcion?.cancel());
  }

  void descartarAlerta() {
    if (!_alertaActiva) return;
    _alertaActiva = false;
    notifyListeners();
  }

  void _activarAlerta() {
    if (!_alertaActiva) {
      _alertaActiva = true;
      notifyListeners();
    }

    final ahora = DateTime.now();
    final ultimoSonido = _ultimoSonido;
    if (ultimoSonido != null &&
        ahora.difference(ultimoSonido) < _cooldownSonido) {
      return;
    }

    _ultimoSonido = ahora;
    unawaited(_reproducirSonido());
  }

  Future<void> _reproducirSonido() async {
    try {
      await _player.play(AssetSource('audio/alerta_impacto.wav'));
    } catch (error) {
      _actualizarError('No se pudo reproducir la alerta: $error');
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
    // Cancelar la suscripción y liberar el reproductor evita fugas al cerrar la vista.
    detener();
    unawaited(_player.dispose());
    super.dispose();
  }
}
