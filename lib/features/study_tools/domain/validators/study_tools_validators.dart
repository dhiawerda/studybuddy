import '../../../../core/ai/ai_config.dart';

/// AI study tools rules from spec F3. Each returns an error message or null.
abstract final class StudyToolsValidators {
  /// AC2 hint, also shown under the disabled Generate buttons.
  static const String shortNoteMessage =
      'Write at least ${AiConfig.minNoteLength} characters to use AI tools';

  /// AC2: the AI tools need a note of at least [AiConfig.minNoteLength]
  /// characters (surrounding spaces don't count).
  static String? noteContent(String content) =>
      content.trim().length < AiConfig.minNoteLength ? shortNoteMessage : null;
}
