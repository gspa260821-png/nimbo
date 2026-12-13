import 'package:flutter/foundation.dart';

import '../models/city.dart';
import '../services/preferences_service.dart';

/// Ciudades guardadas por el usuario, compartidas por todas las pantallas.
///
/// Cada cambio avisa a los widgets que escuchan (`notifyListeners`) y se
/// guarda en el dispositivo.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._preferences)
    : _cities = List.unmodifiable(_preferences.loadFavorites());

  final PreferencesService _preferences;
  List<City> _cities;

  List<City> get cities => _cities;

  bool contains(City city) => _cities.contains(city);

  Future<void> add(City city) async {
    if (contains(city)) return;
    await _update([..._cities, city]);
  }

  Future<void> remove(City city) async {
    if (!contains(city)) return;
    await _update(_cities.where((saved) => saved != city).toList());
  }

  Future<void> toggle(City city) => contains(city) ? remove(city) : add(city);

  /// Vuelve a poner una ciudad en la posición indicada (para "Deshacer").
  Future<void> insert(int index, City city) async {
    if (contains(city)) return;
    final position = index.clamp(0, _cities.length);
    await _update([..._cities]..insert(position, city));
  }

  Future<void> clear() => _update(const []);

  Future<void> _update(List<City> cities) {
    _cities = List.unmodifiable(cities);
    notifyListeners();
    return _preferences.saveFavorites(_cities);
  }
}
