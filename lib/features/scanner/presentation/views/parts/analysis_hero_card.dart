part of '../meal_analysis_details_view.dart';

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
          child: _ConfidenceBadge(
            confidencePercent: analysis.confidencePercent,
          ),
        ),
      ],
    );
  }
}
