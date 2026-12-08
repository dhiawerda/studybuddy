/// AI study tools rules from spec F3. Each returns an error message or null.
abstract final class StudyToolsValidators {
  /// AC2: a note needs at least this many characters to use the AI tools.
  /// A domain rule, so it lives here and not in `core/ai/ai_config.dart`
  /// (spec F3 § 6 note).
  static const int minNoteLength = 200;

  /// AC2 hint, also shown under the disabled Generate buttons.
  static const String shortNoteMessage =
      'Write at least $minNoteLength characters to use AI tools';

  /// AC2: [minNoteLength] characters or more (surrounding spaces don't
  /// count).
  static String? noteContent(String content) =>
      content.trim().length < minNoteLength ? shortNoteMessage : null;
}
