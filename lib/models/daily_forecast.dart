import '../utils/json_reader.dart';
import 'weather_code.dart';

/// Pronóstico de un día.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    this.precipitationProbability,
    this.precipitationSum,
    this.uvIndex,
    this.sunrise,
    this.sunset,
  });

  /// La API entrega cada variable como una lista; se combinan por posición.
  /// Los días sin máxima o mínima se descartan.
  static List<DailyForecast> listFromJson(Map<String, dynamic> json) {
    final dates = json.readList('time');
    final codes = json.readList('weather_code');
    final maxima = json.readList('temperature_2m_max');
    final minima = json.readList('temperature_2m_min');
    final count = dates.length;
    final rainChances = json.readOptionalList(
      'precipitation_probability_max',
      count,
    );
    final rainSums = json.readOptionalList('precipitation_sum', count);
    final uvIndexes = json.readOptionalList('uv_index_max', count);
    final sunrises = json.readOptionalList('sunrise', count);
    final sunsets = json.readOptionalList('sunset', count);

    return [
      for (var i = 0; i < count; i++)
        if (maxima[i] != null && minima[i] != null)
          DailyForecast(
            date: parseApiTime(dates[i] as String),
            weatherCode: WeatherCode(asInt(codes[i])),
            maxTemperature: asDouble(maxima[i]),
            minTemperature: asDouble(minima[i]),
            precipitationProbability: asOptionalInt(rainChances[i]),
            precipitationSum: asOptionalDouble(rainSums[i]),
            uvIndex: asOptionalDouble(uvIndexes[i]),
            sunrise: parseOptionalApiTime(sunrises[i]),
            sunset: parseOptionalApiTime(sunsets[i]),
          ),
    ];
  }

  final DateTime date;
  final WeatherCode weatherCode;
  final double maxTemperature;
  final double minTemperature;

  /// Probabilidad máxima de lluvia del día, en porcentaje.
  final int? precipitationProbability;

  /// Lluvia acumulada del día, en milímetros.
  final double? precipitationSum;
  final double? uvIndex;
  final DateTime? sunrise;
  final DateTime? sunset;
}
