/// Firebase AI Logic settings. This is the only place a Gemini model name
/// may live (see `.agents/rules/firebase.md`).
abstract final class AiConfig {
  // TODO(student): set the Gemini model name after checking the Firebase AI
  // Logic models page (https://firebase.google.com/docs/ai-logic/models) and
  // confirming it with the teacher. Never copy it from memory or a skill.
  static const String model = 'TODO-set-model';

  /// A note needs at least this many characters to use the AI tools.
  static const int minNoteLength = 200;

  /// Number of questions in a generated quiz.
  static const int quizSize = 5;

  /// Number of cards in a generated flashcard deck.
  static const int flashcardCount = 8;
}
