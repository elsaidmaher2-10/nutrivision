part of '../meal_image_analyzer.dart';

String _extractText(GenerateContentResponse response) {
  final buffer = StringBuffer();
  for (final candidate in response.candidates ?? const <Candidate>[]) {
    for (final part in candidate.content?.parts ?? const <Part>[]) {
      if (part is TextPart && part.thought != true) {
        buffer.write(part.text);
      }
    }
  }
  return buffer.toString().trim();
}

String _stripCodeFence(String text) {
  final trimmed = text.trim();
  if (!trimmed.startsWith('```')) return trimmed;
  final firstNewline = trimmed.indexOf('\n');
  final lastFence = trimmed.lastIndexOf('```');
  if (firstNewline < 0 || lastFence <= firstNewline) return trimmed;
  return trimmed.substring(firstNewline + 1, lastFence).trim();
}
