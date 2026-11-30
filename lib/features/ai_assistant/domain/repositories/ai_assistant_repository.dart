import '../models/ai_assistant_event.dart';

abstract class AiAssistantRepository {
  String? get unavailableReason;
  Stream<AiAssistantEvent> sendMessage(String text);
  Stream<AiAssistantEvent> confirmPendingMeal();
  Stream<AiAssistantEvent> cancelPendingMeal();
}
