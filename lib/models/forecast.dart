import '../utils/json_reader.dart';
import 'current_weather.dart';
import 'daily_forecast.dart';
import 'hourly_forecast.dart';
import 'measurement_units.dart';

/// Pronóstico completo de una ciudad: actual, por horas y por días.
class Forecast {
  const Forecast({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.units,
  });

  factory Forecast.fromJson(
    Map<String, dynamic> json, {
    required MeasurementUnits units,
  }) {
    return Forecast(
      current: CurrentWeather.fromJson(json.readMap('current')),
      hourly: HourlyForecast.listFromJson(json.readMap('hourly')),
      daily: DailyForecast.listFromJson(json.readMap('daily')),
      units: units,
    );
  }

  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  /// Unidades con las que se pidieron los datos.
  final MeasurementUnits units;

  DailyForecast? get today => daily.firstOrNull;

  /// Las próximas [count] horas, empezando por la hora actual de la ciudad.
  List<HourlyForecast> nextHours([int count = 24]) {
    final now = current.time;
    final currentHour = DateTime.utc(now.year, now.month, now.day, now.hour);
    return hourly
        .where((hour) => !hour.time.isBefore(currentHour))
        .take(count)
        .toList();
  }
}
