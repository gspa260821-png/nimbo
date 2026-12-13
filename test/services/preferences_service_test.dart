import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/models/city.dart';
import 'package:nimbo/models/measurement_units.dart';
import 'package:nimbo/services/preferences_service.dart';

import '../helpers/test_helpers.dart';

void main() {
  const quito = City(
    id: 3652462,
    name: 'Quito',
    latitude: -0.22985,
    longitude: -78.52495,
    country: 'Ecuador',
  );

  test('la primera vez muestra Guayaquil', () async {
    final service = PreferencesService(await mockPreferences());

    expect(service.loadFavorites(), PreferencesService.defaultCities);
  });

  test('guarda las ciudades y las recupera al reabrir', () async {
    final preferences = await mockPreferences();
    await PreferencesService(preferences).saveFavorites([quito]);

    final reopened = PreferencesService(preferences).loadFavorites();

    expect(reopened, [quito]);
    expect(reopened.single.country, 'Ecuador');
  });

  test('una lista vacía guardada no vuelve a mostrar Guayaquil', () async {
    final service = PreferencesService(await mockPreferences());
    await service.saveFavorites([]);

    expect(service.loadFavorites(), isEmpty);
  });

  test('si lo guardado está dañado devuelve una lista vacía', () async {
    final service = PreferencesService(
      await mockPreferences({'favorite_cities': 'no es json'}),
    );

    expect(service.loadFavorites(), isEmpty);
  });

  test('usa °C y km/h por defecto y recuerda los cambios', () async {
    final service = PreferencesService(await mockPreferences());
    expect(service.loadTemperatureUnit(), TemperatureUnit.celsius);
    expect(service.loadWindSpeedUnit(), WindSpeedUnit.kilometersPerHour);

    await service.saveTemperatureUnit(TemperatureUnit.fahrenheit);
    await service.saveWindSpeedUnit(WindSpeedUnit.metersPerSecond);

    expect(service.loadTemperatureUnit(), TemperatureUnit.fahrenheit);
    expect(service.loadWindSpeedUnit(), WindSpeedUnit.metersPerSecond);
  });
}
