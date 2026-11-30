part of '../meal_analysis_details_view.dart';

class _ConfidenceBadge extends StatelessWidget {
  const _ConfidenceBadge({required this.confidencePercent});

  final int confidencePercent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(16),
          bottomEnd: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ثقة الذكاء الاصطناعي $confidencePercent%',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.verified_outlined, color: Colors.white, size: 16),
        ],
      ),
    );
  }
}
