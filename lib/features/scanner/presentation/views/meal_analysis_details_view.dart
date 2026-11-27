import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/nutri_card.dart';
import '../../../../core/widgets/nutri_nav_bar_item.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';

/// شريط التنقل السفلي حسب التصميم:
/// الرئيسية | سجل الطعام | اكتشف | حسابي
class _DetailsBottomNav extends StatelessWidget {
  const _DetailsBottomNav({required this.currentIndex});

  final int currentIndex;

  static const List<_NavEntry> _entries = [
    _NavEntry(Icons.home_rounded, 'الرئيسية', RouteNames.home),
    _NavEntry(Icons.restaurant_menu_rounded, 'سجل الطعام', RouteNames.mealsLog),
    _NavEntry(Icons.explore_outlined, 'اكتشف', RouteNames.discover),
    _NavEntry(Icons.account_circle_outlined, 'حسابي', RouteNames.profile),
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    context.go(_entries[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _entries.length; i++)
                NutriNavBarItem(
                  icon: _entries[i].icon,
                  label: _entries[i].label,
                  isSelected: currentIndex == i,
                  onTap: () => _onTap(context, i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavEntry {
  const _NavEntry(this.icon, this.label, this.route);
  final IconData icon;
  final String label;
  final String route;
}


enum AllergyLevel { safe, warning, info }

/// عنصر غذائي دقيق (ألياف، صوديوم، حديد...).
class MicroNutrient {
  const MicroNutrient({
    required this.name,
    required this.value,
    required this.note,
    required this.icon,
    this.badge,
  });

  final String name;
  final String value; // مثال: "8 جم"
  final String note;
  final IconData icon;
  final String? badge; // مثال: "جيد جداً" (لو موجود الكارت ياخد عرض كامل)
}

/// تنبيه حساسية / مكوّن.
class AllergyNote {
  const AllergyNote({required this.text, required this.level});

  final String text;
  final AllergyLevel level;
}

/// اقتراح بديل لتقليل السعرات.
class CalorieSuggestion {
  const CalorieSuggestion({
    required this.title,
    required this.delta,
    required this.description,
    required this.icon,
  });

  final String title;
  final String delta; // مثال: "-65 سعرة"
  final String description;
  final IconData icon;
}

/// نتيجة تحليل وجبة واحدة (اللي المفروض ترجع من الـ AI).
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
  final String category; // غداء
  final String tag; // طاقة عالية
  final int confidencePercent;
  final int calories;
  final String analyzedAgo; // دقيقتين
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

  /// نسبة مساهمة كل ماكرو في إجمالي الطاقة (بروتين وكارب 4 سعرات/جم، دهون 9).
  int _pct(double kcal) => _energy == 0 ? 0 : (kcal / _energy * 100).round();

  int get proteinPercent => _pct(proteinG * 4);
  int get carbsPercent => _pct(carbsG * 4);
  int get fatPercent => _pct(fatG * 9);
}


/// بيانات تجريبية لشاشة تفاصيل التحليل.
/// لما الـ AI يجهز: ارجع MealAnalysis حقيقي من الـ API بدل الدالة دي.
abstract final class MealAnalysisSamples {
  static MealAnalysis koshary({String? name}) => MealAnalysis(
        name: name ?? 'طبق كشري مصري متوسط',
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
          AllergyNote(
            text: 'يحتوي على بصل وثوم',
            level: AllergyLevel.warning,
          ),
          AllergyNote(
            text: 'مضافات زيوت نباتية مقلية',
            level: AllergyLevel.info,
          ),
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


/// أول كارت: صورة الوجبة + الاسم + السعرات + شارة ثقة الذكاء الاصطناعي.
class AnalysisHeroCard extends StatelessWidget {
  const AnalysisHeroCard({required this.analysis, super.key});

  final MealAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NutriCard(
          padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _MealImage(url: analysis.imageUrl)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Chip(
                    label: analysis.category,
                    background: AppColors.surfaceContainer,
                    foreground: AppColors.onSurfaceVariant,
                  ),
                  _Chip(
                    label: analysis.tag,
                    background: AppColors.secondaryContainer,
                    foreground: AppColors.onSecondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                analysis.name,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                analysis.description,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      icon: Icons.local_fire_department_outlined,
                      top: '${analysis.calories}',
                      bottom: 'سعرة حرارية',
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      icon: Icons.schedule_rounded,
                      top: 'تم التحليل منذ',
                      bottom: analysis.analyzedAgo,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: 0,
          start: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(16),
                bottomEnd: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ثقة الذكاء الاصطناعي ${analysis.confidencePercent}%',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_outlined,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MealImage extends StatelessWidget {
  const _MealImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: AppColors.softMint,
      child: const Icon(
        Icons.ramen_dining_rounded,
        color: AppColors.primary,
        size: 44,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 110,
        height: 110,
        child: url == null
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.top, required this.bottom});

  final IconData icon;
  final String top;
  final String bottom;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                top,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                bottom,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


/// كارت الماكروز: بروتين / كربوهيدرات / دهون مع أشرطة نسب.
class AnalysisMacrosCard extends StatelessWidget {
  const AnalysisMacrosCard({required this.analysis, super.key});

  final MealAnalysis analysis;

  String _g(double v) =>
      v == v.roundToDouble() ? '${v.round()} جم' : '${v.toStringAsFixed(1)} جم';

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'العناصر الغذائية الكبرى (الماكروز)',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Text(
                'إجمالي ${_g(analysis.totalGrams)}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MacroRow(
            name: 'البروتين النباتي',
            grams: _g(analysis.proteinG),
            percent: analysis.proteinPercent,
            color: AppColors.primary,
          ),
          const SizedBox(height: 14),
          _MacroRow(
            name: 'الكربوهيدرات المعقدة',
            grams: _g(analysis.carbsG),
            percent: analysis.carbsPercent,
            color: AppColors.tertiaryContainer,
          ),
          const SizedBox(height: 14),
          _MacroRow(
            name: 'الدهون الصحية',
            grams: _g(analysis.fatG),
            percent: analysis.fatPercent,
            color: AppColors.deepGreen,
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.name,
    required this.grams,
    required this.percent,
    required this.color,
  });

  final String name;
  final String grams;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),
            ),
            Text(
              grams,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$percent%',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0).toDouble(),
            minHeight: 8,
            backgroundColor: AppColors.surfaceContainer,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}


/// كارت المغذيات الدقيقة: شبكة من عمودين، والعنصر اللي ليه badge ياخد عرض كامل.
class AnalysisMicrosCard extends StatelessWidget {
  const AnalysisMicrosCard({required this.micros, super.key});

  final List<MicroNutrient> micros;

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'المغذيات الدقيقة والمصادر',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final half = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final m in micros)
                    SizedBox(
                      width: m.badge != null ? constraints.maxWidth : half,
                      child: _MicroTile(item: m),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MicroTile extends StatelessWidget {
  const _MicroTile({required this.item});

  final MicroNutrient item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(item.icon, color: AppColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.note,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (item.badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.badge!,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}


/// الكارت الأخضر: التقييم الصحي للوجبة.
class AnalysisHealthCard extends StatelessWidget {
  const AnalysisHealthCard({
    required this.title,
    required this.text,
    super.key,
  });

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0x33FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.thumb_up_alt_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    height: 1.7,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// كارت تنبيهات الحساسية والمكونات.
class AnalysisAllergyCard extends StatelessWidget {
  const AnalysisAllergyCard({required this.notes, super.key});

  final List<AllergyNote> notes;

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تنبيهات الحساسية والمكونات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final n in notes) _NoteChip(note: n)],
          ),
        ],
      ),
    );
  }
}

class _NoteChip extends StatelessWidget {
  const _NoteChip({required this.note});

  final AllergyNote note;

  IconData get _icon => switch (note.level) {
        AllergyLevel.safe => Icons.check_circle_outline_rounded,
        AllergyLevel.warning => Icons.warning_amber_rounded,
        AllergyLevel.info => Icons.info_outline_rounded,
      };

  Color get _color => switch (note.level) {
        AllergyLevel.safe => AppColors.primary,
        AllergyLevel.warning => AppColors.orange,
        AllergyLevel.info => AppColors.outline,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              note.text,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(_icon, color: _color, size: 18),
        ],
      ),
    );
  }
}


