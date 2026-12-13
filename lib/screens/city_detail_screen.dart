import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../models/forecast.dart';
import '../models/measurement_units.dart';
import '../providers/settings_provider.dart';
import '../services/weather_service.dart';
import '../widgets/current_weather_header.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/favorite_button.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/section_title.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_details.dart';

/// Pronóstico completo de la ciudad recibida desde otra pantalla.
class CityDetailScreen extends StatefulWidget {
  const CityDetailScreen({super.key, required this.city});

  final City city;

  static Route<void> route(City city) =>
      MaterialPageRoute(builder: (_) => CityDetailScreen(city: city));

  @override
  State<CityDetailScreen> createState() => _CityDetailScreenState();
}

class _CityDetailScreenState extends State<CityDetailScreen> {
  Future<Forecast>? _forecast;
  MeasurementUnits? _units;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Si el usuario cambia las unidades en Ajustes, se vuelve a consultar.
    final units = context.watch<SettingsProvider>().units;
    if (units != _units) {
      _units = units;
      _forecast = _fetchForecast(units);
    }
  }

  Future<Forecast> _fetchForecast(MeasurementUnits units) =>
      context.read<WeatherService>().fetchForecast(widget.city, units);

  Future<void> _reload() {
    final future = _fetchForecast(_units!);
    setState(() {
      _forecast = future;
    });
    // El error lo muestra el FutureBuilder; aquí solo se espera a que termine.
    return future.then((_) {}, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final city = widget.city;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(city.name),
            if (city.location.isNotEmpty)
              Text(city.location, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [FavoriteButton(city: city)],
      ),
      body: FutureBuilder<Forecast>(
        future: _forecast,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: _ForecastContent(forecast: snapshot.requireData),
            );
          }
          if (snapshot.hasError &&
              snapshot.connectionState == ConnectionState.done) {
            return ErrorView(error: snapshot.error, onRetry: _reload);
          }
          return const LoadingView(message: 'Cargando pronóstico…');
        },
      ),
    );
  }
}

class _ForecastContent extends StatelessWidget {
  const _ForecastContent({required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        CurrentWeatherHeader(forecast: forecast),
        const SectionTitle('Próximas 24 horas'),
        HourlyForecastList(hours: forecast.nextHours()),
        const SectionTitle('Próximos 7 días'),
        DailyForecastList(days: forecast.daily, today: forecast.current.time),
        const SectionTitle('Detalles de hoy'),
        WeatherDetails(forecast: forecast),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Datos meteorológicos de Open-Meteo.com (CC BY 4.0)',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
