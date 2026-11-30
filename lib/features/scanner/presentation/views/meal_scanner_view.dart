import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/scanner_controls.dart';
import '../widgets/scanner_frame_overlay.dart';
import '../widgets/scanner_top_bar.dart';

part 'parts/scanner_builders.dart';
part 'parts/scanner_camera_error.dart';
part 'parts/scanner_camera_lifecycle.dart';
part 'parts/scanner_capture.dart';
part 'parts/scanner_error_overlay.dart';
part 'parts/scanner_state_base.dart';

class MealScannerView extends StatefulWidget {
  const MealScannerView({super.key});

  @override
  State<MealScannerView> createState() => _MealScannerViewState();
}

class _MealScannerViewState extends _MealScannerViewStateBase
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanController.dispose();
    _camera?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _camera = null;
      camera.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera();
    }
  }

  @override
  Widget build(BuildContext context) => _buildScanner(context);
}
