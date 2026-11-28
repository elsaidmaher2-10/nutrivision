import 'package:flutter/material.dart';

/// Data model for an AI-suggested recipe shown on the Discover screen
/// and its dedicated Preparation Method screen.
class AiRecipe {
  const AiRecipe({
    required this.id,
    required this.imagePath,
    required this.rating,
    required this.category,
    required this.categoryColor,
    required this.name,
    required this.durationMinutes,
    required this.calories,
    required this.proteinGrams,
    required this.ingredients,
    required this.detailedIngredients,
    required this.steps,
  });

  final String id;
  final String imagePath;
  final double rating;
  final String category;
  final Color categoryColor;
  final String name;
  final int durationMinutes;
  final int calories;
  final int proteinGrams;
  final List<String> ingredients;
  final List<String> detailedIngredients;
  final List<String> steps;
}
