import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/utils/validators.dart';

void main() {
  group('validateCityName', () {
    test('acepta nombres reales de ciudades', () {
      for (final name in [
        'Quito',
        'São Paulo',
        "St. John's",
        'Saint-Malo',
        'Bogotá',
      ]) {
        expect(validateCityName(name), isNull, reason: name);
      }
    });

    test('regla 1: es obligatorio', () {
      expect(validateCityName(''), 'Escribe el nombre de una ciudad.');
      expect(validateCityName('   '), 'Escribe el nombre de una ciudad.');
      expect(validateCityName(null), 'Escribe el nombre de una ciudad.');
    });

    test('regla 2: entre 2 y 60 caracteres', () {
      expect(validateCityName('Q'), 'Escribe al menos 2 letras.');
      expect(validateCityName('a' * 61), 'Usa como máximo 60 caracteres.');
    });

    test('regla 3: solo letras y signos de nombres de lugares', () {
      const message =
          'Usa solo letras, espacios, puntos, apóstrofos o guiones.';
      expect(validateCityName('Qu1to'), message);
      expect(validateCityName('Quito!'), message);
      expect(validateCityName('-Quito'), message);
    });
  });

  group('validateCountryCode', () {
    test('es opcional', () {
      expect(validateCountryCode(''), isNull);
      expect(validateCountryCode(null), isNull);
    });

    test('acepta códigos de 2 letras', () {
      expect(validateCountryCode('EC'), isNull);
      expect(validateCountryCode('co'), isNull);
    });

    test('rechaza otros valores', () {
      for (final code in ['E', 'ECU', '1A']) {
        expect(validateCountryCode(code), isNotNull, reason: code);
      }
    });
  });
}
