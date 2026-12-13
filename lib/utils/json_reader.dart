/// Conversiones de valores JSON de la API.
///
/// La API puede enviar `26` o `26.0` para el mismo campo; `num` cubre ambos casos.
double asDouble(Object? value) => (value as num).toDouble();

double? asOptionalDouble(Object? value) => (value as num?)?.toDouble();

int asInt(Object? value) => (value as num).toInt();

int? asOptionalInt(Object? value) => (value as num?)?.toInt();

/// Open-Meteo entrega las horas en la hora local de la ciudad y sin zona horaria
/// (`2026-12-12T20:45` o `2026-12-12`). Se leen como UTC para que el horario de
/// verano del teléfono no las mueva.
DateTime parseApiTime(String value) =>
    DateTime.parse(value.contains('T') ? '${value}Z' : '${value}T00:00Z');

DateTime? parseOptionalApiTime(Object? value) =>
    value is String ? parseApiTime(value) : null;

extension JsonMapReader on Map<String, dynamic> {
  Map<String, dynamic> readMap(String key) => this[key] as Map<String, dynamic>;

  List<dynamic> readList(String key) => this[key] as List<dynamic>;

  /// Lista del campo, o una lista de nulos del mismo [length] si la API la omite.
  List<dynamic> readOptionalList(String key, int length) =>
      this[key] as List<dynamic>? ?? List<dynamic>.filled(length, null);
}
