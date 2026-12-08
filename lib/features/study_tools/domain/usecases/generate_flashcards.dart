import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';

class GenerateFlashcards {
  const GenerateFlashcards(this._repository);

  final StudyAiRepository _repository;

  Future<List<Flashcard>> call(Note note) =>
      _repository.generateFlashcards(note);
}
