import '../utils/json_reader.dart';
import 'city.dart';
import 'current_weather.dart';
import 'daily_forecast.dart';
import 'measurement_units.dart';

/// Resumen del clima de una ciudad guardada, para la pantalla de inicio.
class CityWeather {
  const CityWeather({
    required this.city,
    required this.current,
    required this.units,
    this.today,
  });

  factory CityWeather.fromJson(
    City city,
    Map<String, dynamic> json, {
    required MeasurementUnits units,
  }) {
    return CityWeather(
      city: city,
      current: CurrentWeather.fromJson(json.readMap('current')),
      today: DailyForecast.listFromJson(json.readMap('daily')).firstOrNull,
      units: units,
    );
  }

  final City city;
  final CurrentWeather current;
  final DailyForecast? today;
  final MeasurementUnits units;
}
