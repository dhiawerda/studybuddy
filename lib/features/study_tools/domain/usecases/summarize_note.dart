import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';

/// Generates the summary and saves it on the note (AC3).
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  /// Returns the saved summary: one bullet point per line.
  Future<String> call(Note note) async {
    final bullets = await _ai.summarize(note);
    final summary = bullets.map((bullet) => '• $bullet').join('\n');
    await _notes.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
