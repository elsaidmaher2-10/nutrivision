part of '../meal_scanner_view.dart';

extension _ScannerCapture on _MealScannerViewStateBase {
  Future<void> _capture() async {
    final camera = _camera;
    if (_analyzing || camera == null || !camera.value.isInitialized) return;
    _analyzing = true;
    _refresh();
    try {
      final shot = await camera.takePicture();
      final bytes = await shot.readAsBytes();
      if (!mounted) return;
      await _stopCamera();
      if (!mounted) return;
      await context.push(RouteNames.mealDetails, extra: bytes);
      if (mounted) _startCamera();
    } on Object catch (error, stackTrace) {
      debugPrint('[Scanner] capture failed: $error\n$stackTrace');
      if (mounted) _showMessage('تعذّر التقاط الصورة. حاول مرة أخرى.');
    } finally {
      _analyzing = false;
      _refresh();
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      context.push(RouteNames.mealDetails, extra: bytes);
    } on Object catch (error, stackTrace) {
      debugPrint('[Scanner] gallery failed: $error\n$stackTrace');
      if (mounted) _showMessage('تعذّر فتح معرض الصور.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
      ),
    );
  }
}
