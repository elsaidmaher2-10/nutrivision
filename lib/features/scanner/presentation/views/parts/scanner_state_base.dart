part of '../meal_scanner_view.dart';

abstract class _MealScannerViewStateBase extends State<MealScannerView> {
  late final AnimationController _scanController;
  CameraController? _camera;
  bool _flash = false;
  bool _initializing = true;
  bool _analyzing = false;
  String? _error;

  void _refresh() {
    if (mounted) setState(() {});
  }
}
