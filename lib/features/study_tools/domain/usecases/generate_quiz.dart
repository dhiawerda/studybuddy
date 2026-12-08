import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';

class GenerateQuiz {
  const GenerateQuiz(this._repository);

  final StudyAiRepository _repository;

  Future<List<QuizQuestion>> call(Note note) => _repository.generateQuiz(note);
}
