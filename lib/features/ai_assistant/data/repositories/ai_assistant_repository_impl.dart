import 'package:flutter/foundation.dart';
import 'package:googleai_dart/googleai_dart.dart';

import '../../../../core/models/meal_entry.dart';
import '../../domain/models/ai_assistant_event.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../providers/gemini_provider.dart';
import '../tools/assistant_tools.dart';

class AiAssistantRepositoryImpl implements AiAssistantRepository {
  AiAssistantRepositoryImpl(this._provider, this._tools);

  final GeminiProvider _provider;
  final AssistantTools _tools;
  final List<Content> _history = [];
  MealEntry? _pendingMeal;
  FunctionCall? _pendingMealCall;
  final List<FunctionResponsePart> _pendingToolResponses = [];
  String? _conversationUserId;

  @override
  String? get unavailableReason {
    if (_tools.currentUserIdOrNull == null) {
      return 'سجّل الدخول لاستخدام المساعد والوصول إلى بياناتك.';
    }
    if (!_provider.isConfigured) {
      return 'المساعد غير مهيأ. أضف مفتاح Gemini المحلي لتشغيله.';
    }
    return null;
  }

  static const _functions = <FunctionDeclaration>[
    FunctionDeclaration(
      name: 'getUserProfile',
      description: 'Read the authenticated user nutrition profile.',
      parameters: Schema(type: SchemaType.object, properties: {}),
    ),
    FunctionDeclaration(
      name: 'getTodayMeals',
      description: 'Read only the authenticated user meals logged today.',
      parameters: Schema(type: SchemaType.object, properties: {}),
    ),
    FunctionDeclaration(
      name: 'logMeal',
      description:
          'Propose a meal for user review. The app will not save it until '
          'the user explicitly confirms.',
      parameters: Schema(
        type: SchemaType.object,
        properties: {
          'meal_name': Schema(type: SchemaType.string),
          'calories': Schema(type: SchemaType.number),
          'meal_type': Schema(
            type: SchemaType.string,
            enumValues: ['breakfast', 'lunch', 'dinner', 'snack'],
          ),
          'protein_g': Schema(type: SchemaType.number),
          'carbs_g': Schema(type: SchemaType.number),
          'fat_g': Schema(type: SchemaType.number),
        },
        required: [
          'meal_name',
          'calories',
          'meal_type',
          'protein_g',
          'carbs_g',
          'fat_g',
        ],
      ),
    ),
    FunctionDeclaration(
      name: 'getHealthyAlternatives',
      description:
          'Prepare goal-aware healthy alternative guidance without '
          'inventing verified nutrition values.',
      parameters: Schema(
        type: SchemaType.object,
        properties: {
          'meal_name': Schema(type: SchemaType.string),
          'calories': Schema(type: SchemaType.number),
          'protein_g': Schema(type: SchemaType.number),
          'carbs_g': Schema(type: SchemaType.number),
          'fat_g': Schema(type: SchemaType.number),
        },
        required: ['meal_name'],
      ),
    ),
  ];

  static const _toolList = <Tool>[Tool(functionDeclarations: _functions)];

  @override
  Stream<AiAssistantEvent> sendMessage(String text) async* {
    try {
      if (_pendingMeal != null) {
        throw StateError('راجع اقتراح تسجيل الوجبة أولاً.');
      }
      final userId = _tools.currentUserId();
      if (_conversationUserId != null && _conversationUserId != userId) {
        throw StateError('تغير الحساب الحالي؛ افتح محادثة جديدة.');
      }
      _conversationUserId = userId;
      final trimmed = text.trim();
      if (trimmed.isEmpty || trimmed.length > 2000) {
        throw ArgumentError('اكتب رسالة من 1 إلى 2000 حرف.');
      }
      _history.add(Content.text(trimmed));
      yield* _generate();
    } catch (error, stackTrace) {
      _logFailure('operation failed', error, stackTrace);
      rethrow;
    }
  }

  @override
  Stream<AiAssistantEvent> confirmPendingMeal() async* {
    final meal = _pendingMeal;
    final call = _pendingMealCall;
    if (meal == null || call == null) {
      throw StateError('لا يوجد اقتراح وجبة بانتظار التأكيد.');
    }

    Map<String, dynamic> response;
    if (_tools.currentUserId() != meal.userId) {
      response = {
        'success': false,
        'error': 'تغير الحساب الحالي؛ لم يتم تسجيل الوجبة.',
      };
    } else {
      final result = await _tools.addMeal(meal);
      response = result.fold(
        (failure) => {'success': false, 'error': failure},
        (_) => {'success': true, 'mealName': meal.name},
      );
    }
    _pendingToolResponses.add(
      FunctionResponsePart(
        FunctionResponse(id: call.id, name: call.name, response: response),
      ),
    );
    _pendingMeal = null;
    _pendingMealCall = null;
    _history.add(Content.user(_takePendingResponses()));
    yield AiAssistantNotice(
      response['success'] == true
          ? 'تم تسجيل ${meal.name} في وجباتك.'
          : 'لم يتم تسجيل الوجبة: ${response['error'] ?? 'حدث خطأ.'}',
      clearPendingMeal: true,
    );
    yield* _generate();
  }

