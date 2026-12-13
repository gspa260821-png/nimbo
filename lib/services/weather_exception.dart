enum WeatherErrorType { noConnection, timeout, server, invalidData }

/// Error al consultar el servicio del clima.
class WeatherException implements Exception {
  const WeatherException(this.type, {this.statusCode});

  final WeatherErrorType type;
  final int? statusCode;

  /// Mensaje listo para mostrar al usuario.
  String get message => switch (type) {
    WeatherErrorType.noConnection =>
      'No hay conexión a internet. Revisa tu red e inténtalo de nuevo.',
    WeatherErrorType.timeout =>
      'El servicio del clima tardó demasiado en responder. Inténtalo de nuevo.',
    WeatherErrorType.server =>
      'El servicio del clima no está disponible (error $statusCode). '
          'Inténtalo más tarde.',
    WeatherErrorType.invalidData =>
      'Recibimos datos inesperados del servicio del clima.',
  };

  @override
  String toString() => 'WeatherException($type, $statusCode)';
}

/// Mensaje para el usuario a partir de cualquier error.
String errorMessage(Object? error) => error is WeatherException
    ? error.message
    : 'Ocurrió un error inesperado. Inténtalo de nuevo.';
