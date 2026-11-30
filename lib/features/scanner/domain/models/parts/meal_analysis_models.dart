part of '../meal_analysis.dart';

enum AllergyLevel { safe, warning, info }

class MicroNutrient {
  const MicroNutrient({
    required this.name,
    required this.value,
    required this.note,
    required this.icon,
    this.badge,
  });

  final String name;
  final String value;
  final String note;
  final IconData icon;
  final String? badge;
}

class AllergyNote {
  const AllergyNote({required this.text, required this.level});

  final String text;
  final AllergyLevel level;
}

class CalorieSuggestion {
  const CalorieSuggestion({
    required this.title,
    required this.delta,
    required this.description,
    required this.icon,
  });

  final String title;
  final String delta;
  final String description;
  final IconData icon;
}