  @override
  Stream<AiAssistantEvent> cancelPendingMeal() async* {
    final call = _pendingMealCall;
    if (_pendingMeal == null || call == null) {
      throw StateError('لا يوجد اقتراح وجبة لإلغائه.');
    }
    _pendingToolResponses.add(
      FunctionResponsePart(
        FunctionResponse(
          id: call.id,
          name: call.name,
          response: const {
            'success': false,
            'cancelled': true,
            'message': 'رفض المستخدم تسجيل الوجبة؛ لم تُحفظ.',
          },
        ),
      ),
    );
    _pendingMeal = null;
    _pendingMealCall = null;
    _history.add(Content.user(_takePendingResponses()));
    yield const AiAssistantNotice(
      'تم إلغاء تسجيل الوجبة ولم تُحفظ.',
      clearPendingMeal: true,
    );
    yield* _generate();
  }

  Stream<AiAssistantEvent> _generate() async* {
    for (var turn = 0; turn < 8; turn++) {
      if (_conversationUserId != _tools.currentUserId()) {
        throw StateError('تغير الحساب الحالي؛ أعد فتح المحادثة.');
      }
      final partsByCandidate = <int, List<Part>>{};
      var receivedText = false;
      await for (final response in _provider.streamContent(
        contents: List.unmodifiable(_history),
        tools: _toolList,
      )) {
        for (final candidate in response.candidates ?? const <Candidate>[]) {
          final parts = candidate.content?.parts ?? const <Part>[];
          final candidateParts = partsByCandidate.putIfAbsent(
            candidate.index ?? 0,
            () => [],
          );
          candidateParts.addAll(parts);
          for (final part in parts) {
            if (part is TextPart &&
                part.thought != true &&
                part.text.isNotEmpty) {
              receivedText = true;
              yield AiAssistantTextDelta(part.text);
            }
          }
        }
      }

      final modelContents = partsByCandidate.values
          .where((parts) => parts.isNotEmpty)
          .map(Content.model)
          .toList();
      if (modelContents.isEmpty) {
        throw StateError('لم يُرجع Gemini استجابة قابلة للعرض.');
      }
      _history.addAll(modelContents);
      final calls = [
        for (final parts in partsByCandidate.values)
          for (final part in parts)
            if (part is FunctionCallPart) part.functionCall,
      ];
      if (calls.isEmpty) {
        if (!receivedText) {
          throw StateError('وصلت استجابة Gemini فارغة.');
        }
        return;
      }

      var mealProposalCreated = false;
      final responses = <FunctionResponsePart>[];
      for (final call in calls) {
        final arguments = call.args ?? const <String, dynamic>{};
        if (kDebugMode) {
          debugPrint('[AI Assistant] tool call received: name=${call.name}');
          debugPrint('[AI Assistant] tool execution started: name=${call.name}');
        }
        try {
          if (call.name == 'logMeal' && !mealProposalCreated) {
            final mealResult = await _tools.prepareMeal(arguments);
            mealResult.fold(
              (error) => responses.add(
                _toolResponse(call, {'success': false, 'error': error}),
              ),
              (meal) {
                _pendingMeal = meal;
                _pendingMealCall = call;
                mealProposalCreated = true;
              },
            );
          } else {
            final result = await _executeReadTool(call.name, arguments);
            responses.add(_toolResponse(call, result));
          }
          if (kDebugMode) {
            debugPrint('[AI Assistant] tool execution completed: name=${call.name}');
          }
        } catch (error, stackTrace) {
          _logFailure('tool execution failed: name=${call.name}', error, stackTrace);
          rethrow;
        }
      }

      if (mealProposalCreated) {
        _pendingToolResponses.addAll(responses);
        yield AiAssistantMealProposal(_pendingMeal!);
        return;
      }
      _history.add(Content.user(responses));
    }
    throw StateError('تجاوز المساعد الحد الأقصى لاستدعاءات الأدوات.');
  }

  Future<Map<String, dynamic>> _executeReadTool(
    String name,
    Map<String, dynamic> arguments,
  ) async {
    try {
      return switch (name) {
        'getUserProfile' => await _tools.getUserProfile(),
        'getTodayMeals' => await _tools.getTodayMeals(),
        'getHealthyAlternatives' => await _tools.getHealthyAlternatives(
          arguments,
        ),
        _ => {'error': 'الأداة المطلوبة غير متاحة.'},
      };
    } on StateError catch (error) {
      _logFailure('tool execution returned state error: name=$name', error, StackTrace.current);
      return {'error': error.message};
    }
  }

  static void _logFailure(String boundary, Object error, StackTrace stackTrace) {
    if (!kDebugMode) return;
    debugPrint(
      '[AI Assistant] $boundary: exceptionType=${error.runtimeType}; '
      'message=${_sanitizeDiagnostic(error.toString())}',
    );
    debugPrint('[AI Assistant] stackTrace=${_sanitizeDiagnostic(stackTrace.toString())}');
  }

  static String _sanitizeDiagnostic(String message) {
    final sanitized = message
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

  static FunctionResponsePart _toolResponse(
    FunctionCall call,
    Map<String, dynamic> response,
  ) => FunctionResponsePart(
    FunctionResponse(id: call.id, name: call.name, response: response),
  );

  List<Part> _takePendingResponses() {
    final responses = List<Part>.of(_pendingToolResponses);
    _pendingToolResponses.clear();
    return responses;
  }
}
