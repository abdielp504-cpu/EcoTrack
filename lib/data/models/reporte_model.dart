import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';

class ReporteModel extends Reporte {
  ReporteModel({
    super.id,
    required super.codigo,
    required super.descripcion,
    required super.prioridad,
    required super.fecha,
    required super.sincronizado,
  });

  factory ReporteModel.fromEntity(Reporte reporte) {
    return ReporteModel(
      id: reporte.id,
      codigo: reporte.codigo,
      descripcion: reporte.descripcion,
      prioridad: reporte.prioridad,
      fecha: reporte.fecha,
      sincronizado: reporte.sincronizado,
    );
  }

  factory ReporteModel.fromMap(Map<String, dynamic> map) {
    return ReporteModel(
      id: map['id'] as int?,
      codigo: map['codigo'] as String,
      descripcion: map['descripcion'] as String,
      prioridad: map['prioridad'] as int,
      fecha: DateTime.parse(map['fecha'] as String),
      sincronizado: (map['sincronizado'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'codigo': codigo,
      'descripcion': descripcion,
      'prioridad': prioridad,
      'fecha': fecha.toIso8601String(),
      'sincronizado': sincronizado ? 1 : 0,
    };
  }

  Reporte toEntity() {
    return Reporte(
      id: id,
      codigo: codigo,
      descripcion: descripcion,
      prioridad: prioridad,
      fecha: fecha,
      sincronizado: sincronizado,
    );
  }
}
