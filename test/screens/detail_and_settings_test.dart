import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_helpers.dart';

void main() {
  testWidgets('el detalle muestra el pronóstico completo', (tester) async {
    await pumpNimbo(tester, FakeOpenMeteo());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guayaquil'));
    await tester.pumpAndSettle();

    expect(find.text('Ahora · 20:45 hora local'), findsOneWidget);
    expect(find.text('26°C'), findsOneWidget);
    expect(find.text('Sensación térmica 33°'), findsOneWidget);
    expect(find.text('Ahora'), findsOneWidget);

    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Mañana'), 200, scrollable: page);
    expect(find.text('Hoy'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Amanecer y atardecer'),
      200,
      scrollable: page,
    );
    expect(find.text('96 %'), findsOneWidget);
    expect(find.text('8,6 · Muy alto'), findsOneWidget);
    expect(find.text('06:05 – 18:20'), findsOneWidget);
  });

  testWidgets('el detalle sin conexión permite reintentar', (tester) async {
    final api = FakeOpenMeteo();
    await pumpNimbo(tester, api);
    await tester.pumpAndSettle();

    api.offline = true;
    await tester.tap(find.text('Guayaquil'));
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar el clima'), findsOneWidget);
    expect(find.textContaining('No hay conexión'), findsOneWidget);

    api.offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Próximas 24 horas'), findsOneWidget);
    expect(find.text('Sensación térmica 33°'), findsOneWidget);
  });

  testWidgets('guardar desde el detalle actualiza Mis ciudades (Provider)', (
    tester,
  ) async {
    final preferences = await pumpNimbo(tester, FakeOpenMeteo());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar ciudad'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ciudad'),
      'Guayaquil',
    );
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerro Guayaquil'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Guardar en mis ciudades'));
    await tester.pump();
    expect(
      find.text('Cerro Guayaquil se guardó en tus ciudades'),
      findsOneWidget,
    );
    expect(find.byTooltip('Quitar de mis ciudades'), findsOneWidget);

    await goBack(tester);
    await goBack(tester);

    expect(find.text('Cerro Guayaquil'), findsOneWidget);
    expect(
      preferences.getString('favorite_cities'),
      contains('Cerro Guayaquil'),
    );
  });

  testWidgets('cambiar a °F se guarda y vuelve a consultar con esa unidad', (
    tester,
  ) async {
    final api = FakeOpenMeteo();
    final preferences = await pumpNimbo(tester, api);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();

    expect(preferences.getString('temperature_unit'), 'fahrenheit');

    await goBack(tester);

    final lastRequest = api.requestsTo('/v1/forecast').last;
    expect(lastRequest.queryParameters['temperature_unit'], 'fahrenheit');
    expect(find.text('26°F'), findsOneWidget);
  });

  testWidgets('borrar las ciudades pide confirmación', (tester) async {
    await pumpNimbo(tester, FakeOpenMeteo());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Borrar ciudades guardadas'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar tus ciudades?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('1 ciudad guardada'), findsOneWidget);

    await tester.tap(find.text('Borrar ciudades guardadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
    await tester.pumpAndSettle();

    expect(find.text('0 ciudades guardadas'), findsOneWidget);
    await goBack(tester);
    expect(find.text('Aún no tienes ciudades'), findsOneWidget);
  });
}
