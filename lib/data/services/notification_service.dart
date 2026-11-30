import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService implements Notificador {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _idCanalEmergencias = 'ecotrack_emergencias';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _inicializado = false;
  bool _permisoConcedido = true;
  int _siguienteId = 0;

  Future<void> inicializar({bool solicitarPermiso = true}) async {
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
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _idCanalEmergencias,
          'Emergencias',
          description: 'Alertas de impacto y seguridad',
          importance: Importance.max,
        ),
      );
      _permisoConcedido = solicitarPermiso
          ? await android?.requestNotificationsPermission() ?? false
          : await android?.areNotificationsEnabled() ?? false;
    } else if (solicitarPermiso &&
        defaultTargetPlatform == TargetPlatform.iOS) {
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

  Future<void> mostrar({required String titulo, required String cuerpo}) async {
    if (!_inicializado) {
      throw StateError('Inicializa NotificationService antes de usarlo.');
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
          _idCanalEmergencias,
          'Emergencias',
          channelDescription: 'Alertas de impacto y seguridad',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) =>
      mostrar(titulo: titulo, cuerpo: cuerpo);
}
