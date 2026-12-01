import 'package:ecotrack_rutasegura/presentation/controllers/emergencia_controller.dart';
import 'package:flutter/material.dart';

class EmergenciaView extends StatefulWidget {
  const EmergenciaView({super.key, required this.controller});

  final EmergenciaController controller;

  @override
  State<EmergenciaView> createState() => _EmergenciaViewState();
}

class _EmergenciaViewState extends State<EmergenciaView> {
  @override
  void initState() {
    super.initState();
    widget.controller.iniciar();
  }

  @override
  void dispose() {
    widget.controller.cancelar();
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
                      content: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '¡ALERTA DE IMPACTO!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '¡Impacto detectado! Verifica que estés bien.',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: widget.controller.silenciarAlerta,
                          child: const Text(
                            'Silenciar',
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
