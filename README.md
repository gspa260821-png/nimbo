# Nimbo · Clima por ciudad

Aplicación Flutter para consultar el clima actual y el pronóstico de cualquier ciudad con
datos de Open-Meteo. Permite guardar ciudades favoritas y elegir las unidades de medida.

## Autor

| Campo | Dato |
|---|---|
| Nombre | Jorge Salazar |
| Usuario de GitHub | gspa260821-png |
| Asignatura | Programación para Dispositivos Móviles (Programación IV) |
| Docente | Gregorio Cruz |
| Institución | Universidad Ecotec |
| Modalidad | Individual |

## Capturas

| Mis ciudades | Búsqueda | Detalle | Ajustes |
|:---:|:---:|:---:|:---:|
| <img src="docs/capturas/01_inicio.png" width="200"> | <img src="docs/capturas/04_resultados.png" width="200"> | <img src="docs/capturas/05_detalle.png" width="200"> | <img src="docs/capturas/08_ajustes.png" width="200"> |
| **Validación** | **Error con reintento** | **Quitar y deshacer** | **Modo oscuro** |
| <img src="docs/capturas/03_validacion.png" width="200"> | <img src="docs/capturas/09_error.png" width="200"> | <img src="docs/capturas/11_deshacer.png" width="200"> | <img src="docs/capturas/12_modo_oscuro.png" width="200"> |

## Funcionalidades

- **Mis ciudades:** clima actual de todas las ciudades guardadas en una sola petición.
  Se actualiza deslizando hacia abajo y una ciudad se quita deslizándola a la izquierda,
  con opción de deshacer.
- **Búsqueda con formulario validado:** nombre obligatorio (2 a 60 caracteres, solo letras
  y signos de nombres de lugares) y país opcional con código de 2 letras. Incluye
  sugerencias de un toque.
- **Detalle:** temperatura actual, sensación térmica, máxima y mínima, próximas 24 horas,
  pronóstico de 7 días con barra de rango y datos del día (humedad, viento, presión,
  lluvia, índice UV, amanecer y atardecer).
- **Favoritos:** el corazón guarda o quita una ciudad desde los resultados o el detalle y el
  cambio se ve al instante en todas las pantallas.
- **Ajustes:** temperatura en °C o °F y viento en km/h, m/s, mph o nudos. También se pueden
  borrar todas las ciudades guardadas.
- **Persistencia:** ciudades y unidades se guardan en el teléfono y se recuperan al reabrir.
- **Estados claros:** carga, error con botón Reintentar y estado vacío en cada pantalla.
  La app sigue el modo claro u oscuro del teléfono.

## Requisitos del enunciado

| # | Requisito | Dónde se cumple |
|---|---|---|
| R1 | Pantallas y navegación | 4 pantallas en `lib/screens/`; la ciudad elegida se pasa al detalle con `CityDetailScreen(city: city)` |
| R2 | Consumo de API REST | `lib/services/weather_service.dart` con `http`, `async`/`await` y `Future` |
| R3 | Modelos de datos | `lib/models/` con `fromJson`; `City` también con `toJson` |
| R4 | Listas dinámicas | `ListView.builder` con tarjetas propias en inicio, resultados, horas y días |
| R5 | Carga y error | `FutureBuilder` + `LoadingView` / `ErrorView` con Reintentar (`lib/widgets/state_views.dart`) |
| R6 | Persistencia local | `lib/services/preferences_service.dart` con `shared_preferences` |
| R7 | Formulario con validación | `lib/widgets/city_search_form.dart` y `lib/utils/validators.dart` |
| R8 | Organización del código | carpetas por capa; la pantalla más extensa tiene 197 líneas |

## Tecnologías y paquetes

