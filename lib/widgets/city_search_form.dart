import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/validators.dart';

/// Muestra el código de país en mayúsculas mientras se escribe (EC, CO, PE).
final _upperCase = TextInputFormatter.withFunction(
  (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
);

/// Formulario de búsqueda: nombre de la ciudad (obligatorio) y código de
/// país (opcional). La pantalla que lo usa decide qué hacer al buscar.
class CitySearchForm extends StatelessWidget {
  const CitySearchForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.countryController,
    required this.autovalidateMode,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController countryController;
  final AutovalidateMode autovalidateMode;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: autovalidateMode,
      child: Column(
        children: [
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Ciudad',
              hintText: 'Ej.: Guayaquil',
              prefixIcon: Icon(Icons.location_city_rounded),
            ),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            validator: validateCityName,
            onFieldSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: countryController,
                  decoration: const InputDecoration(
                    labelText: 'País (opcional)',
                    hintText: 'EC',
                    helperText: 'Código de 2 letras',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
                    LengthLimitingTextInputFormatter(2),
                    _upperCase,
                  ],
                  validator: validateCountryCode,
                  onFieldSubmitted: (_) => onSubmit(),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: FilledButton.icon(
                  onPressed: onSubmit,
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Buscar'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
