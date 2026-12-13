import 'package:material_ui/material_ui.dart';

import '../services/weather_exception.dart';
import '../utils/formatters.dart';

/// Encabezado de la lista de inicio: hora de la última actualización o,
/// si la última actualización falló, el motivo y un botón para reintentar.
class RefreshStatus extends StatelessWidget {
  const RefreshStatus({
    super.key,
    required this.updatedAt,
    required this.error,
    required this.onRetry,
  });

  final DateTime? updatedAt;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = this.error;

    if (error != null) {
      return Card(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        color: theme.colorScheme.errorContainer,
        child: ListTile(
          leading: Icon(
            Icons.cloud_off_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          title: Text(
            errorMessage(error),
            style: TextStyle(color: theme.colorScheme.onErrorContainer),
          ),
          trailing: TextButton(
            onPressed: onRetry,
            child: const Text('Reintentar'),
          ),
        ),
      );
    }

    final updatedAt = this.updatedAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Text(
        updatedAt == null
            ? 'Desliza una ciudad hacia la izquierda para quitarla'
            : 'Actualizado a las ${formatHour(updatedAt)} · '
                  'desliza una ciudad hacia la izquierda para quitarla',
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}
