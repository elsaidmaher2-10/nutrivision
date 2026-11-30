import 'package:equatable/equatable.dart';

import '../../../../core/models/meal_entry.dart';
import '../../domain/models/ai_assistant_message.dart';

enum AiAssistantStatus { ready, loading, streaming, error }

class AiAssistantState extends Equatable {
  const AiAssistantState({
    this.messages = const [],
    this.pendingMeal,
    this.status = AiAssistantStatus.ready,
    this.unavailableReason,
    this.errorMessage,
  });

  final List<AiAssistantMessage> messages;
  final MealEntry? pendingMeal;
  final AiAssistantStatus status;
  final String? unavailableReason;
  final String? errorMessage;

  bool get isBusy =>
      status == AiAssistantStatus.loading ||
      status == AiAssistantStatus.streaming;

  AiAssistantState copyWith({
    List<AiAssistantMessage>? messages,
    MealEntry? pendingMeal,
    bool clearPendingMeal = false,
    AiAssistantStatus? status,
    String? unavailableReason,
    String? errorMessage,
    bool clearError = false,
  }) => AiAssistantState(
    messages: messages ?? this.messages,
    pendingMeal: clearPendingMeal ? null : pendingMeal ?? this.pendingMeal,
    status: status ?? this.status,
    unavailableReason: unavailableReason ?? this.unavailableReason,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    messages,
    pendingMeal,
    status,
    unavailableReason,
    errorMessage,
  ];
}
