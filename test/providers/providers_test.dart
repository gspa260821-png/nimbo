import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/models/city.dart';
import 'package:nimbo/models/measurement_units.dart';
import 'package:nimbo/providers/favorites_provider.dart';
import 'package:nimbo/providers/settings_provider.dart';
import 'package:nimbo/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

void main() {
  const quito = City(id: 1, name: 'Quito', latitude: -0.2, longitude: -78.5);
  const cuenca = City(id: 2, name: 'Cuenca', latitude: -2.9, longitude: -79.0);
  const loja = City(id: 3, name: 'Loja', latitude: -4.0, longitude: -79.2);

  late SharedPreferences preferences;
  late int notifications;

  setUp(() async {
    preferences = await mockPreferences({'favorite_cities': '[]'});
    notifications = 0;
  });

  group('FavoritesProvider', () {
    late FavoritesProvider favorites;

    setUp(() {
      favorites = FavoritesProvider(PreferencesService(preferences))
        ..addListener(() => notifications++);
    });

    test('agregar avisa a las pantallas y guarda en el dispositivo', () async {
      await favorites.add(quito);

      expect(favorites.cities, [quito]);
      expect(notifications, 1);
      expect(PreferencesService(preferences).loadFavorites(), [quito]);
    });

    test('no duplica una ciudad ya guardada', () async {
      await favorites.add(quito);
      await favorites.add(quito);

      expect(favorites.cities, [quito]);
      expect(notifications, 1);
    });

    test('toggle guarda y luego quita', () async {
      await favorites.toggle(quito);
      expect(favorites.contains(quito), isTrue);

      await favorites.toggle(quito);
      expect(favorites.contains(quito), isFalse);
      expect(notifications, 2);
    });

    test('insert devuelve la ciudad a su posición (Deshacer)', () async {
      await favorites.add(quito);
      await favorites.add(cuenca);
      await favorites.add(loja);
      await favorites.remove(cuenca);

      await favorites.insert(1, cuenca);

      expect(favorites.cities, [quito, cuenca, loja]);
    });

    test('clear borra todo', () async {
      await favorites.add(quito);
      await favorites.clear();

      expect(favorites.cities, isEmpty);
      expect(PreferencesService(preferences).loadFavorites(), isEmpty);
    });

    test('la lista no se puede modificar desde fuera', () {
      expect(() => favorites.cities.add(quito), throwsUnsupportedError);
    });
  });

  group('SettingsProvider', () {
    late SettingsProvider settings;

    setUp(() {
      settings = SettingsProvider(PreferencesService(preferences))
        ..addListener(() => notifications++);
    });

    test('empieza con °C y km/h', () {
      expect(settings.units, const MeasurementUnits());
    });

    test('cambiar la unidad avisa y se recuerda al reabrir', () async {
      await settings.setTemperatureUnit(TemperatureUnit.fahrenheit);
      await settings.setWindSpeedUnit(WindSpeedUnit.milesPerHour);

      expect(notifications, 2);
      final reopened = SettingsProvider(PreferencesService(preferences));
      expect(reopened.units.temperature, TemperatureUnit.fahrenheit);
      expect(reopened.units.windSpeed, WindSpeedUnit.milesPerHour);
    });

    test('elegir la misma unidad no avisa', () async {
      await settings.setTemperatureUnit(TemperatureUnit.celsius);

      expect(notifications, 0);
    });
  });
}
