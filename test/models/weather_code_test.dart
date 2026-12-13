import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nimbo/models/weather_code.dart';
import 'package:nimbo/widgets/weather_style.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('describe los códigos WMO en español', () {
    expect(const WeatherCode(0).description, 'Despejado');
    expect(const WeatherCode(51).description, 'Llovizna ligera');
    expect(const WeatherCode(63).description, 'Lluvia moderada');
    expect(const WeatherCode(95).description, 'Tormenta eléctrica');
    expect(const WeatherCode(1234).description, 'Condición desconocida');
  });

  test('agrupa los códigos por categoría', () {
    expect(const WeatherCode(1).category, WeatherCategory.clear);
    expect(const WeatherCode(2).category, WeatherCategory.partlyCloudy);
    expect(const WeatherCode(45).category, WeatherCategory.fog);
    expect(const WeatherCode(81).category, WeatherCategory.rain);
    expect(const WeatherCode(86).category, WeatherCategory.snow);
    expect(const WeatherCode(99).category, WeatherCategory.thunderstorm);
    expect(const WeatherCode(-1).category, WeatherCategory.unknown);
  });

  test(
    'el texto blanco se lee bien sobre todos los fondos (contraste ≥ 4.5)',
    () {
      const codes = [0, 2, 3, 45, 51, 61, 71, 95, 999];
      for (final code in codes) {
        for (final isDay in [true, false]) {
          for (final color in WeatherCode(code).gradient(isDay: isDay)) {
            expect(
              _contrast(Colors.white, color),
              greaterThanOrEqualTo(4.5),
              reason: 'código $code, de día: $isDay',
            );
          }
        }
      }
    },
  );
}
