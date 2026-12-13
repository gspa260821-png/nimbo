import '../utils/json_reader.dart';
import 'weather_code.dart';

/// Condiciones actuales de una ciudad.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.isDay,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: parseApiTime(json['time'] as String),
      temperature: asDouble(json['temperature_2m']),
      apparentTemperature: asDouble(json['apparent_temperature']),
      humidity: asInt(json['relative_humidity_2m']),
      isDay: json['is_day'] == 1,
      precipitation: asDouble(json['precipitation']),
      weatherCode: WeatherCode(asInt(json['weather_code'])),
      windSpeed: asDouble(json['wind_speed_10m']),
      windDirection: asInt(json['wind_direction_10m']),
      pressure: asDouble(json['pressure_msl']),
    );
  }

  /// Hora local de la ciudad.
  final DateTime time;
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final bool isDay;
  final double precipitation;
  final WeatherCode weatherCode;
  final double windSpeed;
  final int windDirection;

  /// Presión a nivel del mar en hPa (la que muestran los servicios del clima).
  final double pressure;
}
