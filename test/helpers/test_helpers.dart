import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nimbo/app.dart';
import 'package:nimbo/config/api_config.dart';
import 'package:nimbo/services/preferences_service.dart';
import 'package:nimbo/services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Respuesta real de Open-Meteo guardada en `test/fixtures`.
String fixture(String name) =>
    File('test/fixtures/$name.json').readAsStringSync();

Map<String, dynamic> fixtureJson(String name) =>
    jsonDecode(fixture(name)) as Map<String, dynamic>;

http.Response jsonResponse(String body, {int statusCode = 200}) =>
    http.Response.bytes(
      utf8.encode(body),
      statusCode,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// API simulada que responde con los fixtures y registra las peticiones.
class FakeOpenMeteo {
  bool offline = false;
  final requests = <Uri>[];

  late final http.Client client = MockClient((request) async {
    final url = request.url;
    requests.add(url);
    if (offline) throw http.ClientException('Sin conexión', url);

    if (url.host == ApiConfig.geocodingHost) {
      final name = url.queryParameters['name']!.toLowerCase();
      return jsonResponse(
        fixture(
          name.startsWith('guaya') ? 'geocoding_guayaquil' : 'geocoding_vacio',
        ),
      );
    }
    if (url.queryParameters.containsKey('hourly')) {
      return jsonResponse(fixture('forecast_guayaquil'));
    }
    final locations = url.queryParameters['latitude']!.split(',').length;
    final single = fixtureJson('current_una');
    return jsonResponse(
      jsonEncode(locations == 1 ? single : List.filled(locations, single)),
    );
  });

  List<Uri> requestsTo(String path) =>
      requests.where((uri) => uri.path == path).toList();
}

Future<SharedPreferences> mockPreferences([
  Map<String, Object> values = const {},
]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Toca la flecha de regreso de la barra superior.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// Monta la app completa con la API simulada y preferencias en memoria.
Future<SharedPreferences> pumpNimbo(
  WidgetTester tester,
  FakeOpenMeteo api, {
  Map<String, Object> preferences = const {},
}) async {
  final prefs = await mockPreferences(preferences);
  await tester.pumpWidget(
    NimboApp(
      preferences: PreferencesService(prefs),
      weatherService: WeatherService(client: api.client),
    ),
  );
  return prefs;
}
