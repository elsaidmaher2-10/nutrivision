import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'recipe_card.dart';

class AiRecipesSection extends StatelessWidget {
  const AiRecipesSection({super.key});

  @override
  Widget build(BuildContext context) {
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
        const RecipeCard(
          imagePath: 'assets/images/discover/recipe-card-1-bg.png',
          rating: 4.9,
          category: 'صحي ومبتكر',
          categoryColor: AppColors.primary,
          name: 'مسقعة صحية بالفرن',
          durationMinutes: 25,
          calories: 320,
          proteinGrams: 24,
          isExpanded: true,
          ingredients: [
            'باذنجان مشوي',
            'لحم مفروم أهزل',
            'صوص طماطم طبيعي',
            'ثوم وبصل',
          ],
        ),
        const SizedBox(height: 16),

        // ── Recipe Card 2 — شوربة عدس خفيفة (collapsed state)
        const RecipeCard(
          imagePath: 'assets/images/discover/recipe-card-2-bg.png',
          rating: 4.8,
          category: 'تقليدي محسن',
          categoryColor: AppColors.primary,
          name: 'شوربة عدس خفيفة',
          durationMinutes: 20,
          calories: 210,
          proteinGrams: 14,
          isExpanded: false,
          ingredients: [],
        ),
      ],
    );
  }
}