| Tecnología | Uso |
|---|---|
| Flutter 3.50 y Dart 3.14 | Framework y lenguaje |
| `material_ui` | Componentes Material 3 |
| `http` 1.7 | Peticiones a la API REST |
| `provider` 6.1 | Estado compartido entre pantallas |
| `shared_preferences` 2.5 | Guardado local de favoritos y unidades |
| `flutter_test` y `http/testing` | Pruebas unitarias y de widgets |
| [Open-Meteo](https://open-meteo.com/) | Geocoding API y Forecast API, gratuitas y sin clave |

## Estructura

```
lib/
├── main.dart          arranque: preferencias y servicio, runApp
├── app.dart           MultiProvider y MaterialApp (tema e idioma español)
├── config/            parámetros de la API y tema visual
├── models/            City, CurrentWeather, HourlyForecast, DailyForecast, Forecast…
├── services/          WeatherService (HTTP), PreferencesService y errores
├── providers/         FavoritesProvider y SettingsProvider
├── screens/           inicio, búsqueda, detalle y ajustes
├── widgets/           tarjetas, listas, formulario y estados de carga/error
└── utils/             validaciones y formatos en español
test/                  pruebas con respuestas reales de la API en test/fixtures
```

## Cómo clonar y ejecutar

Requisitos: Flutter 3.50 o superior y un emulador o teléfono Android.

```bash
git clone https://github.com/gspa260821-png/nimbo.git
cd nimbo
flutter pub get
flutter run
```

Análisis, pruebas y APK:

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Investigación: gestión de estado con Provider

**Qué problema resuelve.** La lista de ciudades guardadas se ve en el inicio, se cambia desde
el detalle y desde la búsqueda, y las unidades de Ajustes afectan a todas las pantallas.
Pasar esos datos por constructores y avisar los cambios con `setState` obligaría a
reconstruir pantallas enteras y a encadenar callbacks. Provider guarda ese estado en un
objeto compartido (`ChangeNotifier`) y reconstruye solo los widgets que lo escuchan.

**Instalación y configuración.** Se agregó con `flutter pub add provider` y se registra en
`lib/app.dart`:

```dart
MultiProvider(
  providers: [
    Provider<WeatherService>.value(value: weatherService),
    ChangeNotifierProvider(create: (_) => FavoritesProvider(preferences)),
    ChangeNotifierProvider(create: (_) => SettingsProvider(preferences)),
  ],
  child: MaterialApp(...),
)
```

**Fragmento clave.**

```dart
// providers/favorites_provider.dart
Future<void> _update(List<City> cities) {
  _cities = List.unmodifiable(cities);
  notifyListeners();                          // avisa a las pantallas
  return _preferences.saveFavorites(_cities); // y lo guarda en el teléfono
}

// widgets/favorite_button.dart
final isFavorite = context.select<FavoritesProvider, bool>(
  (favorites) => favorites.contains(city),
);
...
onPressed: () => context.read<FavoritesProvider>().toggle(city),
```

`context.read` se usa en los callbacks porque solo necesita llamar a un método.
`context.select` hace que cada corazón se redibuje únicamente cuando cambia el estado de su
ciudad. El inicio usa `context.watch` sobre la lista, así que al volver del detalle ya
muestra la ciudad nueva sin recargar nada a mano.

**Dificultades encontradas.**

- `setState(() => _loading = future)` devuelve el `Future` asignado y Flutter lo rechaza; se
  cambió a un bloque `{ _loading = future; }`. Lo detectó una prueba de widget del botón
  Reintentar.
- Si una búsqueda fallaba antes de que el `FutureBuilder` empezara a escucharla, el error se
  reportaba como no manejado; se resolvió con `Future.ignore()` en el momento de crearla.
- Open-Meteo responde un objeto al consultar una ciudad y una lista al consultar varias; el
  servicio acepta las dos formas.
- Si se agregaba una ciudad mientras otra consulta seguía en curso, la respuesta vieja podía
  llegar al final y borrar los datos nuevos. Cada consulta lleva un número y solo se aplica la
  más reciente.
- En `material_ui` un `SnackBar` con acción queda fijo por defecto, así que el aviso de
  "Deshacer" no se cerraba. Ahora se cierra solo y queda fijo únicamente con TalkBack activo.
- En Flutter 3.50 `package:flutter/material.dart` quedó obsoleto y los widgets Material se
  importan desde `package:material_ui/material_ui.dart`.

**Fuentes consultadas.**

1. Flutter. *Simple app state management*. https://docs.flutter.dev/data-and-backend/state-mgmt/simple
2. Flutter. *State management*. https://docs.flutter.dev/data-and-backend/state-mgmt/intro
3. Rousselet, R. *provider* (pub.dev). https://pub.dev/packages/provider
4. Flutter. *ChangeNotifier class*. https://api.flutter.dev/flutter/package-listen_listen/ChangeNotifier-class.html
5. Open-Meteo. *Weather Forecast API*. https://open-meteo.com/en/docs

## Pruebas

- `flutter analyze`: sin observaciones.
- `flutter test`: 71 pruebas en verde (modelos, servicio con `MockClient`, persistencia,
  providers, validaciones, formatos y las cuatro pantallas), con 97,3 % de cobertura de
  líneas en `lib/`.
- Prueba manual en web con vista de celular y en un emulador Android 16 (Pixel 7) con el APK
  de lanzamiento: búsqueda, detalle, favoritos, unidades, red apagada con reintento,
  persistencia tras cerrar la app y modo oscuro.

## Colaboración

Actividad realizada de forma individual, sin compañeros de equipo; no se recibieron
Pull Requests.

## Uso de IA

La declaración de uso de IA se entrega firmada en el informe de evidencias (PDF).

## Enlaces

- APK: https://github.com/gspa260821-png/nimbo/releases/latest

## Créditos

Datos meteorológicos de [Open-Meteo.com](https://open-meteo.com/) bajo licencia
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
