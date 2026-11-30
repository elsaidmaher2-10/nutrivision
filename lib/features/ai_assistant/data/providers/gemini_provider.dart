import 'package:flutter/foundation.dart';
import 'package:googleai_dart/googleai_dart.dart';

class GeminiProvider {
  GeminiProvider({
    String apiKey = const String.fromEnvironment('GEMINI_API_KEY'),
    String model = const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-3.1-flash-lite',
    ),
  }) : _apiKey = apiKey.trim(),
       model = model.trim();

  final String _apiKey;
  final String model;

  bool get isConfigured => _apiKey.isNotEmpty && model.isNotEmpty;

  Stream<GenerateContentResponse> streamContent({
    required List<Content> contents,
    required List<Tool> tools,
  }) async* {
    if (!isConfigured) {
      throw StateError(
        'Gemini is not configured. Configure GEMINI_API_KEY and GEMINI_MODEL in env.json.',
      );
    }

    if (kDebugMode) {
      debugPrint(
        '[Gemini] configuration: apiKeyConfigured=${_apiKey.isNotEmpty}; '
        'apiKeyPlaceholder=${_apiKey == 'YOUR_GEMINI_API_KEY'}; '
        'modelConfigured=${model.isNotEmpty}; model=$model',
      );
      debugPrint(
        '[Gemini] request starting: model=$model; '
        'contentCount=${contents.length}; toolCount=${tools.length}',
      );
    }

    final client = GoogleAIClient(
      config: GoogleAIConfig.googleAI(
        authProvider: ApiKeyProvider(_apiKey, placement: AuthPlacement.header),
      ),
    );
    var receivedApiResponse = false;
    var receivedFirstResponse = false;
    try {
      if (kDebugMode) {
        debugPrint('[Gemini] stream subscription opened');
      }
      await for (final response in client.models.streamGenerateContent(
        model: model,
        request: GenerateContentRequest(
          contents: contents,
          tools: tools,
          systemInstruction: Content(
            parts: const [
              TextPart(
                'أنت مساعد NutriVision للتغذية. أجب بلغة المستخدم وبأسلوب واضح. '
                'استخدم الأدوات للحصول على بيانات الملف الشخصي والوجبات؛ لا '
                'تخمنها ولا تدّع الاطلاع عليها دون استدعاء الأداة. لا تعرض '
                'قيماً غذائية لبدائل الطعام كحقائق مؤكدة ما لم توفرها الأداة. '
                'عند اقتراح تسجيل وجبة، استدعِ logMeal مع جميع القيم الغذائية '
                'ونوع الوجبة، ولا تقل إنها سُجلت حتى يؤكد المستخدم ويحفظها التطبيق. '
                'الملف الغذائي ليس نصيحة طبية.',
              ),
            ],
          ),
        ),
      )) {
        receivedApiResponse = true;
        if (!receivedFirstResponse && kDebugMode) {
          receivedFirstResponse = true;
          debugPrint('[Gemini] first response chunk received');
        }
        yield response;
      }
      if (kDebugMode) {
        debugPrint('[Gemini] stream completed');
      }
    } catch (error, stackTrace) {
      if (kDebugMode) {
        final statusCode = error is ApiException ? error.statusCode : null;
        final reachedGeminiApi = receivedApiResponse ||
            (statusCode != null && statusCode > 0);
        final message = error is GoogleAIException
            ? error.message
            : error.toString();
        debugPrint(
          '[Gemini] request failed: exceptionType=${error.runtimeType}; '
          'httpStatus=${statusCode ?? 'unavailable'}; '
          'reachedGeminiApi=$reachedGeminiApi; '
          'message=${_sanitizeDiagnostic(message)}',
        );
        debugPrint('[Gemini] stackTrace=${_sanitizeDiagnostic(stackTrace.toString())}');
      }
      rethrow;
    } finally {
      client.close();
    }
  }

  String _sanitizeDiagnostic(String message) {
    final sanitized = message
        .replaceAll(_apiKey, '[REDACTED]')
        .replaceAllMapped(
          RegExp(
            r'(AIza[0-9A-Za-z_-]{10,}|(?:api[_ -]?key|authorization|x-goog-api-key)\s*[:=]\s*)[^\s,;]+',
            caseSensitive: false,
          ),
          (match) => '[REDACTED]',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return sanitized.length > 1200
        ? sanitized.substring(0, 1200)
        : sanitized;
  }
}
