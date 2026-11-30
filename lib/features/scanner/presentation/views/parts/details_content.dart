part of '../meal_analysis_details_view.dart';

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.state,
    required this.onBack,
    required this.onShare,
    required this.onCapture,
    required this.onSave,
    required this.onEditPortions,
  });

  final MealAnalysisState state;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onCapture;
  final VoidCallback onSave;
  final VoidCallback onEditPortions;

  @override
  Widget build(BuildContext context) {
    final analysis = state.analysis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitleRow(onBack: onBack, onShare: onShare),
        const SizedBox(height: 16),
        _CameraAnalysisCard(
          status: state.status,
          error: state.error,
          onCapture: onCapture,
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
          onSave: onSave,
          onEditPortions: onEditPortions,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
