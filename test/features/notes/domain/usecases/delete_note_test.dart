import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late DeleteNote deleteNote;

  setUp(() {
    repository = MockNotesRepository();
    deleteNote = DeleteNote(repository);
  });

  test('deletes the note through the repository', () async {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});

    await deleteNote(subjectId: 'sub-1', noteId: 'note-1');

    verify(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
        .called(1);
  });

  test('rethrows a repository Failure', () {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => deleteNote(subjectId: 'sub-1', noteId: 'note-1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
