part of '../meal_analysis.dart';

abstract final class MealAnalysisSamples {
  static MealAnalysis koshary({String? name}) => MealAnalysis(
    name: name ?? 'طبق كشري مصري متوسط',
    imageUrl:
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSnBwrZVPjkbPbGeFAuZw8j9EatqwLGAF5lPBmqPa7apQ&s=1080",
    description: 'مع صلصة الطماطم الحارة ودقوس والثوم المقرمش',
    category: 'غداء',
    tag: 'طاقة عالية',
    confidencePercent: 96,
    calories: 450,
    analyzedAgo: 'دقيقتين',
    proteinG: 28,
    carbsG: 55,
    fatG: 14,
    micros: const [
      MicroNutrient(
        name: 'الألياف الغذائية',
        value: '8 جم',
        note: 'ممتاز للهضم',
        icon: Icons.grass_rounded,
      ),
      MicroNutrient(
        name: 'الصوديوم',
        value: '620 ملغ',
        note: 'متوسطة الملوحة',
        icon: Icons.water_drop_outlined,
      ),
      MicroNutrient(
        name: 'الحديد',
        value: '4.2 ملغ',
        note: '23% احتياج يومي',
        icon: Icons.bolt_rounded,
      ),
      MicroNutrient(
        name: 'الكالسيوم',
        value: '95 ملغ',
        note: '10% احتياج يومي',
        icon: Icons.bolt_outlined,
      ),
      MicroNutrient(
        name: 'فيتامين C',
        value: '18 ملغ',
        note: 'من الصلصة والدقوس',
        icon: Icons.wb_sunny_outlined,
        badge: 'جيد جداً',
      ),
    ],
    healthTitle: 'التقييم الصحي للوجبة',
    healthText:
        'وجبة طاقة عالية - غنية بالألياف والبروتين النباتي. تمنحك هذه '
        'الوجبة دفعة مستدامة من الطاقة بفضل تنوع الحبوب والعدس، مع '
        'توفير نسبة ممتازة من الألياف الداعمة لصحة الأمعاء.',
    allergies: const [
      AllergyNote(
        text: 'خالي من الجلوتين (معكرونة بديلة)',
        level: AllergyLevel.safe,
      ),
      AllergyNote(text: 'يحتوي على بصل وثوم', level: AllergyLevel.warning),
      AllergyNote(text: 'مضافات زيوت نباتية مقلية', level: AllergyLevel.info),
    ],
    suggestions: const [
      CalorieSuggestion(
        title: 'تقليل كمية الزيت المقلي',
        delta: '-65 سعرة',
        description:
            'استخدام بصل مقرمش مخبوز بالفرن بدلاً من المقلي بالزيت الغزير '
            'للحفاظ على القوام المقرمش بسعرات أقل.',
        icon: Icons.trending_down_rounded,
      ),
      CalorieSuggestion(
        title: 'مضاعفة نسبة العدس البني',
        delta: '-40 سعرة + بروتين إضافي',
        description:
            'تقليل نسبة الأرز الأبيض وزيادة حصة العدس البني لرفع القيمة '
            'الغذائية وإبطاء امتصاص الكربوهيدرات.',
        icon: Icons.swap_horiz_rounded,
      ),
    ],
  );
}
