import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:flutter/material.dart';

class ReporteCard extends StatelessWidget {
  const ReporteCard({super.key, required this.reporte});

  final Reporte reporte;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reporte.codigo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                reporte.descripcion,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: Chip(
                    label: Text('Prioridad ${reporte.prioridad}'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const Spacer(),
                Icon(
                  reporte.sincronizado ? Icons.cloud_done : Icons.cloud_upload,
                  size: 18,
                  color: reporte.sincronizado
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    reporte.sincronizado ? 'Sincronizado' : 'Pendiente',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
