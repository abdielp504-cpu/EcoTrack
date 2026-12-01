import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _postsUri = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts',
  );

  final http.Client _client;

  void close() {
    _client.close();
  }

  Future<List<Map<String, dynamic>>> obtenerDatos(String token) async {
    final uri = _postsUri.replace(
      queryParameters: <String, String>{'_limit': '10'},
    );

    try {
      final response = await _client.get(
        uri,
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw http.ClientException(
          'La API respondió con HTTP ${response.statusCode}.',
          uri,
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('La respuesta REST debe ser una lista.');
      }

      return decoded.map((item) {
        if (item is! Map) {
          throw const FormatException(
            'Cada elemento de la respuesta REST debe ser un objeto.',
          );
        }
        return Map<String, dynamic>.from(item);
      }).toList();
    } catch (_) {
      rethrow;
    }
  }

  Future<bool> enviarReporte(Map<String, dynamic> datos, String token) async {
    try {
      final response = await _client.post(
        _postsUri,
        headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(datos),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'La API respondió con HTTP ${response.statusCode}.',
          _postsUri,
        );
      }

      return true;
    } catch (_) {
      rethrow;
    }
  }
}
