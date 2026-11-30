part of '../meal_analysis_details_view.dart';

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
