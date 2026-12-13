import 'package:flutter/foundation.dart';

import '../models/measurement_units.dart';
import '../services/preferences_service.dart';

/// Unidades elegidas por el usuario, compartidas por todas las pantallas.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._preferences)
    : _units = MeasurementUnits(
        temperature: _preferences.loadTemperatureUnit(),
        windSpeed: _preferences.loadWindSpeedUnit(),
      );

  final PreferencesService _preferences;
  MeasurementUnits _units;

  MeasurementUnits get units => _units;

  Future<void> setTemperatureUnit(TemperatureUnit unit) async {
    if (unit == _units.temperature) return;
    _units = MeasurementUnits(temperature: unit, windSpeed: _units.windSpeed);
    notifyListeners();
    await _preferences.saveTemperatureUnit(unit);
  }

  Future<void> setWindSpeedUnit(WindSpeedUnit unit) async {
    if (unit == _units.windSpeed) return;
    _units = MeasurementUnits(temperature: _units.temperature, windSpeed: unit);
    notifyListeners();
    await _preferences.saveWindSpeedUnit(unit);
  }
}
