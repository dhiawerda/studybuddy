import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_page.dart';

import '../../../../helpers/pump_router_page.dart';
import '../../helpers.dart';

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  late MockNoteEditorCubit cubit;

  const newNote = NoteEditorState(status: NoteEditorStatus.ready);
  final existing = NoteEditorState(status: NoteEditorStatus.ready, note: tNote);

  setUp(() {
    cubit = MockNoteEditorCubit();
    when(
      () => cubit.load(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => cubit.hasChanges(
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenReturn(false);
    sl.registerFactory<NoteEditorCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpNew(WidgetTester tester) => pumpRouterPage(
    tester,
    location: '/subjects/sub-1/notes/new',
    page: const NoteEditorPage(subjectId: 'sub-1'),
  );

  Future<void> pumpExisting(WidgetTester tester) => pumpRouterPage(
    tester,
    location: '/subjects/sub-1/notes/note-1',
    page: const NoteEditorPage(subjectId: 'sub-1', noteId: 'note-1'),
  );

  testWidgets('new note: Title, Content, live counter, no Study / Delete', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(newNote);

    await pumpNew(tester);

    verify(() => cubit.load(subjectId: 'sub-1')).called(1);
    expect(find.text('New note'), findsOneWidget);
    expect(find.text('0 / 20 000'), findsOneWidget);
    expect(find.text('0/80'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
    expect(find.byTooltip('Delete note'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'Hello');
    await tester.pump();

    expect(find.text('5 / 20 000'), findsOneWidget);
  });

  testWidgets('existing note: fills the fields; Study and Delete (AC12)', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable([existing]),
      initialState: const NoteEditorState(status: NoteEditorStatus.loading),
    );

    await pumpExisting(tester);
    await tester.pump();

    expect(find.text('Edit note'), findsOneWidget);
    expect(find.text(tNote.title), findsOneWidget);
    expect(find.text(tNote.content), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.byTooltip('Delete note'), findsOneWidget);
  });

  testWidgets('Save sends the typed title and content (AC10)', (tester) async {
    when(() => cubit.state).thenReturn(newNote);
    when(
      () => cubit.save(
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenAnswer((_) async {});

    await pumpNew(tester);
    await tester.enterText(find.byType(TextField).first, 'BFS');
    await tester.enterText(find.byType(TextField).last, 'Queue');
    await tester.tap(find.text('Save'));

    verify(() => cubit.save(title: 'BFS', content: 'Queue')).called(1);
  });

  testWidgets('saved: returns to the list (AC10)', (tester) async {
    whenListen(
      cubit,
      Stream.fromIterable([
        const NoteEditorState(status: NoteEditorStatus.saved),
      ]),
      initialState: newNote,
    );

    await pumpNew(tester);
    await tester.pumpAndSettle();

    expect(find.text('Notes list'), findsOneWidget);
  });

  testWidgets('title error is shown under the field (AC9)', (tester) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.ready,
        titleError: 'Title is required',
      ),
    );

    await pumpNew(tester);

    expect(find.text('Title is required'), findsOneWidget);
  });

  testWidgets('saving: Save shows a progress indicator', (tester) async {
    when(() => cubit.state)
        .thenReturn(const NoteEditorState(status: NoteEditorStatus.saving));

    await pumpNew(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  group('leaving with unsaved changes (AC11)', () {
    setUp(() {
      when(() => cubit.state).thenReturn(newNote);
      when(
        () => cubit.hasChanges(
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenReturn(true);
    });

    testWidgets('asks "Discard changes?"; Cancel stays', (tester) async {
      await pumpNew(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('New note'), findsOneWidget);
      expect(find.text('Notes list'), findsNothing);
    });

    testWidgets('Discard returns to the list', (tester) async {
      await pumpNew(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.text('Notes list'), findsOneWidget);
    });

    testWidgets('the system back button also asks', (tester) async {
      await pumpNew(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
    });
  });

  testWidgets('no changes: Close leaves without asking', (tester) async {
    when(() => cubit.state).thenReturn(newNote);

    await pumpNew(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Notes list'), findsOneWidget);
  });

  testWidgets('Delete asks for confirmation, then deletes (AC13)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(existing);
    when(() => cubit.delete()).thenAnswer((_) async {});

    await pumpExisting(tester);
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this note?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => cubit.delete()).called(1);
  });

  testWidgets('deleted note: "This note was deleted" + back (spec § 7)', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable([
        const NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ]),
      initialState: const NoteEditorState(status: NoteEditorStatus.loading),
    );

    await pumpExisting(tester);
    await tester.pumpAndSettle();

    expect(find.text('This note was deleted'), findsOneWidget);
    expect(find.text('Notes list'), findsOneWidget);
  });
}
