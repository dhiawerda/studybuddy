import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';
import '../validators/study_tools_validators.dart';

class GenerateFlashcards {
  const GenerateFlashcards(this._repository);

  final StudyAiRepository _repository;

  /// Throws `ValidationFailure` for a note that is too short (AC2).
  Future<List<Flashcard>> call(Note note) async {
    final error = StudyToolsValidators.noteContent(note.content);
    if (error != null) throw ValidationFailure(error);
    return _repository.generateFlashcards(note);
  }
}
