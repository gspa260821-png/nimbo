import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/city.dart';
import '../models/city_weather.dart';
import '../models/forecast.dart';
import '../models/measurement_units.dart';
import 'weather_exception.dart';

/// Consulta las APIs de Open-Meteo: búsqueda de ciudades y pronóstico.
class WeatherService {
  WeatherService({http.Client? client, this.timeout = ApiConfig.timeout})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// Tiempo máximo de espera por respuesta.
  final Duration timeout;

  /// Busca ciudades por nombre, opcionalmente dentro de un país
  /// ([countryCode] de 2 letras, por ejemplo `EC`).
  Future<List<City>> searchCities(String name, {String? countryCode}) {
    final uri = Uri.https(ApiConfig.geocodingHost, '/v1/search', {
      'name': name,
      'count': '${ApiConfig.searchResultsLimit}',
      'language': 'es',
      'format': 'json',
      'countryCode': ?countryCode,
    });

    return _getJson(uri, (json) {
      // Sin coincidencias la API omite el campo "results".
      final results = (json! as Map<String, dynamic>)['results'] as List?;
      return [
        for (final item in results ?? const [])
          City.fromJson(item as Map<String, dynamic>),
      ];
    });
  }

  /// Pronóstico de una ciudad: clima actual, próximas horas y próximos días.
  Future<Forecast> fetchForecast(City city, MeasurementUnits units) {
    final uri = _forecastUri(
      latitudes: '${city.latitude}',
      longitudes: '${city.longitude}',
      units: units,
      extra: {
        'hourly': ApiConfig.hourlyFields,
        'daily': ApiConfig.dailyFields,
        'forecast_days': '${ApiConfig.forecastDays}',
      },
    );

    return _getJson(
      uri,
      (json) => Forecast.fromJson(json! as Map<String, dynamic>, units: units),
    );
  }

  /// Clima actual de varias ciudades con una sola petición.
  Future<List<CityWeather>> fetchCurrentWeather(
    List<City> cities,
    MeasurementUnits units,
  ) async {
    if (cities.isEmpty) return const [];

    final uri = _forecastUri(
      latitudes: cities.map((city) => city.latitude).join(','),
      longitudes: cities.map((city) => city.longitude).join(','),
      units: units,
      extra: {'daily': ApiConfig.summaryDailyFields, 'forecast_days': '1'},
    );

    return _getJson(uri, (json) {
      // Con una sola ciudad la API responde un objeto; con varias, una lista.
      final locations = json is List ? json : [json];
      if (locations.length != cities.length) {
        throw const FormatException('Cantidad de ubicaciones inesperada');
      }
      return [
        for (var i = 0; i < cities.length; i++)
          CityWeather.fromJson(
            cities[i],
            locations[i] as Map<String, dynamic>,
            units: units,
          ),
      ];
    });
  }

  Uri _forecastUri({
    required String latitudes,
    required String longitudes,
    required MeasurementUnits units,
    required Map<String, String> extra,
  }) {
    return Uri.https(ApiConfig.forecastHost, '/v1/forecast', {
      'latitude': latitudes,
      'longitude': longitudes,
      'current': ApiConfig.currentFields,
      'timezone': 'auto',
      'temperature_unit': units.temperature.apiValue,
      'wind_speed_unit': units.windSpeed.apiValue,
      ...extra,
    });
  }

  /// Hace la petición GET y convierte la respuesta con [parse].
  /// Cualquier falla se traduce a una [WeatherException].
  Future<T> _getJson<T>(Uri uri, T Function(Object? json) parse) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const WeatherException(WeatherErrorType.timeout);
    } on http.ClientException {
      throw const WeatherException(WeatherErrorType.noConnection);
    }

    if (response.statusCode != 200) {
      throw WeatherException(
        WeatherErrorType.server,
        statusCode: response.statusCode,
      );
    }

    try {
      return parse(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException {
      throw const WeatherException(WeatherErrorType.invalidData);
    } on TypeError {
      throw const WeatherException(WeatherErrorType.invalidData);
    }
  }
}
