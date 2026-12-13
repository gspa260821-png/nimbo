import '../models/measurement_units.dart';

const _weekdays = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const _windDirections = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];

/// `26.4` → `26°`
String formatTemperature(double value) => '${value.round()}°';

/// `26.4` → `26°C`
String formatTemperatureWithUnit(double value, TemperatureUnit unit) =>
    '${value.round()}${unit.symbol}';

/// `08:05`
String formatHour(DateTime time) =>
    '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

/// "Hoy", "Mañana" o el nombre del día de la semana.
String formatDayName(DateTime date, {required DateTime today}) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final reference = DateTime.utc(today.year, today.month, today.day);
  return switch (day.difference(reference).inDays) {
    0 => 'Hoy',
    1 => 'Mañana',
    _ => _weekdays[date.weekday - 1],
  };
}

/// Grados → punto cardinal (`214` → `SO`).
String formatWindDirection(int degrees) =>
    _windDirections[((degrees % 360) / 45).round() % _windDirections.length];

/// Número con coma decimal: `26.45` → `26,5`.
String formatDecimal(double value, {int decimals = 1}) =>
    value.toStringAsFixed(decimals).replaceAll('.', ',');

/// `2723665` → `2,7 M hab.`, `335007` → `335 mil hab.`
String formatPopulation(int population) {
  if (population >= 1000000) {
    return '${formatDecimal(population / 1000000)} M hab.';
  }
  if (population >= 1000) return '${(population / 1000).round()} mil hab.';
  return '$population hab.';
}

/// Nivel del índice UV según la escala de la OMS.
String uvIndexLevel(double uvIndex) {
  if (uvIndex < 3) return 'Bajo';
  if (uvIndex < 6) return 'Moderado';
  if (uvIndex < 8) return 'Alto';
  if (uvIndex < 11) return 'Muy alto';
  return 'Extremo';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
