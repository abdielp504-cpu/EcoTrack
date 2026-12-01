import 'package:ecotrack_rutasegura/data/models/reporte_model.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap y fromMap conservan todos los campos', () {
    // Arrange
    final original = ReporteModel(
      id: 12,
      codigo: 'ABC-1234',
      titulo: 'Impacto',
      descripcion: 'Impacto detectado',
      categoria: 'Incidente',
      prioridad: 3,
      fecha: DateTime(2026, 11, 30, 17, 45),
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
    expect(original.toMap().keys, <String>{
      'id',
      'codigo',
      'titulo',
      'descripcion',
      'categoria',
      'prioridad',
      'fecha',
      'sincronizado',
    });
  });

  test('desdeEntidad conserva los campos del contrato', () {
    final entidad = Reporte(
      id: 4,
      codigo: 'ABC-1234',
      titulo: 'Bache',
      descripcion: 'Bache en la ruta',
      categoria: 'Mantenimiento',
      prioridad: 2,
      fecha: DateTime(2026, 11, 30),
      sincronizado: false,
    );

    final modelo = ReporteModel.desdeEntidad(entidad);

    expect(modelo.toMap(), ReporteModel.fromMap(modelo.toMap()).toMap());
    expect(modelo.titulo, entidad.titulo);
    expect(modelo.categoria, entidad.categoria);
  });
}
