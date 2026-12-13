import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nimbo/models/city.dart';
import 'package:nimbo/models/measurement_units.dart';
import 'package:nimbo/services/preferences_service.dart';
import 'package:nimbo/services/weather_exception.dart';
import 'package:nimbo/services/weather_service.dart';

import '../helpers/test_helpers.dart';

void main() {
  final guayaquil = PreferencesService.defaultCities.first;
  late FakeOpenMeteo api;
  late WeatherService service;

  setUp(() {
    api = FakeOpenMeteo();
    service = WeatherService(client: api.client);
  });

  group('searchCities', () {
    test('envía el nombre, el idioma español y el país', () async {
      final cities = await service.searchCities('Guayaquil', countryCode: 'EC');

      final uri = api.requests.single;
      expect(uri.host, 'geocoding-api.open-meteo.com');
      expect(uri.queryParameters['name'], 'Guayaquil');
      expect(uri.queryParameters['language'], 'es');
      expect(uri.queryParameters['countryCode'], 'EC');
      expect(cities, hasLength(5));
      expect(cities.first.name, 'Guayaquil');
    });

    test('sin país no envía el filtro', () async {
      await service.searchCities('Guayaquil');

      expect(
        api.requests.single.queryParameters,
        isNot(contains('countryCode')),
      );
    });

    test('devuelve una lista vacía si no hay coincidencias', () async {
      expect(await service.searchCities('Zzxqwvbn'), isEmpty);
    });
  });

  test('fetchForecast pide las unidades elegidas', () async {
    const units = MeasurementUnits(
      temperature: TemperatureUnit.fahrenheit,
      windSpeed: WindSpeedUnit.knots,
    );

    final forecast = await service.fetchForecast(guayaquil, units);

    final params = api.requests.single.queryParameters;
    expect(params['temperature_unit'], 'fahrenheit');
    expect(params['wind_speed_unit'], 'kn');
    expect(params['timezone'], 'auto');
    expect(params['forecast_days'], '7');
    expect(forecast.units, units);
    expect(forecast.daily, hasLength(7));
  });

  group('fetchCurrentWeather', () {
    test('no consulta la API si no hay ciudades', () async {
      expect(
        await service.fetchCurrentWeather([], const MeasurementUnits()),
        isEmpty,
      );
      expect(api.requests, isEmpty);
    });

    test('con una ciudad acepta la respuesta como objeto', () async {
      final result = await service.fetchCurrentWeather([
        guayaquil,
      ], const MeasurementUnits());

      expect(result.single.city, guayaquil);
      expect(result.single.current.temperature, 26.4);
    });

    test(
      'con varias ciudades hace una sola petición y respeta el orden',
      () async {
        final service = WeatherService(
          client: MockClient(
            (_) async => jsonResponse(fixture('current_varias')),
          ),
        );
        const quito = City(
          id: 3652462,
          name: 'Quito',
          latitude: -0.22985,
          longitude: -78.52495,
        );

        final result = await service.fetchCurrentWeather([
          guayaquil,
          quito,
        ], const MeasurementUnits());

        expect(result.map((item) => item.city.name), ['Guayaquil', 'Quito']);
        expect(result.map((item) => item.current.temperature), [26.4, 12.1]);
      },
    );
  });

  group('errores', () {
    Future<WeatherException> errorOf(
      http.Client client, {
      Duration timeout = const Duration(seconds: 5),
    }) async {
      try {
        await WeatherService(
          client: client,
          timeout: timeout,
        ).searchCities('Quito');
      } on WeatherException catch (error) {
        return error;
      }
      fail('Se esperaba una WeatherException');
    }

    test('sin conexión', () async {
      final error = await errorOf(
        MockClient((request) async => throw http.ClientException('sin red')),
      );

      expect(error.type, WeatherErrorType.noConnection);
      expect(error.message, contains('No hay conexión'));
    });

    test('el servidor responde con error', () async {
      final error = await errorOf(
        MockClient(
          (_) async => jsonResponse(fixture('forecast_error'), statusCode: 400),
        ),
      );

      expect(error.type, WeatherErrorType.server);
      expect(error.statusCode, 400);
    });

    test('la respuesta no es JSON', () async {
      final error = await errorOf(
        MockClient((_) async => http.Response('<html>', 200)),
      );

      expect(error.type, WeatherErrorType.invalidData);
    });

    test('el JSON no tiene la forma esperada', () async {
      final error = await errorOf(
        MockClient((_) async => jsonResponse('{"results": 3}')),
      );

      expect(error.type, WeatherErrorType.invalidData);
    });

    test('se agota el tiempo de espera', () async {
      final error = await errorOf(
        MockClient(
          (_) => Future.delayed(
            const Duration(seconds: 1),
            () => jsonResponse('{}'),
          ),
        ),
        timeout: const Duration(milliseconds: 20),
      );

      expect(error.type, WeatherErrorType.timeout);
    });
  });
}
