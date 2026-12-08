import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';

import '../../helpers.dart';

class MockGetNote extends Mock implements GetNote {}

void main() {
  late MockGetNote getNote;

  setUp(() => getNote = MockGetNote());

  blocTest<StudyHubCubit, StudyHubState>(
    'emits [loading, ready] with the note',
    setUp: () =>
        when(() => getNote(subjectId: 'sub-1', noteId: 'note-1'))
            .thenAnswer((_) async => tLongNote),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'note-1'),
    expect: () => [
      const StudyHubState(),
      StudyHubState(status: StudyHubStatus.ready, note: tLongNote),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'a deleted note emits notFound',
    setUp: () => when(
      () => getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted')),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'gone'),
    expect: () => const [
      StudyHubState(),
      StudyHubState(
        status: StudyHubStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    ],
  );

  group('canUseAi (AC2)', () {
    Note withContent(String content) =>
        Note(id: 'n', subjectId: 's', title: 'T', content: content);

    test('false under 200 characters, true from 200', () {
      expect(StudyHubState(note: withContent('a' * 199)).canUseAi, isFalse);
      expect(StudyHubState(note: withContent('a' * 200)).canUseAi, isTrue);
    });

    test('spaces around the content do not count', () {
      expect(
        StudyHubState(note: withContent('  ${'a' * 199}  ')).canUseAi,
        isFalse,
      );
    });
  });
}
