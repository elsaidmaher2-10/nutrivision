import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import 'alternative_card.dart';

class HealthyAlternativesSection extends StatelessWidget {
  const HealthyAlternativesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Section header (RTL: Title on RIGHT, "عرض الكل" on LEFT)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'بدائل صحية ذكية',
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(RouteNames.alternatives),
              child: Text(
                'عرض الكل',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Alternative Card 1: البطاطس المقلية → بطاطس مخبوزة
        const AlternativeCard(
          beforeImagePath: 'assets/images/discover/alt-card1-before.png',
          afterImagePath: 'assets/images/discover/alt-card1-after.png',
          beforeName: 'البطاطس المقلية',
          afterName: 'بطاطس مخبوزة',
          beforeCalories: 220,
          afterCalories: 110,
          savedCalories: 110,
          tip:
              '💡 نصيحة: استخدم القليل من زيت الزيتون والبابريكا للحصول على قرمشة مثالية بدون قُلي.',
        ),
        const SizedBox(height: 16),

        // ── Alternative Card 2: الأرز الأبيض بالشعرية → أرز الكينوا الذهبي
        const AlternativeCard(
          beforeImagePath: 'assets/images/discover/alt-card2-before.png',
          afterImagePath: 'assets/images/discover/alt-card2-after.png',
          beforeName: 'الأرز الأبيض بالشعرية',
          afterName: 'أرز الكينوا الذهبي',
          beforeCalories: 250,
          afterCalories: 70,
          savedCalories: 180,
          tip:
              '💡 نصيحة: الكينوا غنية بالبروتين الكامل وتمنحك شعوراً أطول بالشبع.',
        ),
      ],
    );
  }
}
