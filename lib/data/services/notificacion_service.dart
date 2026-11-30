import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacionService implements Notificador {
  NotificacionService._();

  static final NotificacionService instance = NotificacionService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _inicializado = false;
  bool _permisoConcedido = true;
  int _siguienteId = 0;

  Future<void> inicializar() async {
    if (_inicializado) return;

    final inicializacionCorrecta = await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (inicializacionCorrecta != true) {
      throw StateError('No se pudo inicializar el servicio de notificaciones.');
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      _permisoConcedido =
          await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      _permisoConcedido =
          await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }

    _inicializado = true;
    if (!_permisoConcedido) {
      debugPrint('El permiso de notificaciones fue denegado.');
    }
  }

  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) async {
    if (!_inicializado) {
      throw StateError('Inicializa NotificacionService antes de usarlo.');
    }
    if (!_permisoConcedido) {
      throw StateError('No se concedió permiso para mostrar notificaciones.');
    }

    await _plugin.show(
      _siguienteId++,
      titulo,
      cuerpo,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'ecotrack_notificaciones',
          'Notificaciones de EcoTrack',
          channelDescription: 'Avisos y alertas de EcoTrack',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
