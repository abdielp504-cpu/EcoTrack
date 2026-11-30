import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fakes.dart';

void main() {
  test('close libera el http.Client inyectado', () {
    // Arrange
    final client = TrackingHttpClient();
    final remoteSource = ReporteRemoteSource(client: client);

    // Act
    remoteSource.close();

    // Assert
    expect(client.isClosed, isTrue);
  });
}
