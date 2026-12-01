import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_reporte_repository.dart';

class _FakeNotificador implements Notificador {
  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) async {}
}

void main() {
  test('filtrarPorPrioridad deja solo los reportes de esa prioridad', () async {
    // Arrange
    final repository = FakeReporteRepository([
      Reporte(
        codigo: 'ABC-1234',
        titulo: 'Prioridad baja',
        descripcion: 'Prioridad baja',
        categoria: 'Entrega',
        prioridad: 1,
        fecha: DateTime(2026, 11, 30),
        sincronizado: false,
      ),
      Reporte(
        codigo: 'DEF-5678',
        titulo: 'Prioridad alta',
        descripcion: 'Prioridad alta',
        categoria: 'Incidente',
        prioridad: 3,
        fecha: DateTime(2026, 11, 30),
        sincronizado: false,
      ),
    ]);
    final controller = ReporteController(
      reporteRepository: repository,
      notificador: _FakeNotificador(),
    );
    addTearDown(controller.dispose);
    await controller.cargar();

    // Act
    controller.filtrarPorPrioridad(3);

    // Assert
    expect(controller.reportes, hasLength(1));
    expect(controller.reportes.single.codigo, 'DEF-5678');
  });
}
