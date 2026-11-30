import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:googleai_dart/googleai_dart.dart';

import '../../domain/models/ai_assistant_event.dart';
import '../../domain/models/ai_assistant_message.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import 'ai_assistant_state.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  AiAssistantCubit(this._repository)
    : super(AiAssistantState(unavailableReason: _repository.unavailableReason));

  final AiAssistantRepository _repository;
  StreamIterator<AiAssistantEvent>? _activeEvents;
  bool _isClosing = false;

  Future<void> sendMessage(String text) =>
      _run(_repository.sendMessage(text), userMessage: text.trim());

  Future<void> confirmMeal() => _run(_repository.confirmPendingMeal());

  Future<void> cancelMeal() => _run(_repository.cancelPendingMeal());

  Future<void> _run(
    Stream<AiAssistantEvent> events, {
    String? userMessage,
  }) async {
    if (!_canEmit || state.unavailableReason != null || state.isBusy) return;
    final messages = List<AiAssistantMessage>.of(state.messages);
    if (userMessage != null) {
      messages.add(
        AiAssistantMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: userMessage,
          isUser: true,
        ),
      );
    }
    final assistantId = DateTime.now().microsecondsSinceEpoch.toString();
    messages.add(AiAssistantMessage(id: assistantId, text: '', isUser: false));
    _emitIfOpen(
      state.copyWith(
        messages: messages,
        status: AiAssistantStatus.loading,
        clearError: true,
      ),
    );

    final eventIterator = StreamIterator<AiAssistantEvent>(events);
    _activeEvents = eventIterator;
    try {
      while (_canEmit && await eventIterator.moveNext()) {
        if (!_canEmit) return;
        final event = eventIterator.current;
        if (event is AiAssistantTextDelta) {
          final updated = List<AiAssistantMessage>.of(state.messages);
          final index = updated.indexWhere(
            (message) => message.id == assistantId,
          );
          if (index >= 0) {
            updated[index] = updated[index].copyWith(
              text: updated[index].text + event.text,
            );
            _emitIfOpen(
              state.copyWith(
                messages: updated,
                status: AiAssistantStatus.streaming,
              ),
            );
          }
        } else if (event is AiAssistantMealProposal) {
          _emitIfOpen(state.copyWith(pendingMeal: event.meal));
        } else if (event is AiAssistantNotice) {
          _appendAssistantMessage(
            event.message,
            clearPendingMeal: event.clearPendingMeal,
          );
        }
      }
      if (!_canEmit) return;
      final visibleMessages = state.messages
          .where((message) => message.text.isNotEmpty)
          .toList();
      _emitIfOpen(
        state.copyWith(
          messages: visibleMessages,
          status: AiAssistantStatus.ready,
          clearError: true,
        ),
      );
    } catch (error, stackTrace) {
      if (!_canEmit) return;
      if (kDebugMode) {
        debugPrint(
          '[AI Assistant] cubit catch reached: exceptionType=${error.runtimeType}; '
          'message=${_sanitizeDiagnostic(error.toString())}',
        );
        debugPrint(
          '[AI Assistant] stackTrace=${_sanitizeDiagnostic(stackTrace.toString())}',
        );
      }
      final visibleMessages = state.messages
          .where((message) => message.text.isNotEmpty)
          .toList();
      _emitIfOpen(
        state.copyWith(
          messages: visibleMessages,
          status: AiAssistantStatus.error,
          errorMessage: _errorMessage(error),
        ),
      );
    } finally {
      if (identical(_activeEvents, eventIterator)) {
        _activeEvents = null;
        await eventIterator.cancel();
      }
    }
  }

  void _appendAssistantMessage(String text, {bool clearPendingMeal = false}) {
    final messages = List<AiAssistantMessage>.of(state.messages)
      ..add(
        AiAssistantMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          isUser: false,
        ),
      );
    _emitIfOpen(
      state.copyWith(messages: messages, clearPendingMeal: clearPendingMeal),
    );
  }

  bool get _canEmit => !_isClosing && !isClosed;

  void _emitIfOpen(AiAssistantState nextState) {
    if (_canEmit) emit(nextState);
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    final activeEvents = _activeEvents;
    _activeEvents = null;
    await activeEvents?.cancel();
    return super.close();
  }

  static String _errorMessage(Object error) {
    if (error is ApiException && error.statusCode == 404) {
      return 'موديل الذكاء الاصطناعي المحدد غير متاح. حدّث GEMINI_MODEL ثم أعد تشغيل التطبيق.';
    }
    if (error is ApiException &&
        (error.statusCode == 401 || error.statusCode == 403)) {
      return 'مفتاح Gemini غير صالح أو غير مصرّح به. تحقق من GEMINI_API_KEY.';
    }
    if (error is ApiException && error.statusCode == 503) {
      return 'خدمة المساعد مشغولة مؤقتًا. حاول مرة أخرى بعد قليل.';
    }
    if (error is StateError || error is ArgumentError) {
      return error
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('Invalid argument(s): ', '');
    }
    return 'تعذر الاتصال بالمساعد. تحقق من الإنترنت أو حاول مرة أخرى.';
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
}
