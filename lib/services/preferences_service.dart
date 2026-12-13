import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/measurement_units.dart';

/// Guarda en el dispositivo las ciudades favoritas y las unidades elegidas.
class PreferencesService {
  PreferencesService(this._preferences);

  final SharedPreferences _preferences;

  static const _favoritesKey = 'favorite_cities';
  static const _temperatureUnitKey = 'temperature_unit';
  static const _windSpeedUnitKey = 'wind_speed_unit';

  /// Ciudad que aparece la primera vez que se abre la app.
  static const defaultCities = [
    City(
      id: 3657509,
      name: 'Guayaquil',
      latitude: -2.19616,
      longitude: -79.88621,
      country: 'Ecuador',
      countryCode: 'EC',
      region: 'Guayas',
      timezone: 'America/Guayaquil',
      population: 2723665,
      elevation: 14,
    ),
  ];

  /// Ciudades guardadas. Si nunca se guardó nada, devuelve [defaultCities];
  /// si lo guardado está dañado, una lista vacía.
  List<City> loadFavorites() {
    final saved = _preferences.getString(_favoritesKey);
    if (saved == null) return defaultCities;
    try {
      final items = jsonDecode(saved) as List;
      return [
        for (final item in items) City.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> saveFavorites(List<City> cities) {
    final encoded = jsonEncode([for (final city in cities) city.toJson()]);
    return _preferences.setString(_favoritesKey, encoded);
  }

  TemperatureUnit loadTemperatureUnit() =>
      _enumByName(TemperatureUnit.values, _temperatureUnitKey) ??
      TemperatureUnit.celsius;

  Future<void> saveTemperatureUnit(TemperatureUnit unit) =>
      _preferences.setString(_temperatureUnitKey, unit.name);

  WindSpeedUnit loadWindSpeedUnit() =>
      _enumByName(WindSpeedUnit.values, _windSpeedUnitKey) ??
      WindSpeedUnit.kilometersPerHour;

  Future<void> saveWindSpeedUnit(WindSpeedUnit unit) =>
      _preferences.setString(_windSpeedUnitKey, unit.name);

  T? _enumByName<T extends Enum>(List<T> values, String key) {
    final name = _preferences.getString(key);
    return values.where((value) => value.name == name).firstOrNull;
  }
}
