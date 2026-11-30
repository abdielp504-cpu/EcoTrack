import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap y fromMap conservan todos los campos', () {
    // Arrange
    final original = ReporteModel(
      id: 12,
      codigo: 'ABC-1234',
      descripcion: 'Impacto detectado',
      prioridad: 3,
      fecha: DateTime(2026, 11, 30, 17, 45),
      sincronizado: true,
    );

    // Act
    final restaurado = ReporteModel.fromMap(original.toMap());

    // Assert
    expect(restaurado.id, original.id);
    expect(restaurado.codigo, original.codigo);
    expect(restaurado.descripcion, original.descripcion);
    expect(restaurado.prioridad, original.prioridad);
    expect(restaurado.fecha, original.fecha);
    expect(restaurado.sincronizado, original.sincronizado);
  });
}
