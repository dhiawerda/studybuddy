import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

import '../../helpers.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockGenerateQuiz generateQuiz;
  final questions = tQuestions(); // correct answers: 0, 1, 2, 3, 0

  setUp(() => generateQuiz = MockGenerateQuiz());

  QuizState playing({int index = 0, int? selected, int correct = 0}) =>
      QuizState(
        status: QuizStatus.inProgress,
        questions: questions,
        index: index,
        selectedIndex: selected,
        correctCount: correct,
      );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, inProgress] with 5 questions (AC6)',
    setUp: () =>
        when(() => generateQuiz(tLongNote)).thenAnswer((_) async => questions),
    build: () => QuizCubit(generateQuiz),
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => [const QuizState(status: QuizStatus.loading), playing()],
  );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, failure] on an AiFailure (AC11)',
    setUp: () => when(() => generateQuiz(any()))
        .thenThrow(const AiFailure('AI is busy right now. Try again later.')),
    build: () => QuizCubit(generateQuiz),
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => const [
      QuizState(status: QuizStatus.loading),
      QuizState(
        status: QuizStatus.failure,
        errorMessage: 'AI is busy right now. Try again later.',
      ),
    ],
  );

  group('answering (AC7)', () {
    blocTest<QuizCubit, QuizState>(
      'a right answer counts',
      build: () => QuizCubit(generateQuiz),
      seed: playing,
      act: (cubit) => cubit.answer(0),
      expect: () => [playing(selected: 0, correct: 1)],
      verify: (cubit) => expect(cubit.state.isCorrect, isTrue),
    );

    blocTest<QuizCubit, QuizState>(
      'a wrong answer does not count',
      build: () => QuizCubit(generateQuiz),
      seed: playing,
      act: (cubit) => cubit.answer(2),
      expect: () => [playing(selected: 2)],
      verify: (cubit) => expect(cubit.state.isCorrect, isFalse),
    );

    blocTest<QuizCubit, QuizState>(
      'a second tap on the same question is ignored',
      build: () => QuizCubit(generateQuiz),
      seed: () => playing(selected: 2),
      act: (cubit) => cubit.answer(0),
      expect: () => const <QuizState>[],
    );

    blocTest<QuizCubit, QuizState>(
      'next is ignored until the question is answered',
      build: () => QuizCubit(generateQuiz),
      seed: playing,
      act: (cubit) => cubit.next(),
      expect: () => const <QuizState>[],
    );
  });

  blocTest<QuizCubit, QuizState>(
    'a full run: 3 right, 2 wrong → finished with 3/5 (AC8)',
    build: () => QuizCubit(generateQuiz),
    seed: playing,
    act: (cubit) {
      for (final pick in [0, 1, 0, 3, 3]) {
        cubit
          ..answer(pick)
          ..next();
      }
    },
    verify: (cubit) {
      expect(cubit.state.status, QuizStatus.finished);
      expect(cubit.state.correctCount, 3);
      expect(cubit.state.questions, hasLength(5));
    },
  );

  blocTest<QuizCubit, QuizState>(
    'retrySameQuiz restarts the same questions at 0 (AC8)',
    build: () => QuizCubit(generateQuiz),
    seed: () => QuizState(
      status: QuizStatus.finished,
      questions: questions,
      index: 4,
      correctCount: 3,
    ),
    act: (cubit) => cubit.retrySameQuiz(),
    expect: () => [playing()],
  );

  blocTest<QuizCubit, QuizState>(
    'New quiz generates again (AC8)',
    setUp: () =>
        when(() => generateQuiz(any())).thenAnswer((_) async => questions),
    build: () => QuizCubit(generateQuiz),
    seed: () => QuizState(
      status: QuizStatus.finished,
      questions: questions,
      correctCount: 2,
    ),
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => [const QuizState(status: QuizStatus.loading), playing()],
    verify: (_) => verify(() => generateQuiz(tLongNote)).called(1),
  );
}
