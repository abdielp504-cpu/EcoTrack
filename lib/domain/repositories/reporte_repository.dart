import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';

abstract class ReporteRepository {
  Future<List<Reporte>> obtenerTodos();

  Future<void> agregar(Reporte reporte);

  Future<List<Reporte>> obtenerPendientes();

  Future<int> sincronizar();
}
