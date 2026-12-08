import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

import '../../helpers.dart';

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockStudyAiRepository ai;
  late GenerateQuiz generateQuiz;

  setUp(() {
    ai = MockStudyAiRepository();
    generateQuiz = GenerateQuiz(ai);
  });

  test('returns the 5 questions from the repository', () async {
    final questions = tQuestions();
    when(() => ai.generateQuiz(tLongNote)).thenAnswer((_) async => questions);

    expect(await generateQuiz(tLongNote), questions);
  });

  test('rethrows an AiFailure', () {
    when(() => ai.generateQuiz(any()))
        .thenThrow(const AiFailure('AI is busy right now. Try again later.'));

    expect(() => generateQuiz(tLongNote), throwsA(isA<AiFailure>()));
  });

  test('a note under 200 characters: ValidationFailure, no AI call (AC2)', () {
    expect(() => generateQuiz(tShortNote), throwsA(isShortNoteFailure));
    verifyNever(() => ai.generateQuiz(any()));
  });
}
