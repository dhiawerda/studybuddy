import '../../../../core/error/failure.dart';
import '../repositories/notes_repository.dart';
import '../validators/note_validators.dart';

class UpdateNote {
  const UpdateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final error =
        NoteValidators.title(title) ?? NoteValidators.content(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.updateNote(
      subjectId: subjectId,
      noteId: noteId,
      title: title.trim(),
      content: content,
    );
  }
}
