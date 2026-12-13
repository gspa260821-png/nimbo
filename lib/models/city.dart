import '../utils/json_reader.dart';

/// Ciudad devuelta por la API de geocodificación de Open-Meteo.
class City {
  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.countryCode,
    this.region,
    this.timezone,
    this.population,
    this.elevation,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: asInt(json['id']),
      name: json['name'] as String,
      latitude: asDouble(json['latitude']),
      longitude: asDouble(json['longitude']),
      country: json['country'] as String?,
      countryCode: json['country_code'] as String?,
      region: json['admin1'] as String?,
      timezone: json['timezone'] as String?,
      population: asOptionalInt(json['population']),
      elevation: asOptionalDouble(json['elevation']),
    );
  }

  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String? country;
  final String? countryCode;
  final String? region;
  final String? timezone;
  final int? population;
  final double? elevation;

  /// Región y país en una línea, sin repetir el nombre de la ciudad.
  String get location => [region, country]
      .whereType<String>()
      .where((part) => part.isNotEmpty && part != name)
      .join(', ');

  /// Usa las mismas claves que la API para que [City.fromJson] lea lo guardado.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'country': country,
    'country_code': countryCode,
    'admin1': region,
    'timezone': timezone,
    'population': population,
    'elevation': elevation,
  };

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'City($id, $name)';
}
