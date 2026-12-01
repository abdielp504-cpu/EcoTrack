import 'dart:async';

import 'package:ecotrack_rutasegura/data/local/reporte_dao.dart';
import 'package:ecotrack_rutasegura/data/remote/api_service.dart';
import 'package:ecotrack_rutasegura/data/repositories/reporte_repository_impl.dart';
import 'package:ecotrack_rutasegura/data/services/background_service.dart';
import 'package:ecotrack_rutasegura/data/services/notification_service.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/emergencia_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/emergencia_view.dart';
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

  final notificaciones = NotificationService.instance;
  await notificaciones.inicializar();
  await registrarTareaPeriodica();

  final reporteDao = ReporteDao();
  final apiService = ApiService();
  final reporteRepository = ReporteRepositoryImpl.conApi(
    reporteDao,
    apiService,
  );
  final reporteController = ReporteController(
    reporteRepository: reporteRepository,
    notificador: notificaciones,
  );
  final emergenciaController = EmergenciaController(notificaciones);

  runApp(
    MyApp(
      reporteController: reporteController,
      reporteRepository: reporteRepository,
      emergenciaController: emergenciaController,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.reporteController,
    required this.reporteRepository,
    required this.emergenciaController,
  });

  final ReporteController reporteController;
  final ReporteRepositoryImpl reporteRepository;
  final EmergenciaController emergenciaController;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _paginaSeleccionada = 0;
  late final ReporteController _reporteController;
  late final ReporteRepositoryImpl _reporteRepository;
  late final EmergenciaController _emergenciaController;

  @override
  void initState() {
    super.initState();
    _reporteController = widget.reporteController;
    _reporteRepository = widget.reporteRepository;
    _emergenciaController = widget.emergenciaController;
  }

  @override
  void dispose() {
    _reporteController.dispose();
    _emergenciaController.dispose();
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
              EmergenciaView(controller: _emergenciaController),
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
