import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../utils/formatters.dart';
import 'favorite_button.dart';

/// Resultado de la búsqueda de ciudades.
class CityResultTile extends StatelessWidget {
  const CityResultTile({super.key, required this.city, required this.onTap});

  final City city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final population = city.population;
    final details = [
      if (city.location.isNotEmpty) city.location,
      if (population != null && population > 0) formatPopulation(population),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        leading: CircleAvatar(child: Text(city.countryCode ?? '?')),
        title: Text(city.name),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: FavoriteButton(city: city),
        onTap: onTap,
      ),
    );
  }
}
