import 'package:material_ui/material_ui.dart';

import '../models/forecast.dart';
import '../utils/formatters.dart';

/// Datos adicionales del día en dos columnas.
class WeatherDetails extends StatelessWidget {
  const WeatherDetails({super.key, required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final current = forecast.current;
    final today = forecast.today;
    final uvIndex = today?.uvIndex;
    final sunrise = today?.sunrise;
    final sunset = today?.sunset;

    final items = [
      _DetailItem(
        Icons.water_drop_outlined,
        'Humedad',
        '${current.humidity} %',
      ),
      _DetailItem(
        Icons.air_rounded,
        'Viento',
        '${formatDecimal(current.windSpeed)} ${forecast.units.windSpeed.symbol} '
            '${formatWindDirection(current.windDirection)}',
      ),
      _DetailItem(
        Icons.speed_rounded,
        'Presión',
        '${current.pressure.round()} hPa',
      ),
      _DetailItem(
        Icons.umbrella_outlined,
        'Lluvia hoy',
        '${formatDecimal(today?.precipitationSum ?? current.precipitation)} mm',
      ),
      if (uvIndex != null)
        _DetailItem(
          Icons.wb_sunny_outlined,
          'Índice UV',
          '${formatDecimal(uvIndex)} · ${uvIndexLevel(uvIndex)}',
        ),
      if (sunrise != null && sunset != null)
        _DetailItem(
          Icons.wb_twilight_rounded,
          'Amanecer y atardecer',
          '${formatHour(sunrise)} – ${formatHour(sunset)}',
        ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _DetailCard(item: items[i])),
                  Expanded(
                    child: i + 1 < items.length
                        ? _DetailCard(item: items[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailItem {
  const _DetailItem(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.item});

  final _DetailItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(item.label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              item.value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
