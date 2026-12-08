import '../entities/subject.dart';

abstract interface class SubjectsRepository {
  /// The user's subjects, sorted by `createdAt` ascending (live).
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String id, required String name});

  /// Deletes the subject's notes (in batches), then the subject.
  Future<void> deleteSubject(String id);

  /// Number of notes in the subject, for the delete confirmation (AC5).
  /// Not in the spec's method list: added on purpose, see spec § 6 note.
  Future<int> countNotes(String subjectId);
}
