part of '../meal_analysis.dart';

MealAnalysis _mealAnalysisFromJson(Map<String, dynamic> json) {
  final microsJson = (json['micros'] as List?) ?? const [];
  final micros = <MicroNutrient>[];
  for (final item in microsJson) {
    if (item is! Map) continue;
    final name = _string(item['name']);
    if (name.isEmpty) continue;
    micros.add(
      MicroNutrient(
        name: name,
        value: _string(item['value']),
        note: _string(item['note']),
        icon: _microIcons[micros.length % _microIcons.length],
        badge: _nullableString(item['badge']),
      ),
    );
  }

  final allergiesJson = (json['allergies'] as List?) ?? const [];
  final allergies = <AllergyNote>[];
  for (final item in allergiesJson) {
    if (item is! Map) continue;
    final text = _string(item['text']);
    if (text.isEmpty) continue;
    allergies.add(AllergyNote(text: text, level: _allergyLevel(item['level'])));
  }

  final suggestionsJson = (json['suggestions'] as List?) ?? const [];
  final suggestions = <CalorieSuggestion>[];
  for (final item in suggestionsJson) {
    if (item is! Map) continue;
    final title = _string(item['title']);
    if (title.isEmpty) continue;
    suggestions.add(
      CalorieSuggestion(
        title: title,
        delta: _string(item['delta']),
        description: _string(item['description']),
        icon: _suggestionIcons[suggestions.length % _suggestionIcons.length],
      ),
    );
  }

  return MealAnalysis(
    name: _string(json['name']).isEmpty ? 'وجبة غير معروفة' : _string(json['name']),
    description: _string(json['description']),
    category: _string(json['category']).isEmpty ? 'وجبة' : _string(json['category']),
    tag: _string(json['tag']).isEmpty ? 'تحليل ذكي' : _string(json['tag']),
    confidencePercent: _int(json['confidencePercent'], 0, 100, 90),
    calories: _int(json['calories'], 0, 20000, 0),
    analyzedAgo: 'الآن',
    proteinG: _double(json['proteinG'], 0, 2000),
    carbsG: _double(json['carbsG'], 0, 2000),
    fatG: _double(json['fatG'], 0, 2000),
    micros: micros,
    healthTitle: _string(json['healthTitle']).isEmpty
        ? 'التقييم الصحي للوجبة'
        : _string(json['healthTitle']),
    healthText: _string(json['healthText']),
    allergies: allergies,
    suggestions: suggestions,
  );
}

const List<IconData> _microIcons = [
  Icons.grass_rounded,
  Icons.water_drop_outlined,
  Icons.bolt_rounded,
  Icons.bolt_outlined,
  Icons.wb_sunny_outlined,
  Icons.eco_outlined,
];

const List<IconData> _suggestionIcons = [
  Icons.trending_down_rounded,
  Icons.swap_horiz_rounded,
  Icons.eco_rounded,
];
