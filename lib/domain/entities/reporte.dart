// ignore_for_file: prefer_initializing_formals

class Reporte {
  static const List<String> categorias = <String>[
    'Entrega',
    'Incidente',
    'Mantenimiento',
  ];

  static final RegExp _formatoCodigo = RegExp(r'^[A-Z]{3}-[0-9]{4}$');

  final int? _id;
  final String _codigo;
  final String _titulo;
  final String _descripcion;
  final String _categoria;
  final int _prioridad;
  final DateTime _fecha;
  final bool _sincronizado;

  Reporte({
    int? id,
    required String codigo,
    required String titulo,
    required String descripcion,
    required String categoria,
    required int prioridad,
    required DateTime fecha,
    required bool sincronizado,
  }) : _id = id,
       _codigo = codigo,
       _titulo = titulo,
       _descripcion = descripcion,
       _categoria = categoria,
       _prioridad = prioridad,
       _fecha = fecha,
       _sincronizado = sincronizado,
       assert(
         _formatoCodigo.hasMatch(codigo),
         'Formato inválido (ej. ABC-1234)',
       ),
       assert(categorias.contains(categoria), 'La categoría no es válida.'),
       assert(
         prioridad >= 1 && prioridad <= 3,
         'La prioridad debe estar entre 1 y 3.',
       );

  int? get id => _id;
  String get codigo => _codigo;
  String get titulo => _titulo;
  String get descripcion => _descripcion;
  String get categoria => _categoria;
  int get prioridad => _prioridad;
  DateTime get fecha => _fecha;
  bool get sincronizado => _sincronizado;

  bool get esUrgente => _prioridad == 3;

  Reporte copiarCon({
    int? id,
    String? codigo,
    String? titulo,
    String? descripcion,
    String? categoria,
    int? prioridad,
    DateTime? fecha,
    bool? sincronizado,
  }) {
    return Reporte(
      id: id ?? _id,
      codigo: codigo ?? _codigo,
      titulo: titulo ?? _titulo,
      descripcion: descripcion ?? _descripcion,
      categoria: categoria ?? _categoria,
      prioridad: prioridad ?? _prioridad,
      fecha: fecha ?? _fecha,
      sincronizado: sincronizado ?? _sincronizado,
    );
  }
}
