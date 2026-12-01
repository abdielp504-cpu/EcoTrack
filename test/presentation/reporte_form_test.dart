import 'package:ecotrack_rutasegura/domain/services/notificador.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/formulario_reporte_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_reporte_repository.dart';

class _FakeNotificador implements Notificador {
  @override
  Future<void> mostrarNotificacion(String titulo, String cuerpo) async {}
}

void main() {
  testWidgets('el formulario vacío mantiene deshabilitado el envío', (
    tester,
  ) async {
    final repositorio = FakeReporteRepository();
    final controlador = ReporteController(
      reporteRepository: repositorio,
      notificador: _FakeNotificador(),
    );
    addTearDown(controlador.dispose);

    await tester.pumpWidget(
      MaterialApp(home: FormularioReporteView(controller: controlador)),
    );

    final botonEnviar = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Enviar reporte'),
    );
    expect(botonEnviar.onPressed, isNull);
    expect(repositorio.reportes, isEmpty);
  });

  testWidgets('muestra el formato requerido para un código inválido', (
    tester,
  ) async {
    final controlador = ReporteController(
      reporteRepository: FakeReporteRepository(),
      notificador: _FakeNotificador(),
    );
    addTearDown(controlador.dispose);

    await tester.pumpWidget(
      MaterialApp(home: FormularioReporteView(controller: controlador)),
    );
    await tester.enterText(find.byKey(const Key('campo_codigo')), 'abc');
    await tester.pump();

    expect(find.text('Formato inválido (ej. ABC-1234)'), findsOneWidget);
  });

  testWidgets('envía un reporte válido y limpia el formulario', (tester) async {
    final repositorio = FakeReporteRepository();
    final controlador = ReporteController(
      reporteRepository: repositorio,
      notificador: _FakeNotificador(),
    );
    addTearDown(controlador.dispose);

    await tester.pumpWidget(
      MaterialApp(home: FormularioReporteView(controller: controlador)),
    );

    final codigo = find.byKey(const Key('campo_codigo'));
    final titulo = find.byKey(const Key('campo_titulo'));
    final descripcion = find.byKey(const Key('campo_descripcion'));
    await tester.enterText(codigo, 'ABC-1234');
    await tester.enterText(titulo, 'Bache');
    await tester.enterText(descripcion, 'Bache en la ruta');

    await tester.tap(find.byKey(const Key('campo_categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mantenimiento').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('campo_prioridad')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('chk_terminos')));
    await tester.pump();

    final botonEnviar = tester.widget<FilledButton>(
      find.byKey(const Key('btn_enviar')),
    );
    expect(botonEnviar.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('btn_enviar')));
    await tester.pumpAndSettle();

    expect(repositorio.reportes, hasLength(1));
    expect(repositorio.reportes.single.codigo, 'ABC-1234');
    expect(repositorio.reportes.single.titulo, 'Bache');
    expect(repositorio.reportes.single.descripcion, 'Bache en la ruta');
    expect(repositorio.reportes.single.categoria, 'Mantenimiento');
    expect(repositorio.reportes.single.prioridad, 3);
    expect(tester.widget<TextFormField>(codigo).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(titulo).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(descripcion).controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
