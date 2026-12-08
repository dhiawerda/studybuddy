/// Firebase AI Logic settings. This is the only place a Gemini model name
/// may live (see `.agents/rules/firebase.md`).
abstract final class AiConfig {
  /// Gemini model for all AI study tools (spec F3).
  ///
  /// Chosen by the developer (the teacher left it open) after checking the
  /// Firebase AI Logic models page (https://firebase.google.com/docs/ai-logic/models)
  /// on 2026-12-08: Stable, Gemini Developer API, supports structured output,
  /// no shutdown date listed. Check that page again before changing it.
  static const String model = 'gemini-3.8-flash';

  /// A note needs at least this many characters to use the AI tools.
  static const int minNoteLength = 200;

  /// Number of questions in a generated quiz.
  static const int quizSize = 5;

  /// Number of cards in a generated flashcard deck.
  static const int flashcardCount = 8;
}
