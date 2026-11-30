part of '../meal_analysis.dart';

String _string(Object? value) => value?.toString().trim() ?? '';

String? _nullableString(Object? value) {
  final text = _string(value);
  return text.isEmpty ? null : text;
}

int _int(Object? value, int min, int max, int fallback) {
  final number = value is num ? value.toDouble() : double.tryParse('$value');
  if (number == null || !number.isFinite) return fallback;
  return number.round().clamp(min, max);
}

double _double(Object? value, double min, double max) {
  final number = value is num ? value.toDouble() : double.tryParse('$value');
  if (number == null || !number.isFinite) return 0;
  return number.clamp(min, max).toDouble();
}

AllergyLevel _allergyLevel(Object? value) => switch (_string(value)) {
  'safe' => AllergyLevel.safe,
  'warning' => AllergyLevel.warning,
  _ => AllergyLevel.info,
};
