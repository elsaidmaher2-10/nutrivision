part of '../meal_scanner_view.dart';

String _cameraErrorMessage(CameraException error) {
  final code = error.code.toLowerCase();
  if (code.contains('accessdenied') || code.contains('permission')) {
    return 'تم رفض إذن الكاميرا. اسمح للتطبيق باستخدام الكاميرا من الإعدادات.';
  }
  if (code.contains('notfound') || code.contains('nocamera')) {
    return 'لم يتم العثور على كاميرا على هذا الجهاز.';
  }
  return 'تعذّر تشغيل الكاميرا. حاول مرة أخرى.';
}
