import 'package:material_ui/material_ui.dart';

import '../models/weather_code.dart';

/// Ícono y colores con los que se dibuja cada condición del clima.
extension WeatherStyle on WeatherCode {
  IconData icon({bool isDay = true}) => switch (category) {
    WeatherCategory.clear =>
      isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    WeatherCategory.partlyCloudy =>
      isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded,
    WeatherCategory.cloudy => Icons.cloud_rounded,
    WeatherCategory.fog => Icons.foggy,
    WeatherCategory.drizzle => Icons.grain_rounded,
    WeatherCategory.rain => Icons.water_drop_rounded,
    WeatherCategory.snow => Icons.ac_unit_rounded,
    WeatherCategory.thunderstorm => Icons.thunderstorm_rounded,
    WeatherCategory.unknown => Icons.help_outline_rounded,
  };

  /// Degradado de fondo. Son tonos oscuros para que el texto blanco
  /// tenga buen contraste.
  List<Color> gradient({bool isDay = true}) {
    if (!isDay) return const [Color(0xFF0B1026), Color(0xFF2B3A67)];
    return switch (category) {
      WeatherCategory.clear => const [Color(0xFF0D47A1), Color(0xFF1976D2)],
      WeatherCategory.partlyCloudy => const [
        Color(0xFF1E3C72),
        Color(0xFF2A5298),
      ],
      WeatherCategory.cloudy ||
      WeatherCategory.fog ||
      WeatherCategory.unknown => const [Color(0xFF37474F), Color(0xFF546E7A)],
      WeatherCategory.drizzle ||
      WeatherCategory.rain => const [Color(0xFF1C3D52), Color(0xFF2E5E78)],
      WeatherCategory.snow => const [Color(0xFF2C3E50), Color(0xFF4B6584)],
      WeatherCategory.thunderstorm => const [
        Color(0xFF23074D),
        Color(0xFF4A148C),
      ],
    };
  }
}
