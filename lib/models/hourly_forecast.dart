import '../utils/json_reader.dart';
import 'weather_code.dart';

/// Pronóstico de una hora.
class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.isDay,
    this.precipitationProbability,
  });

  /// La API entrega cada variable como una lista; se combinan por posición.
  /// Las horas sin temperatura se descartan.
  static List<HourlyForecast> listFromJson(Map<String, dynamic> json) {
    final times = json.readList('time');
    final temperatures = json.readList('temperature_2m');
    final codes = json.readList('weather_code');
    final dayFlags = json.readOptionalList('is_day', times.length);
    final rainChances = json.readOptionalList(
      'precipitation_probability',
      times.length,
    );

    return [
      for (var i = 0; i < times.length; i++)
        if (temperatures[i] != null)
          HourlyForecast(
            time: parseApiTime(times[i] as String),
            temperature: asDouble(temperatures[i]),
            weatherCode: WeatherCode(asInt(codes[i])),
            isDay: dayFlags[i] != 0,
            precipitationProbability: asOptionalInt(rainChances[i]),
          ),
    ];
  }

  final DateTime time;
  final double temperature;
  final WeatherCode weatherCode;
  final bool isDay;

  /// Probabilidad de lluvia en porcentaje.
  final int? precipitationProbability;
}
