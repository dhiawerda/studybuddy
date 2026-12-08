import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../study_ai_parser.dart';
import '../study_ai_prompts.dart';

/// Gemini through Firebase AI Logic (Gemini Developer API). The model comes
/// from `AiConfig.model` (see `core/di/injection.dart`).
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._model);

  final GenerativeModel _model;

  static const String _busy = 'AI is busy right now. Try again later.';

  @override
  Future<List<String>> summarize(Note note) async => StudyAiParser.summary(
    await _generate(StudyAiPrompts.summary, StudyAiPrompts.summarySchema, note),
  );

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async =>
      StudyAiParser.quiz(
        await _generate(StudyAiPrompts.quiz, StudyAiPrompts.quizSchema, note),
      );

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async =>
      StudyAiParser.flashcards(
        await _generate(
          StudyAiPrompts.flashcards,
          StudyAiPrompts.flashcardsSchema,
          note,
        ),
      );

  /// Sends the task with the note's title and content only (AC12) and
  /// returns the raw JSON text.
  Future<String?> _generate(String task, Schema schema, Note note) async {
    try {
      final response = await _model.generateContent(
        [Content.text(StudyAiPrompts.withNote(task, note.title, note.content))],
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: schema,
        ),
      );
      return response.text;
    } on QuotaExceeded {
      throw const AiFailure(_busy);
    } on ServerException {
      throw const AiFailure(_busy);
    } on Exception {
      // FirebaseAIException (App Check not set up, blocked answer…), no
      // connection…: never crash. A programming Error is not caught, so a
      // bug doesn't hide behind "AI couldn't generate this".
      throw const AiFailure(StudyAiParser.invalidMessage);
    }
  }
}
