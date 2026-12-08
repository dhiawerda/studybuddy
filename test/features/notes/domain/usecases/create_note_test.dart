import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late CreateNote createNote;

  setUp(() {
    repository = MockNotesRepository();
    createNote = CreateNote(repository);
  });

  Future<void> anyCreate() => repository.createNote(
    subjectId: any(named: 'subjectId'),
    title: any(named: 'title'),
    content: any(named: 'content'),
  );

  test('saves the trimmed title and the content as typed', () async {
    when(anyCreate).thenAnswer((_) async {});

    await createNote(subjectId: 'sub-1', title: '  BFS  ', content: ' Queue ');

    verify(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'BFS',
        content: ' Queue ',
      ),
    ).called(1);
  });

  test('throws ValidationFailure without a title, no repository call', () {
    expect(
      () => createNote(subjectId: 'sub-1', title: ' ', content: 'x'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(anyCreate);
  });

  test('throws ValidationFailure for content over 20 000 characters', () {
    expect(
      () => createNote(subjectId: 'sub-1', title: 'T', content: 'a' * 20001),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('rethrows a repository Failure', () {
    when(anyCreate).thenThrow(const NetworkFailure('No connection.'));

    expect(
      () => createNote(subjectId: 'sub-1', title: 'T', content: ''),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
