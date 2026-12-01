import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/alerta_impacto_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/alerta_impacto_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/formulario_reporte_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/lista_reportes_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fakes.dart';

void main() {
  testWidgets('enviar permanece deshabilitado hasta aceptar los términos', (
    tester,
  ) async {
    // Arrange
    final controller = ReporteController(
      reporteRepository: FakeReporteRepository(),
      notificador: FakeNotificador(),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: FormularioReporteView(controller: controller)),
    );

    // Act
    await tester.enterText(find.byKey(const Key('campo_codigo')), 'ABC-1234');
    await tester.enterText(find.byKey(const Key('campo_titulo')), 'Impacto');
    await tester.enterText(
      find.byKey(const Key('campo_descripcion')),
      'Impacto detectado',
    );
    await tester.tap(find.byKey(const Key('campo_categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Incidente').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('campo_prioridad')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').last);
    await tester.pump();

    final botonAntesDeAceptar = tester.widget<FilledButton>(
      find.byKey(const Key('btn_enviar')),
    );

    // Assert
    expect(botonAntesDeAceptar.onPressed, isNull);

    // Act
    await tester.tap(find.byKey(const Key('chk_terminos')));
    await tester.pump();

    // Assert
    final botonTrasAceptar = tester.widget<FilledButton>(
      find.byKey(const Key('btn_enviar')),
    );
    expect(botonTrasAceptar.onPressed, isNotNull);
  });

  testWidgets('Simular impacto muestra la alerta visual', (tester) async {
    // Arrange
    final controller = AlertaImpactoController(player: FakeAudioPlayer());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: AlertaImpactoView(controller: controller)),
    );

    // Act
    await tester.tap(find.text('Simular impacto'));
    await tester.pump();

    // Assert
    expect(
      find.text('¡Impacto detectado! Verifica que estés bien.'),
      findsOneWidget,
    );
  });

  testWidgets('el AppBar alterna la lista al catálogo', (tester) async {
    // Arrange
    final repository = FakeReporteRepository()
      ..reportes.add(
        Reporte(
          id: 1,
          codigo: 'ABC-1234',
          titulo: 'Reporte para probar el catálogo',
          descripcion: 'Reporte para probar el catálogo',
          categoria: 'Entrega',
          prioridad: 2,
          fecha: DateTime(2026, 11, 29),
          sincronizado: false,
        ),
      );
    final controller = ReporteController(
      reporteRepository: repository,
      notificador: FakeNotificador(),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: ListaReportesView(controller: controller)),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byTooltip('Ver catálogo'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('ABC-1234'), findsOneWidget);
  });
}
