import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Figma: "Alternative Card 1 / 2" — Before/After food comparison card
class AlternativeCard extends StatelessWidget {
  const AlternativeCard({
    required this.beforeImagePath,
    required this.afterImagePath,
    required this.beforeName,
    required this.afterName,
    required this.beforeCalories,
    required this.afterCalories,
    required this.savedCalories,
    required this.tip,
    super.key,
  });

  final String beforeImagePath;
  final String afterImagePath;
  final String beforeName;
  final String afterName;
  final int beforeCalories;
  final int afterCalories;
  final int savedCalories;
  final String tip;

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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Before / After comparison row
            Stack(
              clipBehavior: Clip.none,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Before (RIGHT in RTL — first child)
                      Expanded(
                        child: _ImageSide(
                          imagePath: beforeImagePath,
                          name: beforeName,
                          calories: beforeCalories,
                          backgroundColor: const Color(0xFFFFF5F5),
                          calorieColor: const Color(0xFFD32F2F),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // After (LEFT in RTL — second child)
                      Expanded(
                        child: _ImageSide(
                          imagePath: afterImagePath,
                          name: afterName,
                          calories: afterCalories,
                          backgroundColor: AppColors.surfaceContainerLow,
                          calorieColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Savings badge — top-LEFT corner over the After card
                Positioned(
                  top: -6,
                  left: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.trending_down_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'وفرت $savedCalories سعرة',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Tip box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                tip,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One side (before or after) of the comparison
class _ImageSide extends StatelessWidget {
  const _ImageSide({
    required this.imagePath,
    required this.name,
    required this.calories,
    required this.backgroundColor,
    required this.calorieColor,
  });

  final String imagePath;
  final String name;
  final int calories;
  final Color backgroundColor;
  final Color calorieColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Food image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              imagePath,
              height: 96,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 96,
                color: AppColors.surfaceContainerLow,
                child: const Icon(Icons.image_not_supported_outlined,
                    color: AppColors.outlineVariant),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Food name (centered)
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),

          // Calories (centered)
          Text(
            '$calories سعرة',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: calorieColor,
            ),
          ),
        ],
      ),
    );
  }
}
