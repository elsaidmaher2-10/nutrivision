part of '../meal_analysis_details_view.dart';

class AnalysisAllergyCard extends StatelessWidget {
  const AnalysisAllergyCard({required this.notes, super.key});

  final List<AllergyNote> notes;

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تنبيهات الحساسية والمكونات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final n in notes) _NoteChip(note: n)],
          ),
        ],
      ),
    );
  }
}

class _NoteChip extends StatelessWidget {
  const _NoteChip({required this.note});

  final AllergyNote note;

  IconData get _icon => switch (note.level) {
    AllergyLevel.safe => Icons.check_circle_outline_rounded,
    AllergyLevel.warning => Icons.warning_amber_rounded,
    AllergyLevel.info => Icons.info_outline_rounded,
  };

  Color get _color => switch (note.level) {
    AllergyLevel.safe => AppColors.primary,
    AllergyLevel.warning => AppColors.orange,
    AllergyLevel.info => AppColors.outline,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              note.text,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(_icon, color: _color, size: 18),
        ],
      ),
    );
  }
}
