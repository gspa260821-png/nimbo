import 'package:material_ui/material_ui.dart';

/// Estado inicial de la búsqueda: explica qué hacer y ofrece atajos.
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({super.key, required this.onSelected});

  static const cities = [
    'Guayaquil',
    'Quito',
    'Cuenca',
    'Bogotá',
    'Lima',
    'Madrid',
  ];

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(
          Icons.travel_explore_rounded,
          size: 64,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Escribe una ciudad para ver su clima',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Puedes filtrar por país con su código, por ejemplo EC para Ecuador.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Text('Prueba con:', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final city in cities)
              ActionChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(city),
                onPressed: () => onSelected(city),
              ),
          ],
        ),
      ],
    );
  }
}
