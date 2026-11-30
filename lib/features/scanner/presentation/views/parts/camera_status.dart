part of '../meal_analysis_details_view.dart';

class _CameraStatus extends StatelessWidget {
  const _CameraStatus({
    required this.status,
    required this.error,
    required this.onCapture,
  });

  final MealAnalysisStatus status;
  final String? error;
  final VoidCallback onCapture;

  bool get _isAnalyzing => status == MealAnalysisStatus.analyzing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isAnalyzing)
          const Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'جارٍ تحليل الصورة...',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          )
        else
          NutriButton(
            label: 'التقاط صورة الوجبة',
            onPressed: onCapture,
            icon: Icons.camera_alt_outlined,
          ),
        if (status == MealAnalysisStatus.success && !_isAnalyzing) ...[
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              SizedBox(width: 6),
              Text(
                'تم تحليل صورتك بنجاح',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
        if (error != null && !_isAnalyzing) ...[
          const SizedBox(height: 10),
          Text(
            error!,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.orange,
            ),
          ),
        ],
      ],
    );
  }
}
