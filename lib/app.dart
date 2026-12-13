import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'services/preferences_service.dart';
import 'services/weather_service.dart';

/// Raíz de la app: registra los providers que comparten las pantallas.
class NimboApp extends StatelessWidget {
  const NimboApp({
    super.key,
    required this.preferences,
    required this.weatherService,
  });

  final PreferencesService preferences;
  final WeatherService weatherService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WeatherService>.value(value: weatherService),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(preferences)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(preferences)),
      ],
      child: MaterialApp(
        title: 'Nimbo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeScreen(),
      ),
    );
  }
}
