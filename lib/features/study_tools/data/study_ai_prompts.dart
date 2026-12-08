import 'package:firebase_ai/firebase_ai.dart';

import '../../../core/ai/ai_config.dart';

/// Prompt texts and JSON schemas for Gemini (spec F3 § 5–7).
/// Only the note's title and content are ever added to a prompt (AC12).
abstract final class StudyAiPrompts {
  static const String _rules =
      'You help a university student revise their own course note.\n'
      "Write in the same language as the note (for example French or Arabic if the note is in French or Arabic).\n"
      'Use only facts from the note. Do not add outside information.\n'
      'Answer with JSON that matches the given schema, and nothing else.';

  static const String summary =
      '$_rules\n'
      'Task: summarize the note in 3 to 6 short bullet points '
      '(one idea each, no leading bullet characters).';

  static const String quiz =
      '$_rules\n'
      'Task: write exactly ${AiConfig.quizSize} multiple-choice questions '
      'that test understanding of the note. Each question has exactly 4 '
      'options and exactly 1 correct option; correctIndex is its position '
      '(0 to 3). The explanation is one sentence saying why that option is '
      'correct.';

  static const String flashcards =
      '$_rules\n'
      'Task: write exactly ${AiConfig.flashcardCount} flashcards. The front '
      'is a question or a key term; the back is the answer in 30 words or '
      'fewer.';

  /// The task followed by the note. Nothing else about the user is sent.
  static String withNote(String task, String title, String content) =>
      '$task\n\nNote title: $title\n\nNote content:\n$content';

  static final Schema summarySchema = Schema.object(
    properties: {
      'bullets': Schema.array(items: Schema.string(), minItems: 3, maxItems: 6),
    },
  );

  static final Schema quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        minItems: AiConfig.quizSize,
        maxItems: AiConfig.quizSize,
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(
              items: Schema.string(),
              minItems: 4,
              maxItems: 4,
            ),
            'correctIndex': Schema.integer(minimum: 0, maximum: 3),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        minItems: AiConfig.flashcardCount,
        maxItems: AiConfig.flashcardCount,
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );
}
