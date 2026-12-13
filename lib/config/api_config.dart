/// Parámetros de las APIs públicas de Open-Meteo (no requieren clave).
abstract final class ApiConfig {
  static const geocodingHost = 'geocoding-api.open-meteo.com';
  static const forecastHost = 'api.open-meteo.com';
  static const timeout = Duration(seconds: 12);
  static const searchResultsLimit = 10;
  static const forecastDays = 7;

  static const currentFields =
      'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
      'precipitation,weather_code,wind_speed_10m,wind_direction_10m,'
      'pressure_msl';
  static const hourlyFields =
      'temperature_2m,precipitation_probability,weather_code,is_day';
  static const dailyFields =
      'weather_code,temperature_2m_max,temperature_2m_min,'
      'precipitation_probability_max,precipitation_sum,uv_index_max,'
      'sunrise,sunset';
  static const summaryDailyFields =
      'weather_code,temperature_2m_max,temperature_2m_min';
}
