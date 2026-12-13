/// Familias de condiciones que comparten ícono y colores en la interfaz.
enum WeatherCategory {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
  unknown,
}

/// Código meteorológico WMO tal como lo entrega Open-Meteo.
class WeatherCode {
  const WeatherCode(this.value);

  final int value;

  static const _descriptions = {
    0: 'Despejado',
    1: 'Mayormente despejado',
    2: 'Parcialmente nublado',
    3: 'Nublado',
    45: 'Niebla',
    48: 'Niebla con escarcha',
    51: 'Llovizna ligera',
    53: 'Llovizna moderada',
    55: 'Llovizna intensa',
    56: 'Llovizna helada ligera',
    57: 'Llovizna helada intensa',
    61: 'Lluvia ligera',
    63: 'Lluvia moderada',
    65: 'Lluvia intensa',
    66: 'Lluvia helada ligera',
    67: 'Lluvia helada intensa',
    71: 'Nevada ligera',
    73: 'Nevada moderada',
    75: 'Nevada intensa',
    77: 'Granos de nieve',
    80: 'Chubascos ligeros',
    81: 'Chubascos moderados',
    82: 'Chubascos violentos',
    85: 'Chubascos de nieve ligeros',
    86: 'Chubascos de nieve intensos',
    95: 'Tormenta eléctrica',
    96: 'Tormenta con granizo ligero',
    99: 'Tormenta con granizo intenso',
  };

  String get description => _descriptions[value] ?? 'Condición desconocida';

  WeatherCategory get category => switch (value) {
    0 || 1 => WeatherCategory.clear,
    2 => WeatherCategory.partlyCloudy,
    3 => WeatherCategory.cloudy,
    45 || 48 => WeatherCategory.fog,
    51 || 53 || 55 || 56 || 57 => WeatherCategory.drizzle,
    61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => WeatherCategory.rain,
    71 || 73 || 75 || 77 || 85 || 86 => WeatherCategory.snow,
    95 || 96 || 99 => WeatherCategory.thunderstorm,
    _ => WeatherCategory.unknown,
  };

  @override
  bool operator ==(Object other) =>
      other is WeatherCode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'WeatherCode($value)';
}
