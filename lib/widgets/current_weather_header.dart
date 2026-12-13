import 'package:material_ui/material_ui.dart';

import '../models/forecast.dart';
import '../utils/formatters.dart';
import 'weather_style.dart';

/// Encabezado del detalle con la temperatura y la condición actuales.
class CurrentWeatherHeader extends StatelessWidget {
  const CurrentWeatherHeader({super.key, required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final current = forecast.current;
    final today = forecast.today;
    final textTheme = Theme.of(context).textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: current.weatherCode.gradient(isDay: current.isDay),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ahora · ${formatHour(current.time)} hora local',
            style: textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatTemperatureWithUnit(
                    current.temperature,
                    forecast.units.temperature,
                  ),
                  style: textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Icon(
                current.weatherCode.icon(isDay: current.isDay),
                size: 72,
                color: Colors.white,
              ),
            ],
          ),
          Text(current.weatherCode.description, style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Sensación térmica ${formatTemperature(current.apparentTemperature)}',
            style: textTheme.bodyLarge,
          ),
          if (today != null)
            Text(
              'Máx ${formatTemperature(today.maxTemperature)} · '
              'Mín ${formatTemperature(today.minTemperature)}',
              style: textTheme.bodyLarge,
            ),
        ],
      ),
    );
  }
}
