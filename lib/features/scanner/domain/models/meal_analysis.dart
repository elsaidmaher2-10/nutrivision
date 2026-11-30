import 'package:flutter/material.dart';

part 'parts/meal_analysis_json_utils.dart';
part 'parts/meal_analysis_models.dart';
part 'parts/meal_analysis_parsing.dart';
part 'parts/meal_analysis_samples.dart';

class MealAnalysis {
  const MealAnalysis({
    required this.name,
    required this.description,
    required this.category,
    required this.tag,
    required this.confidencePercent,
    required this.calories,
    required this.analyzedAgo,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.micros,
    required this.healthTitle,
    required this.healthText,
    required this.allergies,
    required this.suggestions,
    this.imageUrl,
  });

  final String name;
  final String description;
  final String category;
  final String tag;
  final int confidencePercent;
  final int calories;
  final String analyzedAgo;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final List<MicroNutrient> micros;
  final String healthTitle;
  final String healthText;
  final List<AllergyNote> allergies;
  final List<CalorieSuggestion> suggestions;
  final String? imageUrl;

  double get totalGrams => proteinG + carbsG + fatG;

  double get _energy => proteinG * 4 + carbsG * 4 + fatG * 9;

  int _pct(double kcal) => _energy == 0 ? 0 : (kcal / _energy * 100).round();

  int get proteinPercent => _pct(proteinG * 4);
  int get carbsPercent => _pct(carbsG * 4);
  int get fatPercent => _pct(fatG * 9);

  factory MealAnalysis.fromAiJson(Map<String, dynamic> json) =>
      _mealAnalysisFromJson(json);
}
