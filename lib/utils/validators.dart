const cityNameMinLength = 2;
const cityNameMaxLength = 60;

/// Letras (con tildes y ñ), espacios, puntos, apóstrofos y guiones,
/// empezando por una letra. Ejemplos válidos: "Quito", "St. John's", "Saint-Malo".
final _cityNamePattern = RegExp(r"^\p{L}[\p{L}\p{M} .'’-]*$", unicode: true);
final _countryCodePattern = RegExp(r'^[A-Za-z]{2}$');

/// Reglas del nombre de la ciudad: obligatorio, entre 2 y 60 caracteres y
/// solo caracteres que aparecen en nombres de lugares.
String? validateCityName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Escribe el nombre de una ciudad.';
  if (name.length < cityNameMinLength) {
    return 'Escribe al menos $cityNameMinLength letras.';
  }
  if (name.length > cityNameMaxLength) {
    return 'Usa como máximo $cityNameMaxLength caracteres.';
  }
  if (!_cityNamePattern.hasMatch(name)) {
    return 'Usa solo letras, espacios, puntos, apóstrofos o guiones.';
  }
  return null;
}

/// El país es opcional; si se escribe, debe ser un código de 2 letras.
String? validateCountryCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty || _countryCodePattern.hasMatch(code)) return null;
  return 'Escribe el código de 2 letras del país, por ejemplo EC.';
}
