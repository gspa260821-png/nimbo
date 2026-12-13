import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nimbo/models/city.dart';

import '../helpers/test_helpers.dart';

void main() {
  final results = fixtureJson('geocoding_guayaquil')['results'] as List;
  final guayaquilJson = results.first as Map<String, dynamic>;

  test('fromJson lee los campos de la API de geocodificación', () {
    final city = City.fromJson(guayaquilJson);

    expect(city.id, 3657509);
    expect(city.name, 'Guayaquil');
    expect(city.latitude, closeTo(-2.19616, 1e-6));
    expect(city.longitude, closeTo(-79.88621, 1e-6));
    expect(city.country, 'Ecuador');
    expect(city.countryCode, 'EC');
    expect(city.region, 'Guayas');
    expect(city.population, 2723665);
    expect(city.location, 'Guayas, Ecuador');
  });

  test('tolera campos opcionales ausentes', () {
    final city = City.fromJson(results[1] as Map<String, dynamic>);

    expect(city.name, 'Cerro Guayaquil');
    expect(city.population, isNull);
  });

  test('toJson y fromJson conservan todos los datos', () {
    final city = City.fromJson(guayaquilJson);
    final copy = City.fromJson(
      jsonDecode(jsonEncode(city.toJson())) as Map<String, dynamic>,
    );

    expect(copy, city);
    expect(copy.location, city.location);
    expect(copy.timezone, 'America/Guayaquil');
    expect(copy.elevation, 14);
  });

  test('location omite los datos que faltan', () {
    const onlyCountry = City(
      id: 1,
      name: 'Lima',
      latitude: 0,
      longitude: 0,
      country: 'Perú',
    );
    const noData = City(id: 2, name: 'X', latitude: 0, longitude: 0);

    expect(onlyCountry.location, 'Perú');
    expect(noData.location, isEmpty);
  });

  test('dos ciudades son iguales si tienen el mismo id', () {
    const a = City(id: 7, name: 'A', latitude: 1, longitude: 1);
    const b = City(id: 7, name: 'B', latitude: 2, longitude: 2);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });
}
