import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/emergencia_controller.dart';

export 'emergencia_controller.dart' show EmergenciaController;

class AlertaImpactoController extends EmergenciaController {
  AlertaImpactoController({super.notificador, super.player})
    : super(NotificationService.instance);
}
