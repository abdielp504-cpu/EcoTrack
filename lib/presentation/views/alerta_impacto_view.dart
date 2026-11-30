import 'package:ecotrack_rutasegura/presentation/controllers/alerta_impacto_controller.dart';
import 'package:flutter/material.dart';

class AlertaImpactoView extends StatefulWidget {
  const AlertaImpactoView({super.key, required this.controller});

  final AlertaImpactoController controller;

  @override
  State<AlertaImpactoView> createState() => _AlertaImpactoViewState();
}

class _AlertaImpactoViewState extends State<AlertaImpactoView> {
  @override
  void initState() {
    super.initState();
    widget.controller.iniciar();
  }

  @override
  void dispose() {
    widget.controller.detener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerta de impacto')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, child) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.controller.alertaActiva)
                    MaterialBanner(
                      backgroundColor: Colors.red.shade700,
                      leading: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                      ),
                      content: const Text(
                        '¡Impacto detectado! Verifica que estés bien.',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: widget.controller.descartarAlerta,
                          child: const Text(
                            'Descartar',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  if (widget.controller.mensajeError case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: widget.controller.simularImpacto,
                    icon: const Icon(Icons.vibration),
                    label: const Text('Simular impacto'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
