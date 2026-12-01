import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fakes.dart';

void main() {
  group('Reporte', () {
    test('lanza AssertionError si la prioridad es inválida', () {
      // Arrange
      final fecha = DateTime(2026, 11, 29);

      // Act
      Reporte crearReporteInvalido() {
        return Reporte(
          codigo: 'ABC-1234',
          titulo: 'Impacto',
          descripcion: 'Impacto detectado',
          categoria: 'Incidente',
          prioridad: 6,
          fecha: fecha,
          sincronizado: false,
        );
      }

      // Assert
      expect(crearReporteInvalido, throwsA(isA<AssertionError>()));
    });

    test('ReporteModel convierte a Map y vuelve sin perder datos', () {
      // Arrange
      final original = ReporteModel(
        id: 7,
        codigo: 'ABC-1234',
        titulo: 'Impacto',
        descripcion: 'Impacto detectado',
        categoria: 'Incidente',
        prioridad: 3,
        fecha: DateTime(2026, 11, 29, 12, 30),
        sincronizado: true,
      );

      // Act
      final restaurado = ReporteModel.fromMap(original.toMap());

      // Assert
      expect(restaurado.id, original.id);
      expect(restaurado.codigo, original.codigo);
      expect(restaurado.titulo, original.titulo);
      expect(restaurado.descripcion, original.descripcion);
      expect(restaurado.categoria, original.categoria);
      expect(restaurado.prioridad, original.prioridad);
      expect(restaurado.fecha, original.fecha);
      expect(restaurado.sincronizado, original.sincronizado);
    });
  });

  test(
    'ReporteController agrega un reporte y notifica a sus listeners',
    () async {
      // Arrange
      final repository = FakeReporteRepository();
      final notificador = FakeNotificador();
      final controller = ReporteController(
        reporteRepository: repository,
        notificador: notificador,
      );
      var notificaciones = 0;
      controller.addListener(() => notificaciones++);
      final reporte = Reporte(
        codigo: 'ABC-1234',
        titulo: 'Impacto',
        descripcion: 'Impacto detectado',
        categoria: 'Incidente',
        prioridad: 3,
        fecha: DateTime(2026, 11, 29),
        sincronizado: false,
      );

      // Act
      await controller.agregar(reporte);

      // Assert
      expect(repository.reportes.single.codigo, 'ABC-1234');
      expect(controller.reportes, hasLength(1));
      expect(notificaciones, greaterThan(0));
      expect(notificador.ultimoTitulo, 'Reporte registrado');
      controller.dispose();
    },
  );
}
