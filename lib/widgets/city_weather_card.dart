import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../models/city_weather.dart';
import '../utils/formatters.dart';
import 'weather_style.dart';

/// Tarjeta de una ciudad guardada con su clima actual.
///
/// [weather] es nulo mientras llegan sus datos ([isLoading]) o si fallaron.
class CityWeatherCard extends StatelessWidget {
  const CityWeatherCard({
    super.key,
    required this.city,
    required this.weather,
    required this.isLoading,
    required this.onTap,
  });

  static const _placeholderColors = [Color(0xFF37474F), Color(0xFF546E7A)];

  final City city;
  final CityWeather? weather;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = weather?.current;
    final colors =
        current?.weatherCode.gradient(isDay: current.isDay) ??
        _placeholderColors;
    final textTheme = Theme.of(context).textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(child: _buildCityInfo(textTheme)),
                const SizedBox(width: 12),
                _buildTemperature(textTheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCityInfo(TextTheme textTheme) {
    final current = weather?.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          city.name,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (city.location.isNotEmpty)
          Text(city.location, style: textTheme.bodyMedium),
        const SizedBox(height: 12),
        if (current != null)
          Row(
            children: [
              Icon(
                current.weatherCode.icon(isDay: current.isDay),
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  current.weatherCode.description,
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildTemperature(TextTheme textTheme) {
    final weather = this.weather;
    if (weather == null) {
      return isLoading
          ? const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            )
          : Text('—', style: textTheme.headlineMedium);
    }

    final today = weather.today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formatTemperatureWithUnit(
            weather.current.temperature,
            weather.units.temperature,
          ),
          style: textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        if (today != null)
          Text(
            'Máx ${formatTemperature(today.maxTemperature)} · '
            'Mín ${formatTemperature(today.minTemperature)}',
            style: textTheme.bodySmall,
          ),
      ],
    );
  }
}
