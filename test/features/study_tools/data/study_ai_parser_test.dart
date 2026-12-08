import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/study_ai_parser.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

Map<String, Object?> question(int i, {List<String>? options, int? correct}) => {
  'question': 'Question $i?',
  'options': options ?? ['A', 'B', 'C', 'D'],
  'correctIndex': correct ?? 1,
  'explanation': 'Because $i.',
};

String quizJson(List<Map<String, Object?>> questions) =>
    jsonEncode({'questions': questions});

Matcher get throwsAi => throwsA(
  isA<AiFailure>().having(
    (f) => f.message,
    'message',
    "AI couldn't generate this. Try again.",
  ),
);

void main() {
  group('quiz (AC6)', () {
    test('valid JSON gives 5 QuizQuestions', () {
      final questions = StudyAiParser.quiz(
        quizJson([for (var i = 1; i <= 5; i++) question(i)]),
      );

      expect(questions, hasLength(5));
      expect(
        questions.first,
        const QuizQuestion(
          question: 'Question 1?',
          options: ['A', 'B', 'C', 'D'],
          correctIndex: 1,
          explanation: 'Because 1.',
        ),
      );
    });

    test('invalid JSON → AiFailure', () {
      expect(() => StudyAiParser.quiz('not json {'), throwsAi);
      expect(() => StudyAiParser.quiz(null), throwsAi);
      expect(() => StudyAiParser.quiz('[]'), throwsAi);
      expect(() => StudyAiParser.quiz('{"questions": "x"}'), throwsAi);
    });

    test('4 or 6 questions → AiFailure (never a partial quiz)', () {
      expect(
        () => StudyAiParser.quiz(
          quizJson([for (var i = 1; i <= 4; i++) question(i)]),
        ),
        throwsAi,
      );
      expect(
        () => StudyAiParser.quiz(
          quizJson([for (var i = 1; i <= 6; i++) question(i)]),
        ),
        throwsAi,
      );
    });

    test('3 options, an empty option or a bad correctIndex → AiFailure', () {
      List<Map<String, Object?>> withFirst(Map<String, Object?> first) => [
        first,
        for (var i = 2; i <= 5; i++) question(i),
      ];

      expect(
        () => StudyAiParser.quiz(
          quizJson(withFirst(question(1, options: ['A', 'B', 'C']))),
        ),
        throwsAi,
      );
      expect(
        () => StudyAiParser.quiz(
          quizJson(withFirst(question(1, options: ['A', ' ', 'C', 'D']))),
        ),
        throwsAi,
      );
      expect(
        () => StudyAiParser.quiz(quizJson(withFirst(question(1, correct: 4)))),
        throwsAi,
      );
      expect(
        () => StudyAiParser.quiz(quizJson(withFirst(question(1, correct: -1)))),
        throwsAi,
      );
    });

    test('a missing explanation → AiFailure', () {
      final broken = question(1)..remove('explanation');

      expect(
        () => StudyAiParser.quiz(
          quizJson([broken, for (var i = 2; i <= 5; i++) question(i)]),
        ),
        throwsAi,
      );
    });
  });

  group('flashcards (AC9)', () {
    String cardsJson(int count, {String back = 'A short answer.'}) =>
        jsonEncode({
          'cards': [
            for (var i = 1; i <= count; i++) {'front': 'Term $i', 'back': back},
          ],
        });

    test('valid JSON gives 8 cards', () {
      final cards = StudyAiParser.flashcards(cardsJson(8));

      expect(cards, hasLength(8));
      expect(cards.first.front, 'Term 1');
      expect(cards.first.back, 'A short answer.');
    });

    test('7 cards or invalid JSON → AiFailure', () {
      expect(() => StudyAiParser.flashcards(cardsJson(7)), throwsAi);
      expect(() => StudyAiParser.flashcards('{'), throwsAi);
    });

    test('a back of more than 30 words → AiFailure', () {
      expect(
        () => StudyAiParser.flashcards(
          cardsJson(8, back: List.filled(31, 'word').join(' ')),
        ),
        throwsAi,
      );
      expect(
        StudyAiParser.flashcards(
          cardsJson(8, back: List.filled(30, 'word').join(' ')),
        ),
        hasLength(8),
      );
    });
  });

  group('summary (AC3)', () {
    String bulletsJson(List<String> bullets) =>
        jsonEncode({'bullets': bullets});

    test('3 to 6 bullets are accepted and trimmed', () {
      expect(StudyAiParser.summary(bulletsJson([' One ', 'Two', 'Three'])), [
        'One',
        'Two',
        'Three',
      ]);
      expect(
        StudyAiParser.summary(bulletsJson(List.filled(6, 'Point'))),
        hasLength(6),
      );
    });

    test('a leading bullet character from the model is removed', () {
      expect(
        StudyAiParser.summary(bulletsJson(['• One', '- Two', '* Three'])),
        ['One', 'Two', 'Three'],
      );
    });

    test('2 or 7 bullets, or an empty bullet → AiFailure', () {
      expect(() => StudyAiParser.summary(bulletsJson(['a', 'b'])), throwsAi);
      expect(
        () => StudyAiParser.summary(bulletsJson(List.filled(7, 'x'))),
        throwsAi,
      );
      expect(
        () => StudyAiParser.summary(bulletsJson(['a', '', 'c'])),
        throwsAi,
      );
    });
  });
}
