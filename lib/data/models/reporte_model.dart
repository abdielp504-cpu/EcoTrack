import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';

class ReporteModel extends Reporte {
  ReporteModel({
    super.id,
    required super.codigo,
    required super.titulo,
    required super.descripcion,
    required super.categoria,
    required super.prioridad,
    required super.fecha,
    required super.sincronizado,
  });

  factory ReporteModel.desdeEntidad(Reporte reporte) {
    return ReporteModel(
      id: reporte.id,
      codigo: reporte.codigo,
      titulo: reporte.titulo,
      descripcion: reporte.descripcion,
      categoria: reporte.categoria,
      prioridad: reporte.prioridad,
      fecha: reporte.fecha,
      sincronizado: reporte.sincronizado,
    );
  }

  factory ReporteModel.fromEntity(Reporte reporte) {
    return ReporteModel.desdeEntidad(reporte);
  }

  factory ReporteModel.fromMap(Map<String, dynamic> mapa) {
    return ReporteModel(
      id: mapa['id'] as int?,
      codigo: mapa['codigo'] as String,
      titulo: mapa['titulo'] as String,
      descripcion: mapa['descripcion'] as String,
      categoria: mapa['categoria'] as String,
      prioridad: mapa['prioridad'] as int,
      fecha: DateTime.parse(mapa['fecha'] as String),
      sincronizado: (mapa['sincronizado'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'codigo': codigo,
      'titulo': titulo,
      'descripcion': descripcion,
      'categoria': categoria,
      'prioridad': prioridad,
      'fecha': fecha.toIso8601String(),
      'sincronizado': sincronizado ? 1 : 0,
    };
  }

  Reporte toEntity() {
    return Reporte(
      id: id,
      codigo: codigo,
      titulo: titulo,
      descripcion: descripcion,
      categoria: categoria,
      prioridad: prioridad,
      fecha: fecha,
      sincronizado: sincronizado,
    );
  }
}
