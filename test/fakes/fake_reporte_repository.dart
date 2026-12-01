import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositories/reporte_repository.dart';

class FakeReporteRepository implements ReporteRepository {
  FakeReporteRepository([List<Reporte> reportes = const <Reporte>[]])
    : reportes = List<Reporte>.of(reportes);

  final List<Reporte> reportes;

  @override
  Future<void> agregar(Reporte reporte) async {
    reportes.add(reporte);
  }

  @override
  Future<List<Reporte>> obtenerTodos() async => List<Reporte>.of(reportes);

  @override
  Future<List<Reporte>> obtenerPendientes() async {
    return reportes.where((reporte) => !reporte.sincronizado).toList();
  }

  @override
  Future<int> sincronizar() async => (await obtenerPendientes()).length;
}
