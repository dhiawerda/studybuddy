import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';
import '../validators/study_tools_validators.dart';

class GenerateQuiz {
  const GenerateQuiz(this._repository);

  final StudyAiRepository _repository;

  /// Throws `ValidationFailure` for a note that is too short (AC2).
  Future<List<QuizQuestion>> call(Note note) async {
    final error = StudyToolsValidators.noteContent(note.content);
    if (error != null) throw ValidationFailure(error);
    return _repository.generateQuiz(note);
  }
}