/// كارت اقتراحات بدائل ذكية لتخفيض السعرات.
class AnalysisSuggestionsCard extends StatelessWidget {
  const AnalysisSuggestionsCard({required this.suggestions, super.key});

  final List<CalorieSuggestion> suggestions;

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'اقتراحات بدائل ذكية لتخفيض السعرات',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Icon(Icons.auto_awesome_outlined, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < suggestions.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _SuggestionTile(item: suggestions[i]),
          ],
        ],
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.item});

  final CalorieSuggestion item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.softMint,
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        item.delta,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// زرارين تحت: حفظ في سجل الطعام | تعديل الحصص
class AnalysisBottomActions extends StatelessWidget {
  const AnalysisBottomActions({
    required this.onSave,
    required this.onEditPortions,
    super.key,
  });

  final VoidCallback onSave;
  final VoidCallback onEditPortions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.bookmark_add_outlined,
            label: 'حفظ في سجل الطعام',
            background: AppColors.primary,
            foreground: Colors.white,
            onTap: onSave,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.edit_outlined,
            label: 'تعديل الحصص',
            background: AppColors.surfaceContainer,
            foreground: AppColors.onSurface,
            onTap: onEditPortions,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: foreground, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// شاشة "تفاصيل التحليل المتقدم".
class MealAnalysisDetailsView extends StatelessWidget {
  const MealAnalysisDetailsView({
    super.key,
    this.mealName = 'طبق كشري مصري متوسط',
  });

  final String mealName;

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: const TextStyle(fontFamily: 'Cairo')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO(AI): استبدل السطر ده بنتيجة التحليل الحقيقية من الـ API.
    final analysis = MealAnalysisSamples.koshary(name: mealName);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HomeAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TitleRow(
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(RouteNames.home);
                  }
                },
                onShare: () => _toast(context, 'المشاركة قريباً'),
              ),
              const SizedBox(height: 16),
              AnalysisHeroCard(analysis: analysis),
              const SizedBox(height: 16),
              AnalysisMacrosCard(analysis: analysis),
              const SizedBox(height: 16),
              AnalysisMicrosCard(micros: analysis.micros),
              const SizedBox(height: 16),
              AnalysisHealthCard(
                title: analysis.healthTitle,
                text: analysis.healthText,
              ),
              const SizedBox(height: 16),
              AnalysisAllergyCard(notes: analysis.allergies),
              const SizedBox(height: 16),
              AnalysisSuggestionsCard(suggestions: analysis.suggestions),
              const SizedBox(height: 20),
              AnalysisBottomActions(
                onSave: () {
                  _toast(context, 'تم حفظ الوجبة في سجلك!');
                  context.go(RouteNames.home);
                },
                onEditPortions: () => _toast(context, 'تعديل الحصص قريباً'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const _DetailsBottomNav(currentIndex: 1),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.onBack, required this.onShare});

  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundIcon(icon: Icons.arrow_forward_rounded, onTap: onBack),
        const Expanded(
          child: Text(
            'تفاصيل التحليل المتقدم',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ),
        _RoundIcon(icon: Icons.share_outlined, onTap: onShare),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.onSurface, size: 22),
        ),
      ),
    );
  }
}
