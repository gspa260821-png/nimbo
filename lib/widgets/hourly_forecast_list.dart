import 'package:material_ui/material_ui.dart';

import '../models/hourly_forecast.dart';
import '../utils/formatters.dart';
import 'weather_style.dart';

/// Lista horizontal con el pronóstico de las próximas horas.
class HourlyForecastList extends StatelessWidget {
  const HourlyForecastList({super.key, required this.hours});

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) {
    // La altura crece con el tamaño de letra del teléfono para no cortar textos.
    final height = 56 + MediaQuery.textScalerOf(context).scale(76);
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: hours.length,
        itemBuilder: (context, index) =>
            _HourlyTile(hour: hours[index], isNow: index == 0),
      ),
    );
  }
}

class _HourlyTile extends StatelessWidget {
  const _HourlyTile({required this.hour, required this.isNow});

  final HourlyForecast hour;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rainChance = hour.precipitationProbability;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: isNow ? theme.colorScheme.primaryContainer : null,
      child: SizedBox(
        width: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isNow ? 'Ahora' : formatHour(hour.time),
                style: theme.textTheme.labelMedium,
              ),
              Icon(
                hour.weatherCode.icon(isDay: hour.isDay),
                color: theme.colorScheme.primary,
              ),
              Text(
                formatTemperature(hour.temperature),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                rainChance == null ? '' : '$rainChance %',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
