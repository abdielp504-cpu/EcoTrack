import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';

abstract class ReporteRepository {
  Future<List<Reporte>> obtenerTodos();

  Future<void> guardar(Reporte reporte);

  Future<int> sincronizar();
}
