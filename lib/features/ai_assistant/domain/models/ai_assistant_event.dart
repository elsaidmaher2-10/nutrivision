import '../../../../core/models/meal_entry.dart';

sealed class AiAssistantEvent {
  const AiAssistantEvent();
}

final class AiAssistantTextDelta extends AiAssistantEvent {
  const AiAssistantTextDelta(this.text);

  final String text;
}

final class AiAssistantMealProposal extends AiAssistantEvent {
  const AiAssistantMealProposal(this.meal);

  final MealEntry meal;
}

final class AiAssistantNotice extends AiAssistantEvent {
  const AiAssistantNotice(this.message, {this.clearPendingMeal = false});

  final String message;
  final bool clearPendingMeal;
}
