import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

import '../../../subjects/helpers.dart';
import '../../helpers.dart';

class MockWatchNotes extends Mock implements WatchNotes {}

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountNotes extends Mock implements CountNotes {}

void main() {
  late MockWatchNotes watchNotes;
  late MockWatchSubjects watchSubjects;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountNotes countNotes;

  setUp(() {
    watchNotes = MockWatchNotes();
    watchSubjects = MockWatchSubjects();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countNotes = MockCountNotes();
    // By default the subject stream stays silent.
    when(() => watchSubjects()).thenAnswer((_) => const Stream.empty());
  });

  NotesCubit build() => NotesCubit(
    watchNotes,
    watchSubjects,
    renameSubject,
    deleteSubject,
    countNotes,
  );

  const offline = NetworkFailure('No connection. Try again.');

  group('watch', () {
    blocTest<NotesCubit, NotesState>(
      'emits [loading, success] with the notes of the subject',
      setUp: () =>
          when(() => watchNotes('sub-1'))
              .thenAnswer((_) => Stream.value([tNote, tNote2])),
      build: build,
      act: (cubit) => cubit.watch('sub-1'),
      expect: () => [
        const NotesState(status: NotesStatus.loading),
        NotesState(status: NotesStatus.success, notes: [tNote, tNote2]),
      ],
    );

    blocTest<NotesCubit, NotesState>(
      'emits [loading, failure] when the stream fails',
      setUp: () =>
          when(() => watchNotes(any()))
              .thenAnswer((_) => Stream.error(offline)),
      build: build,
      act: (cubit) => cubit.watch('sub-1'),
      expect: () => const [
        NotesState(status: NotesStatus.loading),
        NotesState(
          status: NotesStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<NotesCubit, NotesState>(
      'picks this subject out of the subjects stream (app-bar name)',
      setUp: () {
        when(() => watchNotes(any()))
            .thenAnswer((_) => const Stream<List<Note>>.empty());
        when(() => watchSubjects())
            .thenAnswer((_) => Stream.value([tSubject2, tSubject]));
      },
      build: build,
      act: (cubit) => cubit.watch('sub-1'),
      expect: () => [
        const NotesState(status: NotesStatus.loading),
        NotesState(status: NotesStatus.loading, subject: tSubject),
      ],
    );

    blocTest<NotesCubit, NotesState>(
      'subjectGone when the subject disappears (deleted)',
      setUp: () {
        when(() => watchNotes(any()))
            .thenAnswer((_) => const Stream<List<Note>>.empty());
        when(() => watchSubjects()).thenAnswer(
          (_) => Stream.fromIterable([
            [tSubject],
            <Subject>[],
          ]),
        );
      },
      build: build,
      act: (cubit) => cubit.watch('sub-1'),
      expect: () => [
        const NotesState(status: NotesStatus.loading),
        NotesState(status: NotesStatus.loading, subject: tSubject),
        NotesState(
          status: NotesStatus.loading,
          subject: tSubject,
          subjectGone: true,
        ),
      ],
    );

    test('close cancels both stream subscriptions', () async {
      final notes = StreamController<List<Note>>();
      final subjects = StreamController<List<Subject>>();
      when(() => watchNotes(any())).thenAnswer((_) => notes.stream);
      when(() => watchSubjects()).thenAnswer((_) => subjects.stream);
      final cubit = build();

      await cubit.watch('sub-1');
      await cubit.close();

      expect(notes.hasListener, isFalse);
      expect(subjects.hasListener, isFalse);
    });
  });

  group('subject actions', () {
    void stubWatch() =>
        when(() => watchNotes(any()))
            .thenAnswer((_) => const Stream<List<Note>>.empty());

    blocTest<NotesCubit, NotesState>(
      'renameSubject calls RenameSubject for this subject (AC4)',
      setUp: () {
        stubWatch();
        when(() => renameSubject(id: 'sub-1', name: 'Algo II'))
            .thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.watch('sub-1');
        await cubit.renameSubject('Algo II');
      },
      skip: 1,
      expect: () => const <NotesState>[],
      verify: (_) =>
          verify(() => renameSubject(id: 'sub-1', name: 'Algo II')).called(1),
    );

    blocTest<NotesCubit, NotesState>(
      'renameSubject with an invalid name shows the message',
      setUp: () {
        stubWatch();
        when(() => renameSubject(id: 'sub-1', name: ''))
            .thenThrow(const ValidationFailure('Name is required'));
      },
      build: build,
      act: (cubit) async {
        await cubit.watch('sub-1');
        await cubit.renameSubject('');
      },
      skip: 1,
      expect: () => const [
        NotesState(
          status: NotesStatus.loading,
          actionMessage: 'Name is required',
        ),
      ],
    );

    test('countNotes and deleteSubject use this subject (AC5)', () async {
      stubWatch();
      when(() => countNotes('sub-1')).thenAnswer((_) async => 2);
      when(() => deleteSubject('sub-1')).thenAnswer((_) async {});
      final cubit = build();
      await cubit.watch('sub-1');

      expect(await cubit.countNotes(), 2);
      expect(await cubit.deleteSubject(), isTrue);
      verify(() => deleteSubject('sub-1')).called(1);
    });

    blocTest<NotesCubit, NotesState>(
      'deleteSubject failure returns false and shows the message',
      setUp: () {
        stubWatch();
        when(() => deleteSubject(any())).thenThrow(offline);
      },
      build: build,
      act: (cubit) async {
        await cubit.watch('sub-1');
        expect(await cubit.deleteSubject(), isFalse);
      },
      skip: 1,
      expect: () => const [
        NotesState(
          status: NotesStatus.loading,
          actionMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
