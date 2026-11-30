import 'package:audioplayers/audioplayers.dart';
import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositories/reporte_repository.dart';
import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class FakeReporteRepository extends Fake implements ReporteRepository {
  final List<Reporte> reportes = <Reporte>[];

  @override
  Future<void> agregar(Reporte reporte) async {
    reportes.add(reporte);
  }

  @override
  Future<List<Reporte>> obtenerTodos() async {
    return List<Reporte>.of(reportes);
  }

  @override
  Future<List<Reporte>> obtenerPendientes() async {
    return reportes.where((reporte) => !reporte.sincronizado).toList();
  }

  @override
  Future<int> sincronizar() async => (await obtenerPendientes()).length;
}

class FakeNotificador extends Fake implements Notificador {
  String? ultimoTitulo;
  String? ultimoCuerpo;

  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) async {
    ultimoTitulo = titulo;
    ultimoCuerpo = cuerpo;
  }
}

class TrackingHttpClient extends Fake implements http.Client {
  bool isClosed = false;

  @override
  void close() {
    isClosed = true;
  }
}

class FakeAudioPlayer extends Fake implements AudioPlayer {
  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {}

  @override
  Future<void> dispose() async {}
}
