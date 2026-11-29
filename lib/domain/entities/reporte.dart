// ignore_for_file: prefer_initializing_formals

class Reporte {
  final int? _id;
  final String _codigo;
  final String _descripcion;
  final int _prioridad;
  final DateTime _fecha;
  final bool _sincronizado;

  Reporte({
    int? id,
    required String codigo,
    required String descripcion,
    required int prioridad,
    required DateTime fecha,
    required bool sincronizado,
  }) : _id = id,
       _codigo = codigo,
       _descripcion = descripcion,
       _prioridad = prioridad,
       _fecha = fecha,
       _sincronizado = sincronizado,
       assert(codigo.trim().isNotEmpty, 'El código no puede estar vacío.'),
       assert(
         prioridad >= 1 && prioridad <= 5,
         'La prioridad debe estar entre 1 y 5.',
       );

  int? get id => _id;
  String get codigo => _codigo;
  String get descripcion => _descripcion;
  int get prioridad => _prioridad;
  DateTime get fecha => _fecha;
  bool get sincronizado => _sincronizado;

  bool get esUrgente => _prioridad >= 4;
}
