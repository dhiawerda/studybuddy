import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late GetNote getNote;

  setUp(() {
    repository = MockNotesRepository();
    getNote = GetNote(repository);
  });

  test('returns the note', () async {
    when(() => repository.getNote(subjectId: 'sub-1', noteId: 'note-1'))
        .thenAnswer((_) async => tNote);

    expect(await getNote(subjectId: 'sub-1', noteId: 'note-1'), tNote);
  });

  test('rethrows NotFoundFailure for a deleted note (spec § 7)', () {
    when(
      () => repository.getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () => getNote(subjectId: 'sub-1', noteId: 'gone'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
