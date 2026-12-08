import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

import '../../helpers.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountNotes extends Mock implements CountNotes {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountNotes countNotes;

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countNotes = MockCountNotes();
  });

  SubjectsCubit build() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    deleteSubject,
    countNotes,
  );

  const offline = NetworkFailure('No connection. Try again.');

  group('watch', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with the subjects from the stream',
      setUp: () =>
          when(() => watchSubjects())
              .thenAnswer((_) => Stream.value([tSubject, tSubject2])),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject, tSubject2],
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with an empty list (empty state, AC1)',
      setUp: () =>
          when(() => watchSubjects())
              .thenAnswer((_) => Stream.value(const <Subject>[])),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'a new subject from the live stream appears immediately (AC2)',
      setUp: () => when(() => watchSubjects()).thenAnswer(
        (_) => Stream.fromIterable([
          [tSubject],
          [tSubject, tSubject2],
        ]),
      ),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success, subjects: [tSubject]),
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject, tSubject2],
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, failure] when the stream fails',
      setUp: () =>
          when(() => watchSubjects()).thenAnswer((_) => Stream.error(offline)),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    test('close cancels the stream subscription', () async {
      final controller = StreamController<List<Subject>>();
      when(() => watchSubjects()).thenAnswer((_) => controller.stream);
      final cubit = build();

      await cubit.watch();
      expect(controller.hasListener, isTrue);
      await cubit.close();

      expect(controller.hasListener, isFalse);
    });
  });

  group('create', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [saving, saved] when the subject is created',
      setUp: () =>
          when(() => createSubject(name: 'Algorithms', colorValue: tIndigo))
              .thenAnswer((_) async {}),
      build: build,
      act: (cubit) => cubit.create(name: 'Algorithms', colorValue: tIndigo),
      expect: () => const [
        SubjectsState(formStatus: SubjectFormStatus.saving),
        SubjectsState(formStatus: SubjectFormStatus.saved),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'a blank name shows a field error and makes no call',
      build: build,
      act: (cubit) => cubit.create(name: '  ', colorValue: tIndigo),
      expect: () => const [SubjectsState(nameError: 'Name is required')],
      verify: (_) => verifyNever(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'a repository failure goes back to idle with a snackbar message',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(const AuthFailure('Please sign in again.')),
      build: build,
      act: (cubit) => cubit.create(name: 'Algorithms', colorValue: tIndigo),
      expect: () => const [
        SubjectsState(formStatus: SubjectFormStatus.saving),
        SubjectsState(actionMessage: 'Please sign in again.'),
      ],
    );
  });

  group('rename (AC4)', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [saving, saved] after renaming',
      setUp: () =>
          when(() => renameSubject(id: 'sub-1', name: 'Algo II'))
              .thenAnswer((_) async {}),
      build: build,
      act: (cubit) => cubit.rename(id: 'sub-1', name: 'Algo II'),
      expect: () => const [
        SubjectsState(formStatus: SubjectFormStatus.saving),
        SubjectsState(formStatus: SubjectFormStatus.saved),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'a 41-character name shows a field error',
      build: build,
      act: (cubit) => cubit.rename(id: 'sub-1', name: 'a' * 41),
      expect: () => const [
        SubjectsState(nameError: 'Name must be 40 characters or fewer'),
      ],
    );
  });

  group('delete (AC5)', () {
    test('countNotes returns the number of notes', () async {
      when(() => countNotes('sub-1')).thenAnswer((_) async => 4);

      expect(await build().countNotes('sub-1'), 4);
    });

    blocTest<SubjectsCubit, SubjectsState>(
      'countNotes failure returns null and shows a message',
      setUp: () => when(() => countNotes(any())).thenThrow(offline),
      build: build,
      act: (cubit) async => expect(await cubit.countNotes('sub-1'), isNull),
      expect: () => const [
        SubjectsState(actionMessage: 'No connection. Try again.'),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'delete calls DeleteSubject and emits nothing on success',
      setUp: () => when(() => deleteSubject('sub-1')).thenAnswer((_) async {}),
      build: build,
      act: (cubit) async => expect(await cubit.delete('sub-1'), isTrue),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(() => deleteSubject('sub-1')).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'delete failure shows a message',
      setUp: () => when(() => deleteSubject(any())).thenThrow(offline),
      build: build,
      act: (cubit) async => expect(await cubit.delete('sub-1'), isFalse),
      expect: () => const [
        SubjectsState(actionMessage: 'No connection. Try again.'),
      ],
    );
  });
}
