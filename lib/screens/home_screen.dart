import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../models/city_weather.dart';
import '../models/measurement_units.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../services/weather_service.dart';
import '../widgets/city_weather_card.dart';
import '../widgets/refresh_status.dart';
import '../widgets/state_views.dart';
import 'city_detail_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

/// Pantalla de inicio: el clima actual de las ciudades guardadas.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void>? _loading;
  Map<int, CityWeather> _weatherByCity = const {};
  Set<int> _requestedCityIds = const {};
  MeasurementUnits? _requestedUnits;
  DateTime? _updatedAt;
  int _lastRequest = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Se vuelve a consultar solo si hay una ciudad nueva o cambiaron las
    // unidades; al quitar una ciudad no hace falta pedir nada.
    final cities = context.watch<FavoritesProvider>().cities;
    final units = context.watch<SettingsProvider>().units;
    final hasNewCity = cities.any(
      (city) => !_requestedCityIds.contains(city.id),
    );
    if (hasNewCity || units != _requestedUnits) {
      _loading = _loadWeather(cities, units);
    }
  }

  Future<void> _loadWeather(List<City> cities, MeasurementUnits units) async {
    final request = ++_lastRequest;
    _requestedCityIds = {for (final city in cities) city.id};
    _requestedUnits = units;
    final results = await context.read<WeatherService>().fetchCurrentWeather(
      cities,
      units,
    );
    // Si mientras tanto empezó otra consulta (p. ej. se agregó una ciudad),
    // esta respuesta ya está desactualizada y no debe pisar a la nueva.
    if (request != _lastRequest) return;
    _weatherByCity = {for (final item in results) item.city.id: item};
    _updatedAt = DateTime.now();
  }

  Future<void> _refresh() {
    final future = _loadWeather(
      context.read<FavoritesProvider>().cities,
      context.read<SettingsProvider>().units,
    );
    setState(() {
      _loading = future;
    });
    // El error lo muestra el FutureBuilder; aquí solo se espera a que termine.
    return future.catchError((Object _) {});
  }

  void _removeCity(City city) {
    final favorites = context.read<FavoritesProvider>();
    final index = favorites.cities.indexOf(city);
    favorites.remove(city);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Quitaste ${city.name}'),
          // Un aviso con acción queda fijo por defecto; se cierra solo, salvo con
          // TalkBack activo, que necesita tiempo para llegar al botón.
          persist: MediaQuery.accessibleNavigationOf(context),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => favorites.insert(index, city),
          ),
        ),
      );
  }

  void _open(Route<void> route) => Navigator.of(context).push(route);

  @override
  Widget build(BuildContext context) {
    final cities = context.watch<FavoritesProvider>().cities;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis ciudades'),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _open(SettingsScreen.route()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(SearchScreen.route()),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Agregar ciudad'),
      ),
      body: cities.isEmpty
          ? _buildEmpty()
          : FutureBuilder<void>(
              future: _loading,
              builder: (context, snapshot) => _buildWeather(cities, snapshot),
            ),
    );
  }

  Widget _buildEmpty() {
    return MessageView(
      icon: Icons.travel_explore_rounded,
      title: 'Aún no tienes ciudades',
      message: 'Busca una ciudad para ver su clima y guárdala con el corazón.',
      action: FilledButton.icon(
        onPressed: () => _open(SearchScreen.route()),
        icon: const Icon(Icons.search_rounded),
        label: const Text('Buscar ciudad'),
      ),
    );
  }

  Widget _buildWeather(List<City> cities, AsyncSnapshot<void> snapshot) {
    final isLoading = snapshot.connectionState == ConnectionState.waiting;
    final error = isLoading ? null : snapshot.error;

    if (_weatherByCity.isEmpty) {
      if (isLoading) return const LoadingView(message: 'Consultando el clima…');
      if (error != null) return ErrorView(error: error, onRetry: _refresh);
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        // Espacio inferior para que el botón flotante no tape la última tarjeta.
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        itemCount: cities.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return RefreshStatus(
              updatedAt: _updatedAt,
              error: error,
              onRetry: _refresh,
            );
          }
          final city = cities[index - 1];
          return Dismissible(
            key: ValueKey(city.id),
            direction: DismissDirection.endToStart,
            background: const _RemoveBackground(),
            onDismissed: (_) => _removeCity(city),
            child: CityWeatherCard(
              city: city,
              weather: _weatherByCity[city.id],
              isLoading: isLoading,
              onTap: () => _open(CityDetailScreen.route(city)),
            ),
          );
        },
      ),
    );
  }
}

class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(Icons.delete_outline_rounded, color: colors.onErrorContainer),
    );
  }
}
