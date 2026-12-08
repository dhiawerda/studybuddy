import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';

import '../../../../helpers/pump_page.dart';
import '../../helpers.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

/// Uses the real QuizCubit with a mocked use case: a full walk-through.
void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockGenerateQuiz generateQuiz;
  late QuizCubit cubit;

  setUp(() {
    generateQuiz = MockGenerateQuiz();
    cubit = QuizCubit(generateQuiz);
  });

  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester) => pumpPage(
    tester,
    Scaffold(
      body: BlocProvider.value(
        value: cubit,
        child: QuizTab(note: tLongNote, canUseAi: true),
      ),
    ),
  );

  testWidgets('answer 5 questions, see feedback, then the score (AC6–AC8)', (
    tester,
  ) async {
    // Correct answers: Alpha, Beta, Gamma, Delta, Alpha.
    when(() => generateQuiz(any())).thenAnswer((_) async => tQuestions());

    await pump(tester);
    await tester.tap(find.text('Generate quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 / 5'), findsOneWidget);
    expect(find.text('Question 1?'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);

    // Q1: right (A).
    await tester.tap(find.text('Alpha'));
    await tester.pump();
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(find.textContaining('Because 1.'), findsOneWidget);
    await tester.tap(find.text('Next question'));
    await tester.pump();

    // Q2: wrong (A instead of B).
    expect(find.text('Question 2 / 5'), findsOneWidget);
    await tester.tap(find.text('Alpha'));
    await tester.pump();
    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    await tester.tap(find.text('Next question'));
    await tester.pump();

    // Q3–Q5: right, right, wrong.
    for (final option in ['Gamma', 'Delta', 'Beta']) {
      await tester.tap(find.text(option));
      await tester.pump();
      await tester.tap(
        find.text(option == 'Beta' ? 'See my score' : 'Next question'),
      );
      await tester.pump();
    }

    expect(find.text('3/5'), findsOneWidget);
    expect(
      find.text('You answered 3 out of 5 questions correctly.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry same quiz'));
    await tester.pump();
    expect(find.text('Question 1 / 5'), findsOneWidget);
    verify(() => generateQuiz(tLongNote)).called(1);
  });

  testWidgets('a failed generation shows Retry and never crashes (AC11)', (
    tester,
  ) async {
    when(() => generateQuiz(any()))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await pump(tester);
    await tester.tap(find.text('Generate quiz'));
    await tester.pumpAndSettle();

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
