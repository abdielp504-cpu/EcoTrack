import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:ecotrack_rutasegura/domain/services/notificador.dart';

class NotificacionService implements Notificador {
  NotificacionService._();

  static final NotificacionService instance = NotificacionService._();

  final NotificationService _servicio = NotificationService.instance;

  Future<void> inicializar({bool solicitarPermiso = true}) =>
      _servicio.inicializar(solicitarPermiso: solicitarPermiso);

  Future<void> mostrar({required String titulo, required String cuerpo}) =>
      _servicio.mostrar(titulo: titulo, cuerpo: cuerpo);

  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) =>
      _servicio.mostrarNotificacion(titulo, cuerpo);
}
