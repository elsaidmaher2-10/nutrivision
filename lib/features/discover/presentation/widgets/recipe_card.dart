import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Figma: "Recipe Card 1 / 2" — AI-generated recipe card
/// Supports expanded (ingredients visible) and collapsed (just stats + CTA) states.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    required this.imagePath,
    required this.rating,
    required this.category,
    required this.categoryColor,
    required this.name,
    required this.durationMinutes,
    required this.calories,
    required this.proteinGrams,
    required this.isExpanded,
    required this.ingredients,
    super.key,
  });

  final String imagePath;
  final double rating;
  final String category;
  final Color categoryColor;
  final String name;
  final int durationMinutes;
  final int calories;
  final int proteinGrams;
  final bool isExpanded;
  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Food photo with gradient overlay
          _RecipeImageHeader(
            imagePath: imagePath,
            rating: rating,
            category: category,
            categoryColor: categoryColor,
            name: name,
          ),

          // ── Card body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Stats bar
                _StatsBar(
                  durationMinutes: durationMinutes,
                  calories: calories,
                  proteinGrams: proteinGrams,
                ),

                // Ingredients (only in expanded state)
                if (isExpanded) ...[
                  const SizedBox(height: 16),
                  _IngredientsPanel(ingredients: ingredients),
                ],

                const SizedBox(height: 16),

                // CTA button
                _CtaButton(isExpanded: isExpanded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────
// Sub-widgets
// ───────────────────────────────────────────────────────────

class _RecipeImageHeader extends StatelessWidget {
  const _RecipeImageHeader({
    required this.imagePath,
    required this.rating,
    required this.category,
    required this.categoryColor,
    required this.name,
  });

  final String imagePath;
  final double rating;
  final String category;
  final Color categoryColor;
  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Food photo
          Image.asset(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.surfaceContainerLow,
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.outlineVariant,
                size: 40,
              ),
            ),
          ),

          // Gradient overlay (bottom-to-top dark scrim)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
                stops: const [0.35, 1.0],
              ),
            ),
          ),

          // Overlay row (RTL): category+name on RIGHT (first child), rating on LEFT (last child)
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Category + name (RTL start = RIGHT)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: categoryColor,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        category,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: const [
                          Shadow(color: Colors.black45, blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Rating badge (RTL end = LEFT)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFD700),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toString(),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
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

class _StatsBar extends StatelessWidget {
  const _StatsBar({
    required this.durationMinutes,
    required this.calories,
    required this.proteinGrams,
  });

  final int durationMinutes;
  final int calories;
  final int proteinGrams;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        // In RTL: first child is RIGHTMOST, last child is LEFTMOST
        children: [
          _StatItem(
            icon: Icons.access_time_rounded,
            label: '$durationMinutes دقيقة',
          ),
          const _VertDivider(),
          _StatItem(
            icon: Icons.local_fire_department_outlined,
            label: '$calories سعرة',
          ),
          const _VertDivider(),
          _StatItem(
            icon: Icons.fitness_center_rounded,
            label: '$proteinGrams' 'ج بروتين',
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // In RTL: Icon first (right), Text second (left)
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  const _VertDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 16,
        color: AppColors.outlineVariant,
      );
}

class _IngredientsPanel extends StatelessWidget {
  const _IngredientsPanel({required this.ingredients});
  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    return Column(
      // In RTL: CrossAxisAlignment.start aligns to the RIGHT
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المكونات الرئيسية:',
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),

        // Ingredient pills wrapped from RIGHT to LEFT in RTL
        Wrap(
          alignment: WrapAlignment.start,
          spacing: 8,
          runSpacing: 8,
          children: ingredients.map((ing) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                ing,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.isExpanded});
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final isPrimary = isExpanded;
    final fgColor = isPrimary ? Colors.white : AppColors.primary;

    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isPrimary ? AppColors.primary : AppColors.surfaceContainerLow,
          foregroundColor: fgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'عرض طريقة التحضير',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
            const SizedBox(width: 8),
            // Always point left (←)
            Icon(
              Icons.west_rounded,
              size: 16,
              color: fgColor,
            ),
          ],
        ),
      ),
    );
  }
}
