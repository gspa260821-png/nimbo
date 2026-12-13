import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/daily_forecast.dart';
import '../utils/formatters.dart';
import 'weather_style.dart';

/// Pronóstico de los próximos días con una barra que compara las
/// temperaturas de cada día con las de toda la semana.
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({super.key, required this.days, required this.today});

  final List<DailyForecast> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final weekMin = days.map((day) => day.minTemperature).reduce(math.min);
    final weekMax = days.map((day) => day.maxTemperature).reduce(math.max);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: days.length,
        itemBuilder: (context, index) => _DailyRow(
          day: days[index],
          label: formatDayName(days[index].date, today: today),
          weekMin: weekMin,
          weekMax: weekMax,
        ),
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.day,
    required this.label,
    required this.weekMin,
    required this.weekMax,
  });

  final DailyForecast day;
  final String label;
  final double weekMin;
  final double weekMax;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rainChance = day.precipitationProbability ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: theme.textTheme.bodyLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(day.weatherCode.icon(), color: theme.colorScheme.primary),
          SizedBox(
            width: 44,
            child: Text(
              rainChance > 0 ? '$rainChance %' : '',
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.end,
            ),
          ),
          const SizedBox(width: 12),
          Text(formatTemperature(day.minTemperature)),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: _TemperatureRangeBar(
              min: day.minTemperature,
              max: day.maxTemperature,
              weekMin: weekMin,
              weekMax: weekMax,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatTemperature(day.maxTemperature),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TemperatureRangeBar extends StatelessWidget {
  const _TemperatureRangeBar({
    required this.min,
    required this.max,
    required this.weekMin,
    required this.weekMax,
  });

  static const _height = 6.0;

  final double min;
  final double max;
  final double weekMin;
  final double weekMax;

  @override
  Widget build(BuildContext context) {
    final span = math.max(weekMax - weekMin, 1);
    final start = (min - weekMin) / span;
    final end = (max - weekMin) / span;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final barWidth = math.max(_height, width * (end - start));
        final left = math.min(width * start, width - barWidth);
        return Container(
          height: _height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          alignment: Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.only(left: math.max(0, left)),
            width: barWidth,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_height / 2),
              gradient: const LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFFFFA726)],
              ),
            ),
          ),
        );
      },
    );
  }
}
