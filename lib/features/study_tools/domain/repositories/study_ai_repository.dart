import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Gemini study tools. Only the note's title and content are sent (AC12).
/// Every method throws an `AiFailure` when generation fails or the answer
/// is not valid (AC11).
abstract interface class StudyAiRepository {
  /// 3–6 bullet points, one per line, in the note's language (AC3).
  Future<List<String>> summarize(Note note);

  /// Exactly 5 questions, each with 4 options and 1 correct answer (AC6).
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Exactly 8 cards (AC9).
  Future<List<Flashcard>> generateFlashcards(Note note);
}
