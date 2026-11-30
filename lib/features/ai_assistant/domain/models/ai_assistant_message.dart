import 'package:equatable/equatable.dart';

class AiAssistantMessage extends Equatable {
  const AiAssistantMessage({
    required this.id,
    required this.text,
    required this.isUser,
  });

  final String id;
  final String text;
  final bool isUser;

  AiAssistantMessage copyWith({String? text}) =>
      AiAssistantMessage(id: id, text: text ?? this.text, isUser: isUser);

  @override
  List<Object?> get props => [id, text, isUser];
}
