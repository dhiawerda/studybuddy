import 'dart:convert';

import '../../../core/ai/ai_config.dart';
import '../../../core/error/failure.dart';
import '../domain/entities/flashcard.dart';
import '../domain/entities/quiz_question.dart';

/// Turns Gemini's JSON answers into entities, checking every rule of the
/// spec. Anything unexpected throws an [AiFailure] (AC11): the app never
/// shows a partial quiz and never crashes on a bad answer.
abstract final class StudyAiParser {
  static const String invalidMessage = "AI couldn't generate this. Try again.";
  static const int maxBackWords = 30;

  /// `{"bullets": [...]}` → 3–6 bullet texts (AC3).
  static List<String> summary(String? text) {
    final bullets = _list(_object(text)['bullets'])
        .map((bullet) => _text(bullet).replaceFirst(RegExp(r'^[•*\-]\s*'), ''))
        .toList();
    if (bullets.length < 3 || bullets.length > 6) throw _invalid();
    if (bullets.any((bullet) => bullet.isEmpty)) throw _invalid();
    return bullets;
  }

  /// `{"questions": [...]}` → exactly [AiConfig.quizSize] questions with 4
  /// options and `0 ≤ correctIndex ≤ 3` (AC6).
  static List<QuizQuestion> quiz(String? text) {
    final items = _list(_object(text)['questions']);
    if (items.length != AiConfig.quizSize) throw _invalid();
    return [
      for (final item in items)
        switch (item) {
          {
            'question': final Object? question,
            'options': final Object? options,
            'correctIndex': final int correctIndex,
            'explanation': final Object? explanation,
          } =>
            _question(question, options, correctIndex, explanation),
          _ => throw _invalid(),
        },
    ];
  }

  /// `{"cards": [...]}` → exactly [AiConfig.flashcardCount] cards, each back
  /// of [maxBackWords] words or fewer (AC9).
  static List<Flashcard> flashcards(String? text) {
    final items = _list(_object(text)['cards']);
    if (items.length != AiConfig.flashcardCount) throw _invalid();
    return [
      for (final item in items)
        switch (item) {
          {'front': final Object? front, 'back': final Object? back} => _card(
            _text(front),
            _text(back),
          ),
          _ => throw _invalid(),
        },
    ];
  }

  static QuizQuestion _question(
    Object? question,
    Object? options,
    int correctIndex,
    Object? explanation,
  ) {
    final choices = _list(options).map(_text).toList();
    if (choices.length != 4 || choices.any((choice) => choice.isEmpty)) {
      throw _invalid();
    }
    if (correctIndex < 0 || correctIndex > 3) throw _invalid();
    final result = QuizQuestion(
      question: _text(question),
      options: choices,
      correctIndex: correctIndex,
      explanation: _text(explanation),
    );
    if (result.question.isEmpty || result.explanation.isEmpty) {
      throw _invalid();
    }
    return result;
  }

  static Flashcard _card(String front, String back) {
    final words = back.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (front.isEmpty || back.isEmpty || words.length > maxBackWords) {
      throw _invalid();
    }
    return Flashcard(front: front, back: back);
  }

  static Map<String, Object?> _object(String? text) {
    if (text == null) throw _invalid();
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      // handled below
    }
    throw _invalid();
  }

  static List<Object?> _list(Object? value) =>
      value is List<Object?> ? value : throw _invalid();

  static String _text(Object? value) =>
      value is String ? value.trim() : throw _invalid();

  static AiFailure _invalid() => const AiFailure(invalidMessage);
}
