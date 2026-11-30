import 'dart:convert';

import 'package:googleai_dart/googleai_dart.dart';

import '../../domain/models/meal_analysis.dart';

part 'parts/meal_analyzer_parsing.dart';
part 'parts/meal_analyzer_prompt.dart';
part 'parts/meal_analyzer_schema.dart';

class MealImageAnalyzer {
  MealImageAnalyzer({
    String apiKey = const String.fromEnvironment('GEMINI_API_KEY'),
    String model = const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-3.1-flash-lite',
    ),
  }) : _apiKey = apiKey.trim(),
       _model = model.trim();

  final String _apiKey;
  final String _model;

  bool get isConfigured => _apiKey.isNotEmpty && _model.isNotEmpty;

  Future<MealAnalysis> analyzeImage(
    List<int> bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    if (!isConfigured) {
      throw StateError(
        'خدمة التحليل غير مهيأة. أضف مفتاح Gemini إلى إعدادات التطبيق.',
      );
    }
    if (bytes.isEmpty) {
      throw ArgumentError('لم يتم استلام صورة صالحة للتحليل.');
    }

    final client = GoogleAIClient(
      config: GoogleAIConfig.googleAI(
        authProvider: ApiKeyProvider(_apiKey, placement: AuthPlacement.header),
      ),
    );
    try {
      final response = await client.models.generateContent(
        model: _model,
        request: GenerateContentRequest(
          contents: [
            Content.fromParts([Part.bytes(bytes, mimeType), _prompt]),
          ],
          systemInstruction: const Content(
            parts: [
              TextPart(
                'أنت خبير تغذية في تطبيق NutriVision. حلّل صورة الوجبة بدقة '
                'وأعد تقديرات واقعية للسعرات والماكروز والعناصر الدقيقة. '
                'اكتب كل النصوص باللغة العربية. لا تدّعي دقة مطلقة؛ فهذه '
                'تقديرات بصرية تقريبية وليست نصيحة طبية.',
              ),
            ],
          ),
          generationConfig: const GenerationConfig(
            temperature: 0.2,
            responseMimeType: 'application/json',
            responseSchema: _responseSchema,
          ),
        ),
      );

      final text = _extractText(response);
      if (text.isEmpty) {
        throw StateError('لم يُرجع التحليل نتيجة. جرّب صورة أوضح للوجبة.');
      }
      final decoded = jsonDecode(_stripCodeFence(text));
      if (decoded is! Map) {
        throw StateError('تعذّر قراءة نتيجة التحليل. جرّب مرة أخرى.');
      }
      return MealAnalysis.fromAiJson(Map<String, dynamic>.from(decoded));
    } finally {
      client.close();
    }
  }
}
