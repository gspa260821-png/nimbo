import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/models/city_weather.dart';
import 'package:nimbo/models/forecast.dart';
import 'package:nimbo/models/hourly_forecast.dart';
import 'package:nimbo/models/measurement_units.dart';
import 'package:nimbo/services/preferences_service.dart';

import '../helpers/test_helpers.dart';

void main() {
  const units = MeasurementUnits();
  final forecast = Forecast.fromJson(
    fixtureJson('forecast_guayaquil'),
    units: units,
  );

  test('lee el clima actual con la hora local de la ciudad', () {
    final current = forecast.current;

    expect(current.time, DateTime.utc(2026, 12, 12, 20, 45));
    expect(current.temperature, 26.4);
    expect(current.apparentTemperature, 33.1);
    expect(current.humidity, 96);
    expect(current.isDay, isFalse);
    expect(current.weatherCode.description, 'Llovizna ligera');
    expect(current.windDirection, 214);
    expect(current.pressure, 1009.1);
  });

  test('combina las series por hora y por día', () {
    expect(forecast.hourly, hasLength(168));
    expect(forecast.daily, hasLength(7));

    final today = forecast.today!;
    expect(today.date, DateTime.utc(2026, 12, 12));
    expect(today.maxTemperature, 31.9);
    expect(today.minTemperature, 25.5);
    expect(today.uvIndex, 8.6);
    expect(today.precipitationProbability, 100);
    expect(today.sunrise, DateTime.utc(2026, 12, 12, 6, 5));
    expect(today.sunset, DateTime.utc(2026, 12, 12, 18, 20));
  });

  test('nextHours empieza en la hora actual de la ciudad', () {
    final hours = forecast.nextHours();

    expect(hours, hasLength(24));
    expect(hours.first.time, DateTime.utc(2026, 12, 12, 20));
    expect(hours.last.time, DateTime.utc(2026, 12, 13, 19));
  });

  test('descarta horas sin temperatura y tolera series opcionales', () {
    final hours = HourlyForecast.listFromJson({
      'time': ['2026-12-12T00:00', '2026-12-12T01:00'],
      'temperature_2m': [null, 20.5],
      'weather_code': [0, 1],
    });

    expect(hours, hasLength(1));
    expect(hours.single.temperature, 20.5);
    expect(hours.single.precipitationProbability, isNull);
    expect(hours.single.isDay, isTrue);
  });

  test('CityWeather lee el resumen de una ciudad guardada', () {
    final weather = CityWeather.fromJson(
      PreferencesService.defaultCities.first,
      fixtureJson('current_una'),
      units: units,
    );

    expect(weather.city.name, 'Guayaquil');
    expect(weather.current.temperature, 26.4);
    expect(weather.today?.maxTemperature, 31.9);
    expect(weather.today?.minTemperature, 25.5);
  });
}
