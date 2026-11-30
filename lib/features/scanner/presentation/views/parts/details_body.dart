part of '../meal_analysis_details_view.dart';

class _MealAnalysisDetailsBody extends StatelessWidget {
  const _MealAnalysisDetailsBody();

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: const TextStyle(fontFamily: 'Cairo')),
      ),
    );
  }

  Future<void> _capturePhoto(
    BuildContext context,
    MealAnalysisCubit cubit,
  ) async {
    final picker = ImagePicker();
    try {
      final photo = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (!context.mounted) return;
      await cubit.analyzePhoto(
        bytes,
        mimeType: photo.mimeType ?? 'image/jpeg',
      );
    } on Object catch (error, stackTrace) {
      debugPrint('[MealAnalysis] camera failed: $error\n$stackTrace');
      if (!context.mounted) return;
      _toast(context, _cameraErrorMessage(error));
    }
  }

  static String _cameraErrorMessage(Object error) {
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      if (code.contains('accessdenied') || code.contains('permission')) {
        return 'تم رفض إذن الكاميرا. اسمح للتطبيق باستخدام الكاميرا من الإعدادات.';
      }
      if (code.contains('no_available_camera') ||
          code.contains('notfound') ||
          code.contains('nocamera')) {
        return 'لم يتم العثور على كاميرا على هذا الجهاز.';
      }
    }
    if (error is MissingPluginException) {
      return 'أعد تشغيل التطبيق بالكامل (flutter run) لتفعيل الكاميرا.';
    }
    return 'تعذّر فتح الكاميرا على هذا الجهاز.';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealAnalysisCubit, MealAnalysisState>(
      builder: (context, state) {
        final cubit = context.read<MealAnalysisCubit>();
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: const HomeAppBar(),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: _DetailsContent(
                state: state,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(RouteNames.home);
                  }
                },
                onShare: () => _toast(context, 'المشاركة قريباً'),
                onCapture: () => _capturePhoto(context, cubit),
                onSave: () {
                  _toast(context, 'تم حفظ الوجبة في سجلك!');
                  context.go(RouteNames.home);
                },
                onEditPortions: () => _toast(context, 'تعديل الحصص قريباً'),
              ),
            ),
          ),
          bottomNavigationBar: const _DetailsBottomNav(currentIndex: 1),
        );
      },
    );
  }
}
