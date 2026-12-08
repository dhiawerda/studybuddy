import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_page.dart';

import '../../../../helpers/pump_page.dart';
import '../../../subjects/helpers.dart';
import '../../helpers.dart';

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

void main() {
  late MockNotesCubit cubit;

  setUp(() {
    cubit = MockNotesCubit();
    when(() => cubit.watch(any())).thenAnswer((_) async {});
    sl.registerFactory<NotesCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester) =>
      pumpPage(tester, const SubjectNotesPage(subjectId: 'sub-1'));

  NotesState success(List notes) => NotesState(
    status: NotesStatus.success,
    notes: [...notes],
    subject: tSubject,
  );

  testWidgets('watches this subject; app bar shows its name and menu', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(NotesState(subject: tSubject));

    await pump(tester);

    verify(() => cubit.watch('sub-1')).called(1);
    expect(find.text('Algorithms'), findsOneWidget);
    expect(find.byTooltip('Subject options'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty: shows a New note button and the FAB (AC7, AC8)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(success([]));

    await pump(tester);

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New note'), findsOneWidget);
    expect(
      find.widgetWithText(FloatingActionButton, 'New note'),
      findsOneWidget,
    );
  });

  testWidgets('list: title, 2 lines of content and edited date (AC6)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(success([tNote, tNote2]));

    await pump(tester);

    expect(find.text(tNote.title), findsOneWidget);
    expect(find.text(tNote.content), findsOneWidget);
    expect(find.text('Edited 8 Dec 2026'), findsOneWidget);
    expect(find.text('Edited 5 Dec 2026'), findsOneWidget);
    expect(tester.widget<Text>(find.text(tNote.content)).maxLines, 2);
  });

  testWidgets('error: shows the message and retries', (tester) async {
    when(() => cubit.state).thenReturn(
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pump(tester);
    await tester.tap(find.text('Try again'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.watch('sub-1')).called(2);
  });

  testWidgets('menu: Rename subject sends the new name (AC4)', (tester) async {
    when(() => cubit.state).thenReturn(success([]));
    when(() => cubit.renameSubject(any())).thenAnswer((_) async {});

    await pump(tester);
    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Algo II');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(() => cubit.renameSubject('Algo II')).called(1);
  });

  testWidgets('menu: Delete subject asks with the note count (AC5)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(success([tNote, tNote2]));
    when(() => cubit.countNotes()).thenAnswer((_) async => 2);

    await pump(tester);
    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete subject'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Algorithms and its 2 notes?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => cubit.deleteSubject());
  });

  testWidgets('a failed action shows a snackbar', (tester) async {
    whenListen(
      cubit,
      Stream.fromIterable([
        success([]).copyWith(actionMessage: 'Name is required'),
      ]),
      initialState: success([]),
    );

    await pump(tester);
    await tester.pump();

    expect(find.text('Name is required'), findsOneWidget);
  });
}
