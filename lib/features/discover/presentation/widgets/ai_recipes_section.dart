import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/models/ai_recipe.dart';
import 'recipe_card.dart';

class AiRecipesSection extends StatelessWidget {
  const AiRecipesSection({super.key});

  static const List<AiRecipe> _recipes = [
    AiRecipe(
      id: 'moussaka',
      imagePath: 'assets/images/discover/recipe-card-1-bg.png',
      rating: 4.9,
      category: 'صحي ومبتكر',
      categoryColor: AppColors.primary,
      name: 'مسقعة صحية بالفرن',
      durationMinutes: 25,
      calories: 320,
      proteinGrams: 24,
      ingredients: [
        'باذنجان مشوي',
        'لحم مفروم أهزل',
        'صوص طماطم طبيعي',
        'ثوم وبصل',
      ],
      detailedIngredients: [
        '2 حبة باذنجان متوسط مقطّع شرائح',
        '200 جم لحم مفروم قليل الدهن (أهزل)',
        '2 حبة طماطم مبشورة مع ملعقة صغيرة معجون طماطم',
        '1 بصلة متوسطة مفرومة ناعماً',
        '3 فصوص ثوم مهروس',
        '1 ملعقة كبيرة زيت زيتون',
        'نصف ملعقة صغيرة كمون، فلفل أسود، ورشة ملح',
      ],
      steps: [
        'يُسخّن الفرن على درجة حرارة 200 مئوية، وتُرص شرائح الباذنجان على صينية مبطّنة بورق زبدة مع مسحة خفيفة من زيت الزيتون، وتُشوى لمدة 15 دقيقة حتى تتحمر.',
        'في مقلاة غير لاصقة على نار متوسطة، يُشوّح البصل والثوم مع القليل من الماء أو رذاذ الزيت حتى يذبل.',
        'يُضاف اللحم المفروم قليل الدهن ويُقلّب مع الكمون والفلفل الأسود والملح حتى ينضج تماماً.',
        'تُضاف الطماطم المبشورة ومعجون الطماطم وتُترك الصلصة على نار هادئة لمدة 5 دقائق حتى تتسبك.',
        'تُرص طبقة من الباذنجان المشوي في طاجن، ثم طبقة من خليط اللحم والصلصة، وتُكرر الطبقات وتُدخل الفرن لمدة 10 دقائق قبل التقديم ساخنة.',
      ],
    ),
    AiRecipe(
      id: 'lentil_soup',
      imagePath: 'assets/images/discover/recipe-card-2-bg.png',
      rating: 4.8,
      category: 'تقليدي محسن',
      categoryColor: AppColors.primary,
      name: 'شوربة عدس خفيفة',
      durationMinutes: 20,
      calories: 210,
      proteinGrams: 14,
      ingredients: [
        'عدس أصفر',
        'جزر وكوسة',
        'بصل وثوم',
        'كمون وعصير ليمون',
      ],
      detailedIngredients: [
        '1 كوب عدس أصفر مغسول ومصفى',
        '1 حبة جزر متوسطة مقطّعة مكعبات',
        '1 حبة كوسة صغيرة مقطّعة (لإضافة قوام كريمي خفيف)',
        '1 بصلة صغيرة مفرومة و2 فص ثوم',
        '4 أكواب ماء أو مرق خضار قليل الصوديوم',
        '1 ملعقة صغيرة كمون، نصف ملعقة كركم، ورشة ملح',
        'عصير نصف ليمونة وشرائح خبز محمص خفيف للتقديم',
      ],
      steps: [
        'في قدر عميق، يُوضع العدس الأصفر مع الجزر والكوسة والبصل والثوم والماء أو مرق الخضار على نار متوسطة.',
        'تُترك المكونات لتغلي ثم تُخفّض النار وتُغطى لمدة 15 دقيقة حتى ينضج العدس والخضروات تماماً.',
        'يُرفع القدر عن النار ويُخلط المزيج بالخلاط اليدوي حتى يصبح قوامه ناعماً وكريمياً.',
        'يُعاد القدر على نار هادئة ويُضاف الكمون والكركم والملح مع التقليب لمدة دقيقتين.',
        'تُقدّم الشوربة ساخنة مع عصرة ليمون طازجة وبقدونس مفروم.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final moussaka = _recipes[0];
    final lentilSoup = _recipes[1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Section header (RTL: Title + AI spark icon on RIGHT, "المزيد" on LEFT)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'وصفات مقترحة بالذكاء الاصطناعي',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
            Text(
              'المزيد',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Recipe Card 1 — مسقعة صحية بالفرن (expanded state)
        RecipeCard(
          imagePath: moussaka.imagePath,
          rating: moussaka.rating,
          category: moussaka.category,
          categoryColor: moussaka.categoryColor,
          name: moussaka.name,
          durationMinutes: moussaka.durationMinutes,
          calories: moussaka.calories,
          proteinGrams: moussaka.proteinGrams,
          isExpanded: true,
          ingredients: moussaka.ingredients,
          onViewPreparation: () =>
              context.push(RouteNames.recipePreparation, extra: moussaka),
        ),
        const SizedBox(height: 16),

        // ── Recipe Card 2 — شوربة عدس خفيفة (collapsed state)
        RecipeCard(
          imagePath: lentilSoup.imagePath,
          rating: lentilSoup.rating,
          category: lentilSoup.category,
          categoryColor: lentilSoup.categoryColor,
          name: lentilSoup.name,
          durationMinutes: lentilSoup.durationMinutes,
          calories: lentilSoup.calories,
          proteinGrams: lentilSoup.proteinGrams,
          isExpanded: false,
          ingredients: const [],
          onViewPreparation: () =>
              context.push(RouteNames.recipePreparation, extra: lentilSoup),
        ),
      ],
    );
  }
}
