part of '../meal_analysis_details_view.dart';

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
