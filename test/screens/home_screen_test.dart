import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nimbo/models/city.dart';
import 'package:nimbo/providers/favorites_provider.dart';
import 'package:nimbo/providers/settings_provider.dart';
import 'package:nimbo/screens/home_screen.dart';
import 'package:nimbo/services/preferences_service.dart';
import 'package:nimbo/services/weather_service.dart';
import 'package:provider/provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  testWidgets('muestra la carga y luego el clima de la ciudad inicial', (
    tester,
  ) async {
    await pumpNimbo(tester, FakeOpenMeteo());

    expect(find.text('Consultando el clima…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Guayaquil'), findsOneWidget);
    expect(find.text('Guayas, Ecuador'), findsOneWidget);
    expect(find.text('26°C'), findsOneWidget);
    expect(find.text('Llovizna ligera'), findsOneWidget);
    expect(find.text('Máx 32° · Mín 26°'), findsOneWidget);
  });

  testWidgets('sin conexión muestra el error y Reintentar recupera los datos', (
    tester,
  ) async {
    final api = FakeOpenMeteo()..offline = true;
    await pumpNimbo(tester, api);
    await tester.pumpAndSettle();

    expect(find.text('No pudimos cargar el clima'), findsOneWidget);
    expect(find.textContaining('No hay conexión'), findsOneWidget);

    api.offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('26°C'), findsOneWidget);
  });

  testWidgets('si falla una actualización conserva los datos y avisa', (
    tester,
  ) async {
    final api = FakeOpenMeteo();
    await pumpNimbo(tester, api);
    await tester.pumpAndSettle();

    api.offline = true;
    await tester.fling(find.text('Guayaquil'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('26°C'), findsOneWidget);
    expect(find.textContaining('No hay conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('sin ciudades guardadas invita a buscar una', (tester) async {
    await pumpNimbo(
      tester,
      FakeOpenMeteo(),
      preferences: {'favorite_cities': '[]'},
    );
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes ciudades'), findsOneWidget);

    await tester.tap(find.text('Buscar ciudad'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Buscar ciudad'), findsOneWidget);
  });

  testWidgets(
    'una respuesta lenta y vieja no borra la ciudad recién agregada',
    (tester) async {
      final pendientes = <Completer<http.Response>>[];
      final client = MockClient((request) {
        final completer = Completer<http.Response>();
        pendientes.add(completer);
        return completer.future;
      });
      http.Response responder(int locations) => jsonResponse(
        jsonEncode(
          locations == 1
              ? fixtureJson('current_una')
              : List.filled(locations, fixtureJson('current_una')),
        ),
      );
      final prefs = await mockPreferences();
      final favorites = FavoritesProvider(PreferencesService(prefs));
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<WeatherService>.value(
              value: WeatherService(client: client),
            ),
            ChangeNotifierProvider.value(value: favorites),
            ChangeNotifierProvider(
              create: (_) => SettingsProvider(PreferencesService(prefs)),
            ),
          ],
          child: const MaterialApp(home: HomeScreen()),
        ),
      );

      // La primera consulta (solo Guayaquil) sigue en curso cuando se agrega otra ciudad.
      const quito = City(
        id: 2,
        name: 'Quito',
        latitude: -0.2,
        longitude: -78.5,
      );
      await favorites.add(quito);
      await tester.pump();
      expect(pendientes, hasLength(2));

      pendientes[1].complete(responder(2));
      await tester.pump();
      pendientes[0].complete(responder(1));
      await tester.pumpAndSettle();

      // Quitar y deshacer vuelve a dibujar la lista sin pedir datos nuevos.
      await favorites.remove(quito);
      await favorites.insert(1, quito);
      await tester.pumpAndSettle();

      expect(find.text('26°C'), findsNWidgets(2));
      expect(pendientes, hasLength(2));
    },
  );

  testWidgets('deslizar quita la ciudad y Deshacer la devuelve', (
    tester,
  ) async {
    final api = FakeOpenMeteo();
    await pumpNimbo(tester, api);
    await tester.pumpAndSettle();

    await tester.drag(find.text('Guayaquil'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.text('Quitaste Guayaquil'), findsOneWidget);
    expect(find.text('Aún no tienes ciudades'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(find.text('Guayaquil'), findsOneWidget);
    expect(find.text('26°C'), findsOneWidget);
    // Al quitar y deshacer no hace falta volver a pedir el clima.
    expect(api.requestsTo('/v1/forecast'), hasLength(1));
  });

  testWidgets('el aviso de Deshacer se cierra solo', (tester) async {
    await pumpNimbo(tester, FakeOpenMeteo());
    await tester.pumpAndSettle();

    await tester.drag(find.text('Guayaquil'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Quitaste Guayaquil'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Quitaste Guayaquil'), findsNothing);
  });

  testWidgets('con TalkBack activo el aviso de Deshacer espera al usuario', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpNimbo(tester, FakeOpenMeteo());
    await tester.pumpAndSettle();

    await tester.drag(find.text('Guayaquil'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    expect(find.text('Quitaste Guayaquil'), findsOneWidget);
  });
}
