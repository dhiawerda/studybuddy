import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';

import '../../../../helpers/pump_page.dart';
import '../../helpers.dart';

class MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockStudyHubCubit hub;
  late MockSummaryCubit summary;
  late MockQuizCubit quiz;
  late MockFlashcardsCubit flashcards;

  setUp(() {
    hub = MockStudyHubCubit();
    summary = MockSummaryCubit();
    quiz = MockQuizCubit();
    flashcards = MockFlashcardsCubit();
    when(
      () => hub.load(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(() => summary.state).thenReturn(const SummaryState());
    when(() => quiz.state).thenReturn(const QuizState());
    when(() => flashcards.state).thenReturn(const FlashcardsState());
    sl
      ..registerFactory<StudyHubCubit>(() => hub)
      ..registerFactory<SummaryCubit>(() => summary)
      ..registerFactory<QuizCubit>(() => quiz)
      ..registerFactory<FlashcardsCubit>(() => flashcards);
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester) => pumpPage(
    tester,
    const StudyHubPage(subjectId: 'sub-1', noteId: 'note-1'),
  );

  testWidgets('title + 3 tabs; nothing is generated automatically (AC1)', (
    tester,
  ) async {
    when(
      () => hub.state,
    ).thenReturn(StudyHubState(status: StudyHubStatus.ready, note: tLongNote));

    await pump(tester);

    verify(() => hub.load(subjectId: 'sub-1', noteId: 'note-1')).called(1);
    expect(find.text("Dijkstra's shortest path"), findsOneWidget);
    expect(find.text('Summary'), findsWidgets);
    expect(find.text('Quiz'), findsWidgets);
    expect(find.text('Flashcards'), findsWidgets);
    expect(find.text('Generate summary'), findsOneWidget);
    verify(() => summary.show(tLongNote)).called(1);
    verifyNever(() => summary.generate(any()));
    verifyNever(() => quiz.generate(any()));
    verifyNever(() => flashcards.generate(any()));

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Generate quiz'), findsOneWidget);

    await tester.tap(find.text('Flashcards').first);
    await tester.pumpAndSettle();
    expect(find.text('Generate flashcards'), findsOneWidget);
  });

  testWidgets('short note: Generate disabled with the hint (AC2)', (
    tester,
  ) async {
    const short = Note(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'Short',
      content: 'Too short for AI.',
    );
    when(() => hub.state).thenReturn(
      const StudyHubState(status: StudyHubStatus.ready, note: short),
    );

    await pump(tester);

    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Generate summary'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('long note: Generate summary calls the Cubit (AC3)', (
    tester,
  ) async {
    when(
      () => hub.state,
    ).thenReturn(StudyHubState(status: StudyHubStatus.ready, note: tLongNote));
    when(() => summary.generate(any())).thenAnswer((_) async {});

    await pump(tester);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsNothing,
    );
    await tester.tap(find.text('Generate summary'));

    verify(() => summary.generate(tLongNote)).called(1);
  });

  testWidgets('load failure: error with retry', (tester) async {
    when(() => hub.state).thenReturn(
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pump(tester);
    await tester.tap(find.text('Try again'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => hub.load(subjectId: 'sub-1', noteId: 'note-1')).called(2);
  });
}
