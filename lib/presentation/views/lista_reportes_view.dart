import 'dart:async';

import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/widgets/reporte_card.dart';
import 'package:flutter/material.dart';

class ListaReportesView extends StatefulWidget {
  const ListaReportesView({super.key, required this.controller});

  final ReporteController controller;

  @override
  State<ListaReportesView> createState() => _ListaReportesViewState();
}

class _ListaReportesViewState extends State<ListaReportesView> {
  bool _modoCatalogo = false;

  @override
  void initState() {
    super.initState();
    unawaited(widget.controller.cargar());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            actions: [
              IconButton(
                tooltip: _modoCatalogo
                    ? 'Volver a vista sliver'
                    : 'Ver catálogo',
                onPressed: () {
                  setState(() => _modoCatalogo = !_modoCatalogo);
                },
                icon: Icon(
                  _modoCatalogo ? Icons.view_agenda_outlined : Icons.grid_view,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Reportes EcoTrack'),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.tertiary,
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.eco_outlined,
                    size: 76,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, child) {
              final reportes = widget.controller.reportes;

              return SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('Todas'),
                            selected:
                                widget.controller.prioridadFiltrada == null,
                            onSelected: (_) =>
                                widget.controller.filtrarPorPrioridad(null),
                          ),
                          for (var prioridad = 1; prioridad <= 5; prioridad++)
                            FilterChip(
                              label: Text('Prioridad $prioridad'),
                              selected:
                                  widget.controller.prioridadFiltrada ==
                                  prioridad,
                              onSelected: (_) => widget.controller
                                  .filtrarPorPrioridad(prioridad),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.controller.mensajeError case final error?)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                  if (widget.controller.isLoading && reportes.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if (reportes.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No hay reportes para mostrar.'),
                        ),
                      ),
                    )
                  else if (_modoCatalogo)
                    SliverToBoxAdapter(
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 420,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.15,
                            ),
                        itemCount: reportes.length,
                        itemBuilder: (context, index) =>
                            ReporteCard(reporte: reportes[index]),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 420,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.15,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              ReporteCard(reporte: reportes[index]),
                          childCount: reportes.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
