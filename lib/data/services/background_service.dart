import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/data/repositories/reporte_repository_impl.dart';
import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

const String _tareaSincronizarReportes = 'sincronizarReportes';

Future<void> inicializarServicioEnSegundoPlano() async {
  await registrarTareaPeriodica();
}

Future<void> registrarTareaPeriodica() async {
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'ecotrack-sincronizacion-reportes',
    _tareaSincronizarReportes,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
  );
}

// El pragma mantiene este punto de entrada visible para el isolate nativo.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _tareaSincronizarReportes) {
      return true;
    }
    debugPrint('Iniciando la sincronización periódica de reportes.');
    return _sincronizarReportesPendientes();
  });
}

Future<bool> _sincronizarReportesPendientes() async {
  final repository = ReporteRepositoryImpl(
    reporteDao: ReporteDao(),
    reporteRemoteSource: ReporteRemoteSource(),
  );

  try {
    final cantidadSincronizada = await repository.sincronizar();
    final notificaciones = NotificationService.instance;
    try {
      await notificaciones.inicializar(solicitarPermiso: false);
      await notificaciones.mostrar(
        titulo: 'Sincronización completada',
        cuerpo: 'Se sincronizaron $cantidadSincronizada reportes.',
      );
    } catch (error, stackTrace) {
      debugPrint(
        'No se pudo mostrar la notificación de sincronización: '
        '$error\n$stackTrace',
      );
    }
    return true;
  } catch (error, stackTrace) {
    debugPrint('Falló la sincronización en segundo plano: $error\n$stackTrace');
    return false;
  } finally {
    repository.close();
  }
}
