import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

import '../../helpers.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit build() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  const offline = NetworkFailure('No connection. Try again.');
  final ready = NoteEditorState(status: NoteEditorStatus.ready, note: tNote);

  void stubGet() =>
      when(() => getNote(subjectId: 'sub-1', noteId: 'note-1'))
          .thenAnswer((_) async => tNote);

  Future<void> anyCreate() => createNote(
    subjectId: any(named: 'subjectId'),
    title: any(named: 'title'),
    content: any(named: 'content'),
  );

  Future<void> anyUpdate() => updateNote(
    subjectId: any(named: 'subjectId'),
    noteId: any(named: 'noteId'),
    title: any(named: 'title'),
    content: any(named: 'content'),
  );

  group('load', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'a new note is ready at once',
      build: build,
      act: (cubit) => cubit.load(subjectId: 'sub-1'),
      expect: () => const [NoteEditorState(status: NoteEditorStatus.ready)],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'an existing note emits [loading, ready]',
      setUp: stubGet,
      build: build,
      act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'note-1'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.loading),
        ready,
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'a deleted note emits notFound "This note was deleted" (spec § 7)',
      setUp: () =>
          when(() => getNote(subjectId: 'sub-1', noteId: 'gone'))
              .thenThrow(const NotFoundFailure('This note was deleted')),
      build: build,
      act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'gone'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'another failure emits loadFailure (retry)',
      setUp: () => when(
        () => getNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ).thenThrow(offline),
      build: build,
      act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'note-1'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save (AC10)', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'a new note: emits [saving, saved] and calls CreateNote',
      setUp: () => when(anyCreate).thenAnswer((_) async {}),
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1');
        await cubit.save(title: 'BFS', content: 'Queue');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(status: NoteEditorStatus.saved),
      ],
      verify: (_) => verify(
        () => createNote(subjectId: 'sub-1', title: 'BFS', content: 'Queue'),
      ).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'an existing note: emits [saving, saved] and calls UpdateNote',
      setUp: () {
        stubGet();
        when(anyUpdate).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1', noteId: 'note-1');
        await cubit.save(title: 'Dijkstra', content: 'Updated');
      },
      skip: 2,
      expect: () => [
        NoteEditorState(status: NoteEditorStatus.saving, note: tNote),
        NoteEditorState(status: NoteEditorStatus.saved, note: tNote),
      ],
      verify: (_) {
        verify(
          () => updateNote(
            subjectId: 'sub-1',
            noteId: 'note-1',
            title: 'Dijkstra',
            content: 'Updated',
          ),
        ).called(1);
        verifyNever(anyCreate);
      },
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'validation failure: shows the title error and makes no call (AC9)',
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1');
        await cubit.save(title: '   ', content: 'x');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(
          status: NoteEditorStatus.ready,
          titleError: 'Title is required',
        ),
      ],
      verify: (_) => verifyNever(anyCreate),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'validation failure: content over 20 000 characters',
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1');
        await cubit.save(title: 'T', content: 'a' * 20001);
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(
          status: NoteEditorStatus.ready,
          contentError: 'Content must be 20 000 characters or fewer',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'repository failure: back to ready with a snackbar message',
      setUp: () => when(anyCreate).thenThrow(offline),
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1');
        await cubit.save(title: 'BFS', content: '');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(
          status: NoteEditorStatus.ready,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save a note deleted elsewhere (spec F2 § 7)', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits notFound "This note was deleted" instead of saved',
      setUp: () {
        stubGet();
        when(anyUpdate)
            .thenThrow(const NotFoundFailure('This note was deleted'));
      },
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1', noteId: 'note-1');
        await cubit.save(title: 'BFS', content: 'Edited');
      },
      skip: 2,
      expect: () => [
        NoteEditorState(status: NoteEditorStatus.saving, note: tNote),
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          note: tNote,
          errorMessage: 'This note was deleted',
        ),
      ],
    );
  });

  group('delete (AC13)', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [deleting, deleted]',
      setUp: () {
        stubGet();
        when(() => deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
            .thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1', noteId: 'note-1');
        await cubit.delete();
      },
      skip: 2,
      expect: () => [
        NoteEditorState(status: NoteEditorStatus.deleting, note: tNote),
        NoteEditorState(status: NoteEditorStatus.deleted, note: tNote),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'failure: back to ready with a snackbar message',
      setUp: () {
        stubGet();
        when(
          () => deleteNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
          ),
        ).thenThrow(offline);
      },
      build: build,
      act: (cubit) async {
        await cubit.load(subjectId: 'sub-1', noteId: 'note-1');
        await cubit.delete();
      },
      skip: 2,
      expect: () => [
        NoteEditorState(status: NoteEditorStatus.deleting, note: tNote),
        NoteEditorState(
          status: NoteEditorStatus.ready,
          note: tNote,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('hasChanges (AC11)', () {
    test('a new note has changes once something is typed', () async {
      final cubit = build();
      await cubit.load(subjectId: 'sub-1');

      expect(cubit.hasChanges(title: '', content: ''), isFalse);
      expect(cubit.hasChanges(title: 'B', content: ''), isTrue);
    });

    test('an existing note has changes only when a field differs', () async {
      stubGet();
      final cubit = build();
      await cubit.load(subjectId: 'sub-1', noteId: 'note-1');

      expect(
        cubit.hasChanges(title: tNote.title, content: tNote.content),
        isFalse,
      );
      expect(
        cubit.hasChanges(title: tNote.title, content: '${tNote.content}!'),
        isTrue,
      );
    });

    test('no changes after a successful save', () async {
      when(anyCreate).thenAnswer((_) async {});
      final cubit = build();
      await cubit.load(subjectId: 'sub-1');
      await cubit.save(title: 'BFS', content: '');

      expect(cubit.hasChanges(title: 'BFS', content: ''), isFalse);
    });
  });
}
