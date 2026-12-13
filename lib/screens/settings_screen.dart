import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/measurement_units.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/section_title.dart';

/// Preferencias de unidades y datos guardados.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SettingsScreen());

  static const _sectionPadding = EdgeInsets.fromLTRB(4, 16, 4, 8);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final savedCities = context.select<FavoritesProvider, int>(
      (favorites) => favorites.cities.length,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('Unidades', padding: _sectionPadding),
          _UnitSelector<TemperatureUnit>(
            title: 'Temperatura',
            values: TemperatureUnit.values,
            selected: settings.units.temperature,
            labelOf: (unit) => unit.symbol,
            onChanged: settings.setTemperatureUnit,
          ),
          _UnitSelector<WindSpeedUnit>(
            title: 'Velocidad del viento',
            values: WindSpeedUnit.values,
            selected: settings.units.windSpeed,
            labelOf: (unit) => unit.symbol,
            onChanged: settings.setWindSpeedUnit,
          ),
          const SectionTitle('Datos', padding: _sectionPadding),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Borrar ciudades guardadas'),
              subtitle: Text(
                savedCities == 1
                    ? '1 ciudad guardada'
                    : '$savedCities ciudades guardadas',
              ),
              enabled: savedCities > 0,
              onTap: () => _confirmClear(context),
            ),
          ),
          const SectionTitle('Acerca de', padding: _sectionPadding),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('Nimbo'),
                  subtitle: Text('Versión 1.0.0 · Clima por ciudad'),
                ),
                ListTile(
                  leading: Icon(Icons.public_rounded),
                  title: Text('Datos meteorológicos'),
                  subtitle: Text('Open-Meteo.com · Licencia CC BY 4.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Borrar tus ciudades?'),
        content: const Text(
          'Se quitarán todas las ciudades guardadas. '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<FavoritesProvider>().clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Se borraron tus ciudades guardadas')),
      );
  }
}

class _UnitSelector<T> extends StatelessWidget {
  const _UnitSelector({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<T>(
                segments: [
                  for (final value in values)
                    ButtonSegment(value: value, label: Text(labelOf(value))),
                ],
                selected: {selected},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => onChanged(selection.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
