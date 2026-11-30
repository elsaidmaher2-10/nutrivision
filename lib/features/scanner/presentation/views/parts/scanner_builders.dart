part of '../meal_scanner_view.dart';

extension _ScannerBuilders on _MealScannerViewStateBase {
  Widget _buildScanner(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            ScannerTopBar(
              flashOn: _flash,
              onToggleFlash: _toggleFlash,
              onClose: () => context.pop(),
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildCameraLayer(),
                  Center(
                    child: AnimatedBuilder(
                      animation: _scanController,
                      builder: (context, child) => ScannerFrameOverlay(
                        scanProgress: _scanController.value,
                      ),
                    ),
                  ),
                  if (_error != null) _buildErrorOverlay(),
                ],
              ),
            ),
            ScannerControls(
              onCapture: _capture,
              isAnalyzing: _analyzing,
              onPickFromGallery: _pickFromGallery,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraLayer() {
    final camera = _camera;
    if (camera != null && camera.value.isInitialized) {
      final previewSize = camera.value.previewSize;
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: previewSize?.height ?? 1,
              height: previewSize?.width ?? 1,
              child: CameraPreview(camera),
            ),
          ),
        ),
      );
    }
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: _initializing
          ? const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 12),
                Text(
                  'جارٍ تشغيل الكاميرا...',
                  style: TextStyle(fontFamily: 'Cairo', color: Colors.white70),
                ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}
