import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/data/repositories/reporte_repository_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

const String _tareaSincronizarReportes = 'sincronizarReportes';

Future<void> inicializarServicioEnSegundoPlano() async {
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'ecotrack-sincronizacion-reportes',
    _tareaSincronizarReportes,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
  );
}

// El pragma evita que el tree shaker elimine este punto de entrada usado por el isolate nativo.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _tareaSincronizarReportes) {
      return true;
    }
    return _sincronizarReportesPendientes();
  });
}

Future<bool> _sincronizarReportesPendientes() async {
  final repository = ReporteRepositoryImpl(
    reporteDao: ReporteDao(),
    reporteRemoteSource: ReporteRemoteSource(),
  );

  try {
    await repository.sincronizar();
    return true;
  } catch (error, stackTrace) {
    debugPrint('Falló la sincronización en segundo plano: $error\n$stackTrace');
    return false;
  } finally {
    repository.close();
  }
}
