import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Reporte', () {
    test('lanza AssertionError si el código está vacío', () {
      // Arrange
      final fecha = DateTime(2026, 11, 30);

      // Act
      Reporte crearReporteConCodigoVacio() {
        return Reporte(
          codigo: '',
          titulo: 'Reporte',
          descripcion: 'Impacto detectado',
          categoria: 'Incidente',
          prioridad: 2,
          fecha: fecha,
          sincronizado: false,
        );
      }

      // Assert
      expect(crearReporteConCodigoVacio, throwsA(isA<AssertionError>()));
    });

    test('esUrgente es true con prioridad 3', () {
      // Arrange
      final reporte = Reporte(
        codigo: 'ABC-1234',
        titulo: 'Impacto',
        descripcion: 'Impacto detectado',
        categoria: 'Incidente',
        prioridad: 3,
        fecha: DateTime(2026, 11, 30),
        sincronizado: false,
      );

      // Act
      final esUrgente = reporte.esUrgente;

      // Assert
      expect(esUrgente, isTrue);
    });
  });
}
