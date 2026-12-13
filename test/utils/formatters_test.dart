import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/models/measurement_units.dart';
import 'package:nimbo/utils/formatters.dart';
import 'package:nimbo/utils/json_reader.dart';

void main() {
  test('temperaturas redondeadas', () {
    expect(formatTemperature(26.4), '26°');
    expect(formatTemperature(-0.6), '-1°');
    expect(formatTemperatureWithUnit(79.5, TemperatureUnit.fahrenheit), '80°F');
  });

  test('horas con dos dígitos', () {
    expect(formatHour(DateTime.utc(2026, 12, 12, 6, 5)), '06:05');
    expect(formatHour(DateTime.utc(2026, 12, 12, 18, 20)), '18:20');
  });

  test('nombres de día relativos a hoy', () {
    final today = DateTime.utc(2026, 12, 12, 20, 45);

    expect(formatDayName(DateTime.utc(2026, 12, 12), today: today), 'Hoy');
    expect(formatDayName(DateTime.utc(2026, 12, 13), today: today), 'Mañana');
    expect(formatDayName(DateTime.utc(2026, 12, 14), today: today), 'Lunes');
    expect(
      formatDayName(DateTime.utc(2026, 12, 16), today: today),
      'Miércoles',
    );
  });

  test('dirección del viento en puntos cardinales', () {
    expect(formatWindDirection(0), 'N');
    expect(formatWindDirection(214), 'SO');
    expect(formatWindDirection(359), 'N');
    expect(formatWindDirection(90), 'E');
  });

  test('números, población e índice UV', () {
    expect(formatDecimal(26.47), '26,5');
    expect(formatDecimal(2.6), '2,6');
    expect(formatPopulation(2723665), '2,7 M hab.');
    expect(formatPopulation(335007), '335 mil hab.');
    expect(formatPopulation(331), '331 hab.');
    expect(uvIndexLevel(2), 'Bajo');
    expect(uvIndexLevel(8.6), 'Muy alto');
    expect(uvIndexLevel(11), 'Extremo');
  });

  test('las horas de la API se leen sin zona horaria del teléfono', () {
    expect(
      parseApiTime('2026-12-12T20:45'),
      DateTime.utc(2026, 12, 12, 20, 45),
    );
    expect(parseApiTime('2026-12-12'), DateTime.utc(2026, 12, 12));
  });
}
