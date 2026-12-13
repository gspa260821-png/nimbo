import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/favorites_provider.dart';

/// Corazón para guardar o quitar una ciudad de "Mis ciudades".
///
/// Usa `context.select` para reconstruirse solo cuando cambia el estado
/// de esta ciudad, no cada vez que cambia cualquier favorito.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.city, this.color});

  final City city;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesProvider, bool>(
      (favorites) => favorites.contains(city),
    );
    return IconButton(
      tooltip: isFavorite
          ? 'Quitar de mis ciudades'
          : 'Guardar en mis ciudades',
      isSelected: isFavorite,
      color: color,
      icon: const Icon(Icons.favorite_border_rounded),
      selectedIcon: const Icon(Icons.favorite_rounded),
      onPressed: () => _toggle(context, isFavorite),
    );
  }

  void _toggle(BuildContext context, bool wasFavorite) {
    context.read<FavoritesProvider>().toggle(city);
    final message = wasFavorite
        ? '${city.name} se quitó de tus ciudades'
        : '${city.name} se guardó en tus ciudades';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
