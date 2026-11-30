import 'dart:async';

import 'package:ecotrack_rutasegura/data/dao/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/remote/reporte_remote_source.dart';
import 'package:ecotrack_rutasegura/data/repositories/reporte_repository_impl.dart';
import 'package:ecotrack_rutasegura/data/services/background_service.dart';
import 'package:ecotrack_rutasegura/data/services/notificacion_service.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/alerta_impacto_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/alerta_impacto_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/formulario_reporte_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/lista_reportes_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };

  await NotificacionService.instance.inicializar();
  await inicializarServicioEnSegundoPlano();

  final reporteDao = ReporteDao();
  final reporteRemoteSource = ReporteRemoteSource();
  final reporteRepository = ReporteRepositoryImpl(
    reporteDao: reporteDao,
    reporteRemoteSource: reporteRemoteSource,
  );
  final reporteController = ReporteController(
    reporteRepository: reporteRepository,
    notificador: NotificacionService.instance,
  );
  final alertaImpactoController = AlertaImpactoController();

  runApp(
    MyApp(
      reporteController: reporteController,
      reporteRepository: reporteRepository,
      alertaImpactoController: alertaImpactoController,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.reporteController,
    required this.reporteRepository,
    required this.alertaImpactoController,
  });

  final ReporteController reporteController;
  final ReporteRepositoryImpl reporteRepository;
  final AlertaImpactoController alertaImpactoController;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _paginaSeleccionada = 0;
  late final ReporteController _reporteController;
  late final ReporteRepositoryImpl _reporteRepository;
  late final AlertaImpactoController _alertaImpactoController;

  @override
  void initState() {
    super.initState();
    _reporteController = widget.reporteController;
    _reporteRepository = widget.reporteRepository;
    _alertaImpactoController = widget.alertaImpactoController;
  }

  @override
  void dispose() {
    _reporteController.dispose();
    _alertaImpactoController.dispose();
    _reporteRepository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Builder(
        builder: (context) => Scaffold(
          body: IndexedStack(
            index: _paginaSeleccionada,
            children: [
              ListaReportesView(controller: _reporteController),
              AlertaImpactoView(controller: _alertaImpactoController),
            ],
          ),
          floatingActionButton: _paginaSeleccionada == 0
              ? FloatingActionButton.extended(
                  onPressed: () => _abrirFormulario(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo reporte'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _paginaSeleccionada,
            onDestinationSelected: (index) {
              setState(() => _paginaSeleccionada = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Reportes',
              ),
              NavigationDestination(
                icon: Icon(Icons.warning_amber_outlined),
                selectedIcon: Icon(Icons.warning_amber),
                label: 'Impacto',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _abrirFormulario(BuildContext context) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => FormularioReporteView(controller: _reporteController),
        ),
      ),
    );
  }
}
