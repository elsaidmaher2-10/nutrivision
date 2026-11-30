part of '../meal_analysis_details_view.dart';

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
