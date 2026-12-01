import 'package:ecotrack_rutasegura/presentation/controllers/emergencia_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/emergencia_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/formulario_reporte_view.dart';
import 'package:ecotrack_rutasegura/presentation/views/lista_reportes_view.dart';
import 'package:flutter/material.dart';

class NavigationView extends StatefulWidget {
  const NavigationView({
    super.key,
    required this.reporteController,
    required this.emergenciaController,
  });

  final ReporteController reporteController;
  final EmergenciaController emergenciaController;

  @override
  State<NavigationView> createState() => _NavigationViewState();
}

class _NavigationViewState extends State<NavigationView> {
  int _paginaSeleccionada = 0;

  Widget _crearVistaSeleccionada() {
    switch (_paginaSeleccionada) {
      case 1:
        return FormularioReporteView(controller: widget.reporteController);
      case 2:
        return EmergenciaView(controller: widget.emergenciaController);
      default:
        return ListaReportesView(controller: widget.reporteController);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _crearVistaSeleccionada(),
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
            icon: Icon(Icons.note_add_outlined),
            selectedIcon: Icon(Icons.note_add),
            label: 'Nuevo reporte',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_amber),
            label: 'Emergencia',
          ),
        ],
      ),
    );
  }
}
