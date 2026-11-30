part of '../meal_scanner_view.dart';

extension _ScannerCameraLifecycle on _MealScannerViewStateBase {
  Future<void> _startCamera() async {
    _initializing = true;
    _error = null;
    _refresh();
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException(
          'CameraNotFound',
          'No cameras available on this device.',
        );
      }
      final description = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        description,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      await controller.setFlashMode(_flash ? FlashMode.torch : FlashMode.off);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _camera = controller;
      _initializing = false;
      _refresh();
    } on CameraException catch (error) {
      _initializing = false;
      _error = _cameraErrorMessage(error);
      _refresh();
    } catch (error, stackTrace) {
      debugPrint('[Scanner] camera init failed: $error\n$stackTrace');
      _initializing = false;
      _error = 'تعذّر تشغيل الكاميرا. حاول مرة أخرى.';
      _refresh();
    }
  }

  Future<void> _toggleFlash() async {
    final next = !_flash;
    _flash = next;
    _refresh();
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return;
    try {
      await camera.setFlashMode(next ? FlashMode.torch : FlashMode.off);
    } on Object catch (error) {
      debugPrint('[Scanner] flash toggle failed: $error');
    }
  }

  Future<void> _stopCamera() async {
    final camera = _camera;
    _camera = null;
    if (camera != null) {
      await camera.dispose();
    }
    _refresh();
  }
}
