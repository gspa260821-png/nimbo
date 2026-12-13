import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../services/weather_service.dart';
import '../widgets/city_result_tile.dart';
import '../widgets/city_search_form.dart';
import '../widgets/search_suggestions.dart';
import '../widgets/state_views.dart';
import 'city_detail_screen.dart';

/// Búsqueda de ciudades con formulario validado.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SearchScreen());

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _countryController = TextEditingController();

  // Los errores se muestran mientras se escribe solo después del primer intento.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  ({String name, String? countryCode})? _lastQuery;
  Future<List<City>>? _results;

  @override
  void dispose() {
    _nameController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    final countryCode = _countryController.text.trim().toUpperCase();
    _lastQuery = (
      name: _nameController.text.trim(),
      countryCode: countryCode.isEmpty ? null : countryCode,
    );
    _search();
  }

  void _search() {
    final query = _lastQuery;
    if (query == null) return;
    final results = context.read<WeatherService>().searchCities(
      query.name,
      countryCode: query.countryCode,
    );
    // El FutureBuilder empieza a escuchar en el siguiente frame; si la
    // petición falla antes, esto evita que el error se reporte como no manejado.
    results.ignore();
    setState(() {
      _results = results;
    });
  }

  void _searchSuggestion(String cityName) {
    _nameController.text = cityName;
    _countryController.clear();
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar ciudad')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: CitySearchForm(
              formKey: _formKey,
              nameController: _nameController,
              countryController: _countryController,
              autovalidateMode: _autovalidateMode,
              onSubmit: _submit,
            ),
          ),
          Expanded(
            child: _results == null
                ? SearchSuggestions(onSelected: _searchSuggestion)
                : FutureBuilder<List<City>>(
                    future: _results,
                    builder: _buildResults,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<List<City>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const LoadingView(message: 'Buscando ciudades…');
    }
    if (snapshot.hasError) {
      return ErrorView(
        title: 'No pudimos buscar',
        error: snapshot.error,
        onRetry: _search,
      );
    }

    final cities = snapshot.requireData;
    if (cities.isEmpty) {
      return MessageView(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        message:
            'No encontramos «${_lastQuery?.name}». Revisa cómo está escrito '
            'o quita el filtro de país.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: cities.length,
      itemBuilder: (context, index) => CityResultTile(
        city: cities[index],
        onTap: () =>
            Navigator.of(context).push(CityDetailScreen.route(cities[index])),
      ),
    );
  }
}
