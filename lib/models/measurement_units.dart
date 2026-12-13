enum TemperatureUnit {
  celsius(apiValue: 'celsius', symbol: '°C'),
  fahrenheit(apiValue: 'fahrenheit', symbol: '°F');

  const TemperatureUnit({required this.apiValue, required this.symbol});

  final String apiValue;
  final String symbol;
}

enum WindSpeedUnit {
  kilometersPerHour(apiValue: 'kmh', symbol: 'km/h'),
  metersPerSecond(apiValue: 'ms', symbol: 'm/s'),
  milesPerHour(apiValue: 'mph', symbol: 'mph'),
  knots(apiValue: 'kn', symbol: 'nudos');

  const WindSpeedUnit({required this.apiValue, required this.symbol});

  final String apiValue;
  final String symbol;
}

/// Unidades con las que se piden y se muestran los datos del clima.
class MeasurementUnits {
  const MeasurementUnits({
    this.temperature = TemperatureUnit.celsius,
    this.windSpeed = WindSpeedUnit.kilometersPerHour,
  });

  final TemperatureUnit temperature;
  final WindSpeedUnit windSpeed;

  @override
  bool operator ==(Object other) =>
      other is MeasurementUnits &&
      other.temperature == temperature &&
      other.windSpeed == windSpeed;

  @override
  int get hashCode => Object.hash(temperature, windSpeed);
}
