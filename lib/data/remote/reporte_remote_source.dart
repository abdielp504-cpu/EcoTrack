import 'dart:convert';

import 'package:http/http.dart' as http;

class ReporteRemoteSource {
  ReporteRemoteSource({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Uri _endpoint = Uri.parse('https://jsonplaceholder.typicode.com/posts');

  void close() {
    _client.close();
  }

  Future<void> subirReporte(
    Map<String, dynamic> reporte, {
    String token = 'demo-token',
  }) async {
    try {
      final response = await _client.post(
        _endpoint,
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(reporte),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'La API respondió con HTTP ${response.statusCode}.',
          _endpoint,
        );
      }
    } catch (_) {
      // Se propaga la excepción original para que el controlador gestione el fallo.
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> obtenerReportes({
    String token = 'demo-token',
  }) async {
    try {
      final response = await _client.get(
        _endpoint,
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'La API respondió con HTTP ${response.statusCode}.',
          _endpoint,
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('La respuesta REST debe ser una lista.');
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) => item.map((key, value) => MapEntry(key.toString(), value)),
          )
          .toList();
    } catch (_) {
      // Se propaga la excepción original para que el repositorio decida cómo manejarla.
      rethrow;
    }
  }
}
