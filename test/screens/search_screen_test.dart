import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_helpers.dart';

final _cityField = find.widgetWithText(TextFormField, 'Ciudad');
final _countryField = find.widgetWithText(TextFormField, 'País (opcional)');

Future<FakeOpenMeteo> _openSearch(WidgetTester tester) async {
  final api = FakeOpenMeteo();
  await pumpNimbo(tester, api);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Agregar ciudad'));
  await tester.pumpAndSettle();
  return api;
}

Future<void> _search(WidgetTester tester, String city) async {
  await tester.enterText(_cityField, city);
  await tester.tap(find.text('Buscar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('valida el formulario antes de consultar la API', (tester) async {
    final api = await _openSearch(tester);

    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(find.text('Escribe el nombre de una ciudad.'), findsOneWidget);

    await tester.enterText(_cityField, 'Q');
    await tester.pump();
    expect(find.text('Escribe al menos 2 letras.'), findsOneWidget);

    await tester.enterText(_cityField, 'Qu1to');
    await tester.pump();
    expect(
      find.text('Usa solo letras, espacios, puntos, apóstrofos o guiones.'),
      findsOneWidget,
    );

    await tester.enterText(_cityField, 'Quito');
    await tester.enterText(_countryField, 'E');
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(find.textContaining('el código de 2 letras'), findsOneWidget);

    expect(api.requestsTo('/v1/search'), isEmpty);
  });

  testWidgets('el país solo admite letras y máximo 2', (tester) async {
    await _openSearch(tester);

    await tester.enterText(_countryField, 'e1cu');

    final field = tester.widget<EditableText>(
      find.descendant(of: _countryField, matching: find.byType(EditableText)),
    );
    expect(field.controller.text, 'EC');
  });

  testWidgets('muestra resultados y abre el detalle de la ciudad elegida', (
    tester,
  ) async {
    await _openSearch(tester);

    await _search(tester, 'Guayaquil');

    expect(find.text('Cerro Guayaquil'), findsOneWidget);
    expect(find.text('Guayas, Ecuador · 2,7 M hab.'), findsOneWidget);

    await tester.tap(find.text('Cerro Guayaquil'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Cerro Guayaquil'), findsOneWidget);
    expect(find.text('Próximas 24 horas'), findsOneWidget);
    expect(find.text('Sensación térmica 33°'), findsOneWidget);
  });

  testWidgets('avisa cuando no hay resultados', (tester) async {
    await _openSearch(tester);

    await _search(tester, 'Zzxqwvbn');

    expect(find.text('Sin resultados'), findsOneWidget);
    expect(find.textContaining('«Zzxqwvbn»'), findsOneWidget);
  });

  testWidgets('las sugerencias buscan con un toque', (tester) async {
    final api = await _openSearch(tester);

    await tester.tap(find.widgetWithText(ActionChip, 'Guayaquil'));
    await tester.pumpAndSettle();

    expect(find.text('Cerro Guayaquil'), findsOneWidget);
    expect(
      api.requestsTo('/v1/search').single.queryParameters['name'],
      'Guayaquil',
    );
  });

  testWidgets('si la búsqueda falla se puede reintentar', (tester) async {
    final api = await _openSearch(tester);
    api.offline = true;

    await _search(tester, 'Guayaquil');
    expect(find.text('No pudimos buscar'), findsOneWidget);

    api.offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Cerro Guayaquil'), findsOneWidget);
  });
}
