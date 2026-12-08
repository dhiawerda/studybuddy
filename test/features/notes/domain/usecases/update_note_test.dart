import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late UpdateNote updateNote;

  setUp(() {
    repository = MockNotesRepository();
    updateNote = UpdateNote(repository);
  });

  Future<void> anyUpdate() => repository.updateNote(
    subjectId: any(named: 'subjectId'),
    noteId: any(named: 'noteId'),
    title: any(named: 'title'),
    content: any(named: 'content'),
  );

  test('saves the trimmed title and the content', () async {
    when(anyUpdate).thenAnswer((_) async {});

    await updateNote(
      subjectId: 'sub-1',
      noteId: 'note-1',
      title: ' Dijkstra ',
      content: 'Updated',
    );

    verify(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'Dijkstra',
        content: 'Updated',
      ),
    ).called(1);
  });

  test('throws ValidationFailure for an 81-character title', () {
    expect(
      () => updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'a' * 81,
        content: '',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(anyUpdate);
  });

  test('rethrows a repository Failure', () {
    when(anyUpdate).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () => updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'T',
        content: '',
      ),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
