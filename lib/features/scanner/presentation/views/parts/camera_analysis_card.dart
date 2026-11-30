part of '../meal_analysis_details_view.dart';

class _CameraAnalysisCard extends StatelessWidget {
  const _CameraAnalysisCard({
    required this.status,
    required this.error,
    required this.onCapture,
  });

  final MealAnalysisStatus status;
  final String? error;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return NutriCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'حلّل وجبتك بالكاميرا',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'التقط صورة واضحة للوجبة وسنعرض لك السعرات والماكروز '
            'والعناصر الغذائية كاملة.',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          _CameraStatus(status: status, error: error, onCapture: onCapture),
        ],
      ),
    );
  }
}
